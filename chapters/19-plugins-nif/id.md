---
chapter: 19
title: Plugins and the NIF Pipeline
job: Replace the macro habit with plugins that operate on NIF, and explain what NIF buys in incremental and parallel builds.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: [samples/19-plugins-nif/plugins.nim]
glossary_added: [plugin, NIF, template plugin, module plugin, for-loop plugin, plugin cache]
---

# Plugin dan Pipeline NIF

## Untuk apa bab ini

Macro dulu adalah routine yang jalan di dalam compiler dan mengembalikan kode. Nimony tidak punya routine
semacam itu: `doc/differences.md:20` bilang compiler plugin menggantikan macro. Plugin adalah program Nim terpisah
yang dikompilasi compiler, dijalankan sebagai subprocess, dan dikirimi satu pohon, lalu menjawab dengan pohon.
Semua yang bisa dilihat plugin dan semua yang bisa ia hasilkan adalah NIF, representasi yang sama dengan yang
dipakai fase-fase compiler sendiri untuk saling bicara. Itu inti desainnya, dan itu juga yang membuat plugin
lebih mudah dinalar daripada macro: input dan output-nya adalah berkas yang bisa kamu buka.

## Plugin itu template tanpa body

Deklarasinya kelihatan seperti template. Body-nya adalah pragma yang menunjuk berkas lain:

```nim
# main.nim
import std / syncio

template generateEcho(s: string) {.plugin: "deps/mplugin1".}

generateEcho("Hello, world!")
```

```nim
# deps/mplugin1.nim
import plugins

proc transform(n: NifCursor): NifBuilder =
  result = createTree()
  let info = n.info
  var arg = callArgs(n)
  result.withTree StmtsS, info:
    result.withTree CallS, info:
      result.addIdent "echo"
      result.takeTree arg

var inp = loadPluginInput()
saveTree transform(inp)
```

Dikompilasi dan dijalankan, itu mencetak `Hello, world!`. `doc/language.md:5773-5774` menyatakan aturannya:
plugin adalah template yang tidak punya body dan membawa pragma `{.plugin.}` berisi program Nim yang
mengimplementasikannya.

Baca berkas kedua sebagai program biasa, karena memang itu. Ia mengimpor satu modul, `plugins`, yang API-nya
berupa cursor NIF untuk membaca dan builder untuk menulis. `loadPluginInput()` membuka berkas yang dikirim
compiler sebagai argumen pertama. `saveTree` menulis hasilnya ke berkas yang disebut argumen kedua. Tidak ada
yang menghubungkan dua proses itu selain berkas. Compiler menulis input, menjalankan executable, membaca output,
lalu menyisipkan hasilnya ke modul yang sedang ia periksa (`doc/design.md:90`, `src/nimony/semos.nim:1057-1100`).

Dua konsekuensi ikut dari kalimat "program biasa". Plugin dikompilasi ke kode native oleh Nimony sendiri
dengan `-d:nimonyPlugin`, dan dengan `--native` di host yang punya backend native. Build menjalankan
`nimony --native ... c deps/<name>.nim`, dan executable-nya mendarat di `nimcache` milik build, jadi plugin yang tidak
bisa dibangun sudah gagal sebelum kode yang memakainya diperiksa (`src/nimony/semos.nim:240-246`, `:704-742`). Dan plugin jalan di ruang alamatnya sendiri: ia tidak bisa meraih tabel simbol compiler, dan itu
sebabnya bagian menarik dari API-nya adalah soal meminta apa yang belum ia punya, bukan menelusuri struktur
yang tidak bisa ia lihat.

## Yang diterima tergantung parameternya

Argumen panggilan yang sama bisa masuk ke plugin dalam dua bentuk. Deklarasikan parameter `untyped` dan ia
masuk sebagai sumber, sebelum name resolution. Deklarasikan `typed` dan ia masuk setelah semantic analysis,
sudah di-lower dan di-resolve.

```nim
import std / syncio

var a = 2

template shape(x: untyped) {.plugin: "deps/shape".}
template typedShape(x: typed) {.plugin: "deps/shape".}

shape(a + 1)
typedShape(a + 1)
```

Plugin yang mencetak tag argumen pertama melaporkan `infix` untuk panggilan pertama dan `add` untuk yang kedua.
Bedanya ada di berkas input yang di-cache, dan compiler menyimpannya: tiap invocation menulis input-nya ke berkas
`.in.nif` di bawah `nimcache`, dalam bentuk biner NIF dengan ekstensi yang biasa. Edisi 0.6.3 menyebut
`tools/niftools bif2nif` sebagai decoder-nya. Di 6.0.0 tool itu tidak ada di archive rilis, tetapi source-nya ada di tag sebagai `tools/niftools.nim`. Build dari
clone dengan Nim host (`nim c -d:release -o:niftools tools/niftools.nim`), lalu `niftools bif2nif <berkas>.in.nif out.nif`
men-decode input-nya. Tanpa itu, `strings` tetap menampilkan nama simbol di berkas biner. Bentuk yang di-decode di bawah
ini dihasilkan dengan cara ini di 6.0.0. Input `untyped` untuk panggilan di atas berbunyi, dengan path dan indeks dihilangkan
dan `+` di-escape jadi `\2B` sebagaimana berkas menyimpannya:

```
(stmts shape (infix \2B a 1))
```

Input `typed` untuk sumber yang sama berbunyi:

```
(stmts typedShape (add (i 64)a.0.<build id> 1))
```

Tiga hal berubah. Gula operator-nya hilang: `a + 1` tadinya node `infix` dengan token operator, sekarang
node `add`. Identifier `a` menjadi simbol, `a.0.<build id>`, dengan suffix berupa id modul build itu. Dan
simbolnya membawa tipe, `(i 64)`, jadi tipe sebuah argumen bisa dibaca tanpa meminta deklarasi ke compiler. Itu
arti "NIF yang sudah diperiksa dan di-lower" dalam praktik.

Input mentah tidak diperiksa, dan itu bukan detail. Plugin yang membuang argumennya bisa dipanggil dengan nama
yang tidak ada:

```nim
template ignore(x: untyped) {.plugin: "deps/drop".}

ignore(notDeclared + 1)
echo "survived"
```

Itu bisa dibangun dan mencetak `survived`, karena argumennya tidak pernah di-resolve: plugin dikirimi
`(stmts ignore (infix \2B notDeclared 1))` dan menjawab dengan hal lain. Ubah parameternya ke `typed` dan panggilan yang sama
tetap bisa dibangun kalau plugin tetap membuangnya, dan itulah pelajarannya: jenis parameter menentukan apa
yang dikirim ke plugin, bukan kapan argumennya diperiksa. Argumen yang diteruskan plugin diperiksa saat output
plugin diperiksa.

Wrapper-nya perlu dihafal karena setiap plugin menulis terhadapnya. Input-nya node `(stmts <nama template>
<argumen>...)`, dan `callArgs` ada untuk melewati wrapper sekaligus namanya (`src/nimony/lib/plugins.nim:1210-1216`).
Plugin dengan dua argumen memanggil `callArgs` sekali lalu mengiterasi dari situ.

Jenis parameter juga satu-satunya tempat template plugin berbeda dari template biasa dengan cara yang menggigit.
Plugin yang menghasilkan nilai butuh tipe kembalian ditulis di deklarasinya:

```nim
proc twice(n: int): int = n + n

template double(x: typed): int {.plugin: "deps/double".}

echo double(21)      # 42
```

Hilangkan `: int` dan ekspansinya tidak punya tipe: `let b = double(21)` gagal dengan `type mismatch: got:
int64 but wanted: void` di nimony 6.0.0. Template biasa menyimpulkan nilai dari body-nya; template plugin tidak punya body
untuk disimpulkan, jadi deklarasinya harus bilang.

## Menulis pohon kembali

Builder-nya kecil, dan sample-nya memakai hampir semuanya. `withTree` membuka node, menjalankan blok, lalu
menutupnya. `addIdent` menulis nama yang akan di-resolve compiler di scope pemanggil. `addStrLit` menulis string
literal. `takeTree` menyalin subtree sekarang dari input dan memajukan cursor. `addSubtree` menyalin tanpa
memajukan, dan begitulah satu argumen menjadi dua:

```nim
proc transform(n: NifCursor): NifBuilder =
  result = createTree()
  let info = n.info
  var arg = callArgs(n)
  result.withTree CallX, info:
    result.addIdent "twice"
    result.addSubtree arg

var inp = loadPluginInput()
saveTree transform(inp)
```

Plugin itu mengganti `double(21)` dengan panggilan ke `twice(21)`, dan `twice` di-resolve sesudahnya, di modul
yang membuat panggilan. Jadi plugin mengeluarkan nama, bukan simbol yang sudah terikat, kecuali ia sengaja
menyalin simbol dari input-nya.

Tag ditulis sebagai nilai enum (`StmtsS`, `CallS`, `CallX`, `AddX`), bukan string. Kelima kelasnya, statement,
expression, type, pragma, dan substruktur yang bukan salah satunya, berbagi satu ruang ordinal dengan tag id
compiler (`doc/plugins.md:69-89`, dengan aturan ordinal bersama di baris 83). Imbalannya error kompilasi di dalam plugin untuk nama tag yang salah ketik,
bukan pohon rusak saat run time.

Compiler memvalidasi apa yang kembali, dan ia melakukannya saat plugin dibangun, bukan saat pohonnya disisipkan.
Builder yang menghasilkan `(add ...)` dengan dua anak ditolak dengan sumber plugin disebut di pesannya:

```
deps/double.nim(7, 3) Error: expected 3..3 children, got 2 [transform builds (add)]
FAILURE: .../bin/validator --nimcache:nimcache/<name>_v deps/double.nim
```

Tiga anak, karena tag aritmetika membawa lebih dari dua operand yang kelihatan di sumber: satu tipe di slot 0,
lalu operand kiri dan kanan. Input milik compiler untuk `a + 1` menulis `(add (i 64)a.0.<build id> 1)`, tiga
slot yang sama: tipenya, lalu simbolnya, lalu literal-nya. Operator yang dibangun tangan memasok tipenya
sendiri:

```nim
result.withTree AddX, info:
  result.withTree IT, info: result.addIntLit 64
  result.addIntLit 2
  result.addIntLit 3
```

Node itu bernilai `5`. Menyalin argumen bertipe ke slot tipe malah lolos cek arity dan mati kemudian di semantic
analysis, jadi aturannya: node tipe dulu, atau bentuk dua anak milik compiler tanpa menambah apa pun.

## Empat scope, satu mekanisme

Template plugin jalan di tiap call site. Jenis lainnya jalan di scope berbeda, dan `doc/plugins.md:12-18`
mendaftarnya: for-loop plugin yang dideklarasikan pada `iterator`, module plugin yang dideklarasikan sebagai
statement, type plugin yang menempel ke sebuah tipe, dan import plugin yang menempel ke sebuah `import`.

Module plugin menerima seluruh modul setelah semantic analysis dan harus mengembalikan seluruh modul. Begitulah
transformasi satu modul tetap berupa suntingan pohon, bukan sekumpulan hook per call site:

```nim
{.plugin: "deps/erase".}

echo "kept"
block:
  echo "erased"
```

Dengan plugin yang melewati statement `block` di top level, program mencetak `kept` saja. Block yang dihapus
hilang sebelum code generation, bukan dilewati saat run time.

For-loop plugin dideklarasikan pada iterator tanpa body, dan ia dipanggil untuk `for` loop yang memanggil
iterator itu. Input-nya seluruh loop, bukan call site. Variabel loop-nya bertipe sesuai element type yang
dideklarasikan iterator, jadi iterator yang menyebutkannya memberi plugin variabel bertipe dan body yang bersih:

```
(forcall countTo
 (callargs 3)
 (unpackflat (let :i.0 . . (i 64).))
 (stmts (discard (add (i 64)i.0 1))))
```

Itu `iterator countTo(n: int): int {.plugin: "deps/peek".}` dengan body berbunyi `discard i + 1`, dan `: int`
yang dideklarasikan itulah asal `(i 64)`. Dump 6.0.0 mencetak tipenya sebagai `(i 64).`. Hilangkan tipe kembaliannya dan
element type-nya jadi `void`, jadi variabelnya muncul tanpa tipe dan body yang menyebut `i` sudah berupa node error saat
plugin melihatnya. Di 6.0.0 node error itu membawa `infix` asli dan pesan type mismatch, dan teksnya tidak lagi
berbunyi "must not be discarded":

```
(stmts
 (discard
  (err
   (infix (ochoice ...) i.0 1)
   "Type mismatch at [position] i + 1 ... expected: int8 but got: void")))
```

Jadi jenis ini bisa dipakai untuk transformasi body asal iterator-nya bilang apa yang ia hasilkan, dan body yang
diterima plugin sudah diperiksa penuh, dan itulah yang membuat penulisan ulang sadar-tipe mungkin. Dokumentasi
mendaftar jenis ini di satu baris tabel (`doc/plugins.md:12-18`) tanpa aturan maupun contoh, jadi bab ini
menyebut scope dan syaratnya sekaligus, bukan mengajarkan jenisnya.

Import plugin adalah yang paling lain, dan layak dipisahkan di kepala pembaca. `import (path/foo) {.plugin:
"v2".}` menyebut path modul dan executable yang sudah dibangun, bukan berkas `.nim` yang di-resolve terhadap
modul pengimpor (`doc/plugins.md:425-447`). Di nimony 6.0.0, path modul yang hilang menghentikan build di import:

```
main.nim(2, 1) Error: cannot open file: path/foo
```

Pesannya menyebut path modul dan bukan berkas di bawah toolchain, jadi string import plugin itu nama modul di search
path biasa. Executable-nya harus ada sebelum build mencapainya. Contoh in-tree-nya `src/v2`, yang memanggil compiler Nim
2 lewat shell dan mengisi cache dengan NIF hasil sem untuk satu modul penuh (`doc/plugins.md:444`).

## Di mana plugin tinggal

Path di pragma di-resolve relatif terhadap berkas yang memuat string-nya, bukan relatif terhadap call site.
Perbedaan itu punya akibat yang kelihatan saat template diekspor:

```
a/lib.nim            mendeklarasikan template tagged*(s: string) {.plugin: "deps/tagger".}
a/deps/tagger.nim    plugin yang disebut lib.nim
b/main.nim           mengimpor ../a/lib dan memanggil tagged("hi")
b/deps/tagger.nim    umpan dengan nama plugin yang sama
```

Dikompilasi dari `b`, dengan plugin bernama sama duduk di sebelah `b`, program mencetak hasil
`a/deps/tagger.nim`, dan `b/deps/tagger.nim` tidak pernah dikompilasi. Executable-nya mendarat di cache build
yang sedang jalan, bukan di cache modul yang mendeklarasikan pragma: build ini menulis `b/nimcache/tagq1479x`,
dan `a/nimcache` tidak pernah dibuat. Nama executable adalah tiga huruf pertama nama berkas plugin ditambah hash, jadi
cari pola itu dan bukan nama plugin-nya (`tagq1479x` di sini; plugin sampel memberi nama seperti `douo1cpz51`;
`src/nimony/semos.nim:120-128`). Program kedua di dalam `a` mengompilasi sumber yang sama lagi ke cache-nya
sendiri, dan itu sebabnya cache ini per build, bukan per plugin. `doc/plugins.md:176-196` menyatakan aturan
resolusinya; probe-nya adalah cek bahwa aturan itu berlaku saat dua kandidat ada.

Build graph memperlakukan plugin sebagai leaf: node modul mendaftar executable plugin yang mungkin ia jalankan
sebagai input, dan executable itu output dari node `pluginbuild`, jadi driver membangunnya lebih dulu dan
memeriksa ulang modul saat salah satunya berubah (`src/nimony/deps.nim:2156-2158`). Itu sebabnya suntingan
plugin bukan rebuild penuh, dan plugin yang tidak pernah dipanggil modul yang berubah juga tidak dibangun ulang.

## Cache, dan satu panggilan yang menjaganya jujur

Invocation plugin di-cache berdasarkan checksum pohon input-nya, bukan jam. `runPlugin` menghitung checksum itu,
menamai berkas input dan output menurutnya, dan memakai ulang output-nya saat berkas-berkas itu masih berlaku
(`src/nimony/semos.nim:1081-1082` untuk checksum di nama berkas, `:1095-1098` untuk uji pemakaian ulang). Dua call site menghasilkan dua input dan dua kali jalan; call site yang sama
di build berikutnya menghasilkan satu berkas dan nol kali jalan.

Itu benar untuk plugin yang jawabannya hanya bergantung pada input-nya, dan salah untuk plugin yang membaca hal
lain. Plugin yang membaca berkas skema, tabel konstanta, atau template akan ter-memo selamanya: berkasnya berubah,
input-nya tidak, dan build terus memakai ekspansi lama. Obatnya satu panggilan:

```nim
dependsOn "extra.txt"
```

`dependsOn` melaporkan pembacaannya, dan compiler menjalankan ulang plugin saat berkas yang disebut lebih baru
dari output yang di-cache (`doc/plugins.md:695-733`). Bedanya mudah dilihat dengan plugin yang menggemakan isi
berkas:

```
             build pertama   setelah extra.txt diubah
tanpa dependsOn    first                  first
dependsOn          first                  second
```

Ada dua batas saat berkasnya bukan satu path. Hanya path yang ada yang dicatat, jadi membuat berkas yang dicari plugin
tetapi tidak ditemukan tidak membatalkan apa pun. Direktori adalah kasus lain. Dokumentasi mencatat bahwa ia hanya
melacak tambah dan hapus entri langsung dari direktori itu (`doc/plugins.md:719-724`). Di 6.0.0 itu tidak terjadi:
dengan `dependsOn` pada direktori, plugin dijalankan ulang di setiap build, meski tidak ada yang berubah, dan suntingan
di tempat pada berkas di dalamnya terlihat. Tanpa `dependsOn`, plugin tetap di-cache dan suntingan yang sama tidak
terlihat. Dokumentasi dan compiler tidak sepakat di sini, jadi sebut setiap berkas yang penting, dan uji kasus direktori
sendiri sebelum mengandalkannya.

Sumber plugin itu sendiri adalah satu-satunya berkas yang tidak jatuh ke jebakan itu. Ia adalah input bagi node modul, jadi menyuntingnya menjalankan ulang plugin dan memeriksa ulang modul, sementara berkas data yang dibaca plugin tetap tak terlihat sampai `dependsOn` menyebutnya.

Ada satu hal lagi sebelum menulis plugin yang membaca berkas: di 6.0.0, `readFile` dideklarasikan `.raises`
(`lib/std/syncio.nim:616`), jadi plugin yang memanggilnya harus menangkapnya:

```
deps/note.nim(4, 11) Error: cannot call a routine marked as `.raises` outside of a `try`..`except` block
```

Plugin yang butuh deklarasi dari modul lain memanggil `loadForeignModule` dengan suffix modul, atau dengan simbol,
lalu `findDecl` pada hasilnya. Panggilan itu hanya membaca berkas `.s.nif` semchecked milik modul tersebut, dan ia
mencatat berkas itu sebagai dependensi, jadi plugin dijalankan ulang saat modul itu berubah
(`src/nimony/lib/plugins.nim:1149-1173`, `doc/plugins.md:764-775`). Uji `found(m)` sebelum kamu memakai modulnya. Untuk
modul yang belum di-semcheck oleh build ini, dan untuk modul standard library, `found` bernilai `false` dan tidak ada
yang dicatat. Di nimony 6.0.0 suffix yang tidak dikenal memberi `found(m)` bernilai `false`, dan itu bukan error.

## Apa yang NIF beli di sebuah build

Hal kedua yang dibahas bab ini adalah alasan desain ini ada, dan versi jujurnya lebih kecil dari "NIF bikin build
cepat". Tiga sifat yang bekerja, dan ketiganya sifat format, bukan sifat sistem plugin.

Deklarasi dan pemakaian adalah token kind yang berbeda (`doc/design.md:80`). Compiler bisa menjawab "ini
dideklarasikan di mana" dan "siapa yang memakai ini" dari representasinya, tanpa mencocokkan nama atas teks,
dan plugin mendapat informasi yang sama gratis: `symText` dan simbol di pohon adalah identitasnya, bukan ejaan
yang harus di-resolve lagi.

Simbol dimuat malas. NIF punya format indeks pendamping yang memungkinkan compiler menarik satu simbol saat
dibutuhkan, bukan membaca satu modul penuh, dan `doc/design.md:81` menyebutnya "most essential for incremental
compilations". Header sebuah modul bisa dibaca tanpa membaca body-nya, jadi perubahan di satu modul tidak
memaksa compiler membaca ulang antarmuka semua modul di atasnya.

Modul adalah node terpisah dalam satu graph. Tiap modul punya node pemeriksaan semantiknya sendiri, dan driver
menjalankan graph, bukan daftar: nifmake adalah "a make-like tool that is used by Nimony to implement parallel
and incremental compilation" (`src/nifmake/nifmake.nim:7-9`), menjadwalkan dari ready queue (`src/nifmake/nifmake.nim:693-754`), dan
baris perintah di build yang gagal berbunyi `nifmake -j run`. Plugin adalah node lain di graph itu. Karena itu
ia tidak menyerialkan build yang ia ikuti: ia dibangun sekali, di-cache per input, dan dipakai bersama oleh
setiap modul yang memanggilnya. Bagian paralelnya milik build graph, bukan milik plugin. Tidak ada di bab
ini yang membuat plugin konkuren, dan plugin yang menulis berkas bersama dari dua modul sekaligus adalah bug yang
kamu tulis sendiri.

Biaya NIF sama konkretnya. Penulis plugin bekerja dengan tag sebuah IR compiler, bukan dengan AST yang dirancang
untuk manusia, dan input-nya snapshot yang dibekukan: plugin tidak bisa bertanya ke compiler kecuali dengan
meminta deklarasi tipe yang ia butuhkan. Itu pokok bahasan `needTypes`, yang membuat compiler menambahkan
deklarasi yang disebut plugin ke input kedua dan menjalankan plugin lagi (`doc/plugins.md:230-277`). Plugin yang
tidak pernah memeriksa tipe tidak membayar apa pun, dan yang memeriksa memintanya satu level sekaligus, bukan
satu simbol sekaligus.

## Saat plugin salah

Ada empat kegagalan yang perlu dikenali, karena pesannya tidak menyebut "plugin".

Plugin yang menulis pohon kosong menghentikan build dengan `??? Error: expression expected`, menunjuk call site.
`???` itu posisi sumber yang hilang dari output plugin, bukan diagnostic yang rusak: output-nya tidak punya
lokasi karena builder-nya tidak menulis satu pun.

Plugin yang ingin melaporkan masalah mengembalikan `errorTree`, dan compiler mencetaknya sebagai error
compile-time:

```
??? Error: stop here
```

Itu cara yang didokumentasikan untuk menolak argumen (`doc/plugins.md:782-796`), dan pesannya muncul tanpa berkas
dan baris kecuali plugin menyediakannya. Kedua bentuk jalan. Kembalikan sebagai seluruh output, atau tambahkan
di dalam builder lain (`result.addTree errorTree("must be an integer", arg)`), di mana overload yang menerima
cursor melaporkan posisi argumennya sebagai `main.nim(3, 9) Error: must be an integer`. Yang benar-benar
meng-assert di dalam builder adalah `tagText` yang dipanggil pada simbol: ia mengindeks tabel tag dengan tag id
cursor (`src/nimony/lib/plugins.nim:167-169`), dan simbol tidak punya tag id.

Sumber plugin yang tidak ada tidak dilaporkan sebagai plugin yang hilang. String pragma template di-resolve di bawah
`src/lib` toolchain, dan build mati di parser:

```
nifler2: cannot read the input file
FAILURE: .../nifler2 --deps parse .../src/lib/deps/nothere.nim ...
```

Baca path di baris itu: ia memberi tahu di mana compiler mencari. Path di bawah `src/lib` toolchain berarti string pragma-nya di-resolve sebagai modul
library, dan berkas plugin-nya tidak ada di path yang disebut.

Bentuk keempat tidak punya pesan compiler sama sekali. Import plugin yang file modulnya ada, tetapi executable-nya tidak
ada, dijalankan sebagai perintah, dan shell yang mengeluh. Dengan `import (path/foo) {.plugin: "v2".}` dan
`path/foo.nim` ada:

```
/bin/sh: v2: command not found
nifmake: command failed (exit code 127): v2 path/foo.nim ...
```

Jadi build yang berhenti dengan exit code 127 dan satu baris shell bukan toolchain rusak: executable plugin-nya tidak
ada di path yang dipakai build.

## Nim 2 delta

*Apa yang dilakukan Nim 2.* Macro adalah routine dengan dua bagian: kode Nim yang jalan di compiler dan pohon
`NimNode` yang ia kembalikan. `std/macros` adalah API-nya, dan macro dipanggil seperti template.

*Apa yang dilakukan Nimony.* Plugin adalah program terpisah yang dikompilasi ke kode native, dijalankan sebagai
subprocess, membaca NIF dan menulis NIF. Tidak ada API pohon in-process dan tidak ada cara
menyerahkan callback ke compiler. `std/macros` tetap menyediakan `NimNode` demi kompatibilitas, tetapi tiap macro jalan sebagai executable terpisah, seperti plugin (`doc/language.md:5315-5324`).

*Apa yang rusak kalau kamu mempertahankan kebiasaan itu.* Macro yang di-port dan membangun hasilnya dengan memanggil
proc helper di modul yang sama sekarang jadi program yang harus memuat input, mentransformasinya, dan
menyimpannya, dan helper-nya harus ada di dalam plugin, bukan di modul yang memakainya. Macro yang membangun `NimNode` dengan `std/macros` tetap kompil. Di modul tempat ia didefinisikan, kode sesudah macro boleh memanggilnya, tetapi tipe atau signature routine yang memakainya ditolak pada build baru: `macro 'm' is used before it is compiled: in its own module only code after it can expand it, not types or signatures; move it to a separate module`. Setelah cache build berisi build sebelumnya, file yang sama bisa ter-build dan jalan, jadi penolakannya bergantung pada cache; macro yang mengembalikan non-tipe memberi `not a type` saat cache sudah hangat. Taruh macro di modulnya sendiri kalau tipe atau signature membutuhkannya. Di pin, `macro` dengan parameter `untyped` masih bisa
dikompilasi dan dijalankan, yang membuat kebiasaan lama terlihat didukung: `doc/differences.md:20` bilang compiler plugin
menggantikan macro. Macro masih ada untuk kompatibilitas, dan tiap macro dikompilasi menjadi executable terpisah, jadi
perlakukan macro yang masih hidup sebagai compatibility surface dan tulis transformasi baru sebagai plugin.

## Samples

`samples/19-plugins-nif/plugins.nim`, dikompilasi dan dijalankan di nimony 6.0.0. `nimony n -r` pada berkas yang sama
mencetak tiga baris yang sama:

```
$ nimony c -r samples/19-plugins-nif/plugins.nim
infix
add
42
```

Tiga baris. Dua yang pertama datang dari satu plugin yang dipakai dua kali, sekali lewat parameter `untyped` dan
sekali lewat yang `typed`: plugin melaporkan tag yang diterimanya, dan tag-nya berbeda karena argumen kedua sudah
di-resolve dan di-lower. Yang ketiga adalah plugin yang mengganti `double(21)` dengan `twice(21)`, yang kemudian
di-resolve dan dijalankan compiler. `block` yang dihapus module plugin mencetak apa pun tidak, dan itu hal
keempat yang dicek sample ini.

## Cek

1. Tulis template plugin yang menerima satu argumen `untyped` dan mengembalikannya apa adanya, lalu panggil
   dengan expression yang nilainya kamu cetak. Jelaskan kenapa output program adalah expression-nya, bukan input
   plugin-nya.
2. Ubah parameternya ke `typed` dan bandingkan kedua input yang di-cache. Decode keduanya dengan `tools/niftools bif2nif` (build dari source 6.0.0, lihat di atas), atau baca dengan `strings`. Sebutkan tiga perbedaan di antara keduanya,
   satu di antaranya harus berupa simbol.
3. Tulis plugin yang membaca berkas teks dan mengeluarkan isinya sebagai string literal. Build dua kali dengan berkas
   diubah di antaranya, catat bahwa output-nya tidak berubah, lalu tambahkan `dependsOn` dan build lagi.
4. Buat plugin mengeluarkan `(add ...)` dengan tangan dan dua anak, lalu catat pesan validator-nya. Sesudah itu
   taruh node tipe di slot pertama dan dua int literal sesudahnya, dan catat apa yang dicetak programnya. Coba
   juga mengirim argumen bertipe di tempat tipe itu seharusnya.
5. Pindahkan sumber plugin ke direktori kedua dan tinggalkan umpan bernama sama di direktori modul pemanggil.
   Catat mana yang jalan, dan di mana executable-nya ditulis.

