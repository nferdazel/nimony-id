---
chapter: 20
title: The Standard Library You Can Rely On
job: Tour only the modules proven at the pin (`syncio`, `strutils`, sequence helpers from `system` and `sequtils`, `tables`, `sets`, `atomics`) and state the rule for using any other.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: [samples/20-stdlib/stdlib.nim]
glossary_added: [proven module, Table, Keyable, HashSet, sequtils, atomic operation, MemoryOrder]
---

# Standard Library yang Bisa Kamu Andalkan

## Untuk apa bab ini

Bahasa hanya berguna sejauh kode yang tidak perlu kamu tulis sendiri. Bab ini menyusuri bagian standard
library yang terbukti jalan di commit yang di-pin, dan memberimu tes yang menentukan apakah modul di luar
tur itu pantas masuk program kamu. Daftarnya pendek dengan sengaja. Sebuah modul layak diandalkan ketika
programnya jalan, bukan ketika berkasnya ada, dan bukan ketika dokumentasi Nim 2 masih mengingatnya.

## Aturannya: kehadiran, bukan reputasi

Tiga fakta kelihatan seperti izin, padahal bukan.

Berkas bernama `lib/std/<name>.nim` di checkout pin memberitahumu bahwa modul itu dimaksudkan ada. Itu tidak
memberitahumu bahwa fungsi yang kamu mau diekspor dari sana, dan tidak memberitahumu bahwa modulnya
terkompilasi. `import std / <name>` yang berhasil memberitahumu sedikit lebih banyak: berkasnya ketemu dan
level atasnya ter-parse. Itu tidak memberitahumu bahwa bagian yang kamu butuhkan jalan. Hanya run yang
memberi tahu.

Tesnya dua baris dan satu perintah:

```nim
import std / [syncio, deques]

var q = initDeque[int]()
q.addLast(1)
echo q.len
```

Itu mencetak `1` di pin, jadi `std/deques` terpakai, dan kamu boleh lanjut. Ganti modul dan panggilannya dengan
yang kamu butuhkan. Kalau import-nya ditolak, modulnya tidak ada. Kalau aksinya gagal, modulnya ada dan tidak
terpakai untuk keperluan kamu.

Mode kegagalannya layak dikenali dari pesannya. Modul yang hilang ditolak di import dengan `cannot open file: <path>`,
sambil menyebut path yang dicoba compiler: `std/strformat`, `std/re`, `std/seqs` dan `std/regex` semuanya gagal
begitu di nimony 6.0.0. Dua yang pertama adalah modul Nim 2 biasa. Edisi 0.6.3 menyebut bahwa compiler host
mencetak `a2` untuk `fmt"a{1 + 1}"` dan `true` untuk satu pencocokan regex. Edisi ini menjalankan dua panggilan itu di
Nim 2.4.4, host Nim 2 di sini: `a2`, dan `true` untuk `match("abc", re"a")`. `std/seqs` dan `std/regex` bukan modul di pohon 6.0.0. `std/cookies` ada di pohon dan
bisa di-import, jadi ia tidak masuk daftar ini. Modul yang ada tapi tidak mengekspor yang kamu mau gagal
belakangan, di panggilannya. Kedua pesan itu sama-sama jawaban.

Tur di bab ini bukan pengganti tes itu. Ia catatan bahwa tesnya sudah dijalankan, di commit ini, untuk
lima modul dan untuk helper collection yang menyertainya.

Pin juga membawa guide standard library sendiri, `doc/stdlib.md`, dengan bagian untuk `system`, `syncio`,
`strutils`, `unicode`, `hashes`, `tables`, `sets`, `paths`, `dirs`, `envvars`, `appdirs`, `memfiles`,
`encodings`, `wordwrap`, `logging`, `rawthreads`, `stacktraces`, `streamio`, `channels`, `parklocks`, `tls`,
modul-modul HTTP dan `crypto` (`doc/stdlib.md:11-784`). Baca untuk signature dan untuk desain di balik sebuah
modul. Jangan baca sebagai bukti bahwa sebuah panggilan jalan: itu referensi, dan daftar di bab ini yang sudah
diperiksa terhadap referensi itu.

## `std/syncio`: `echo` dan overload-nya

Setiap contoh di buku ini dimulai dengan `import std / syncio`, dan `echo` sebabnya. Di pin `echo` adalah
template `varargs` (`lib/std/syncio.nim:513-517`) yang meneruskan tiap argumen ke overload `write`, dan
kumpulan overload-nya tetap (`lib/std/syncio.nim:378-419` pada 6.0.0): `string`, `bool`, `int64`, `int32`,
`uint64`, `uint32`, sembarang tipe enum, `char`, `float`, `float32`, dan `cstring`.

Sebelas itu kumpulan default, bukan daftar tertutup. `seq` tidak ada di dalamnya, begitu juga object buatan
kamu sendiri, jadi `echo @[1, 2]` dan `echo p` sama-sama error, dan pesannya adalah seluruh kumpulan overload
yang dicetak ulang dengan tipe kamu setelah `expected:` (`lib/std/syncio.nim:516`). Tidak ada konversi `$`
yang diperiksa; Bab 11 sudah bilang `$` buatan sendiri tidak menolong. Yang ditambahkan bab ini adalah separuh
lainnya: overload `write` yang kamu deklarasikan sendiri ditemukan di call site, jadi `proc write(f: File; p: P)`
membuat `echo p` mencetak teks kamu, dan sebelas yang kamu terima di pesan error adalah default modulnya, bukan
satu-satunya kemungkinan. Cetak collection elemen per elemen, atau bangun string lalu cetak itu.

Sisa modulnya sama literal-nya. `write` menulis tanpa newline, `writeLine` menulis string ditambah newline, dan
`quit` menghentikan program dan tidak kembali (`lib/std/syncio.nim:577`). Membaca punya dua bentuk:
`readLine(f, s: var string): bool` mengembalikan apakah ada baris yang terbaca (`lib/std/syncio.nim:546`),
sedangkan `readLine(f): string` ditandai `{.raises.}` (`lib/std/syncio.nim:551`) karena stream-nya bisa gagal.
Sisi berkas dari modul ini, termasuk `readFile` dan `writeFile`, adalah bahan Bab 21.

## `std/strutils`: helper, dan yang bisa gagal

`std/strutils` berfokus ASCII menurut deskripsinya sendiri, dan sebagian besarnya total: diberi string, ia
mengembalikan string, angka, atau nilai kebenaran, dan tidak bisa gagal. `split`, `strip`, `join`, `repeat`,
`startsWith`, `endsWith`, `contains`, `replace`, `find`, `toUpperAscii` dan `toLowerAscii` semuanya punya
bentuk itu. Signature-nya layak dibaca sekali:

- `split(s, seps: set[char] = Whitespace, maxsplit = -1)` memecah pada sembarang karakter di sebuah set
  secara default, jadi `"a b".split` dan `"a,b".split(",")` adalah fungsi yang sama dengan pemisah berbeda
  (`lib/std/strutils.nim:386`, `:390`, `:394`).
- `strip(s, leading = true, trailing = true, chars: set[char] = Whitespace)` memangkas whitespace kecuali kamu
  menyebut karakternya (`lib/std/strutils.nim:1617`).
- `join(a: openArray[string], sep = "")` menerima sembarang sequence string, bukan hanya sequence literal
  (`lib/std/strutils.nim:470`).

Tiga nama tidak total, dan compiler bilang begitu sebelum kamu menjalankan apa pun. `parseInt(s): int` ditandai
`{.raises.}` (`lib/std/strutils.nim:1757`), begitu juga operator format `%` (`lib/std/strutils.nim:1498`) dan
`format` (`lib/std/strutils.nim:1612`). Memanggil salah satunya di luar blok `try` ditolak saat compile dengan
``cannot call a routine marked as `.raises` outside of a `try`..`except` block``, yang merupakan aturan sama
dengan yang diajarkan Bab 15 untuk routine buatan kamu sendiri. Tangkap `ErrorCode`, karena hanya itu yang
dilempar:

```nim
proc number(s: string): int =
  try:
    result = parseInt(s)
  except ErrorCode:
    echo "not a number: ", s
    result = -1
```

`number("42")` mencetak `42` dari `echo` si pemanggil, dan `number("4x")` mencetak `not a number: 4x` lalu
mengembalikan `-1`. Operator `%` berperilaku sama: `"$1 and $2" % [a, b]` adalah compile error di luar `try`,
dan di dalamnya menghasilkan `tea and tea` untuk dua argumen yang identik.

`ErrorCode` tidak perlu import. Ia enum yang di-include ke `system` dari sebuah fragmen
(`lib/std/system.nim:269`), dan `KeyError` salah satu anggotanya (`lib/std/errorcodes/errorcodes.nim:18`).
Tidak ada modul `std/errorcodes` untuk di-import: `import std / errorcodes` gagal dengan
`cannot open file: std/errorcodes`, dan kegagalan itu bukan tanda bahwa enum-nya tidak tersedia.

Pada 6.0.0 `std/strutils` juga punya `parseEnum[T]`, `parseFloat` dan `nimIdentNormalize`. `parseEnum` dan
`parseFloat` ditandai `{.raises.}`, jadi keduanya butuh `try` dengan cara yang sama seperti `parseInt`
(`lib/std/strutils.nim:1802`, `:1770`, `:658`).

## Sequence tanpa modul `seqs`

Programmer Nim 2 meraih modul `seqs`. Modul itu tidak ada di pin, dan tidak ada juga di Nim 2.4.4: helper
sequence-nya justru terbagi di dua tempat.

Dasar-dasarnya ada di `system`, yang tidak pernah kamu import. `add(s, elem)` menambahkan
(`lib/std/system/seqimpl.nim:219`), `setLen(s, newLen)` mengubah ukuran dan menuntut tipe elemen yang punya
nilai default (`lib/std/system/seqimpl.nim:355`), dan `delete(s, idx)` membuang satu elemen
(`lib/std/system/seqimpl.nim:388`). `pop(s)` juga ada di sana (`lib/std/system/seqimpl.nim:381`). Tiga nama itu
adalah yang dibutuhkan program pertama, bukan seluruh permukaan `system`, dan itulah sebabnya program semacam
itu bisa ditulis tanpa satu pun import library.

Sebagian besar sisanya ada di `std/sequtils`: `map`, `filter`, `keepIf`, `apply`, `all`, `any`, `count`,
`deduplicate`, `minIndex`, `maxIndex`, `cycle`, `zip`, `unzip`, `minmax`, dan dua yang mengagetkan karena tidak
ada di `system` — `delete(s, first, last)` untuk rentang (`lib/std/sequtils.nim:189`) dan
`insert(dest, src, pos = 0)` untuk sequence (`lib/std/sequtils.nim:210`).

`&` juga didefinisikan untuk sequence, selain untuk string. Pada 6.0.0 `xs & ys` pada dua sequence berhasil
dikompilasi (`func &*[T](x, y: sink seq[T])`, `lib/std/system/seqimpl.nim:413`), dan begitu juga bentuk
sequence-dan-elemen (`lib/std/system/seqimpl.nim:419`, `:425`). Untuk string, `&` didefinisikan untuk `string`
dengan `string`, untuk `string` dengan `char`, dan untuk `char` dengan `string` (`lib/std/system/stringimpl.nim:1047`, `:1075`, `:1076`).
`concat(a, b)` dari `sequtils` (`lib/std/sequtils.nim:27`) tetap berfungsi sebagai panggilan biasa.

`map` dan `filter` menerima nilai routine, bukan argumen sintaks, jadi tipe elemen dan hasilnya ditulis di
signature routine yang kamu lewatkan:

```nim
let doubled = @[1, 2, 3].map(proc (n: int): int = n * 2)
let even = @[1, 2, 3, 4].filter(proc (n: int): bool = n mod 2 == 0)
```

Dua-duanya jalan: `doubled[2]` adalah `6`, dan `even.len` adalah `2`. `mapIt` dan `it` juga ada dan lebih
pendek, dan pilihan di antara keduanya soal gaya, bukan kemampuan.

## `std/tables`: key, lookup, dan ketiadaan

Sebuah `Table[K, V]` adalah hash map dengan satu aturan yang membentuk setiap baris yang kamu tulis: membaca
key yang tidak ada melempar, sedangkan menulis tidak pernah melempar.

- `initTable[K, V]()` membuat tabel kosong (`lib/std/tables.nim:355`).
- `t[k] = v` menyimpan dan menimpa (`lib/std/tables.nim:218`), tanpa `{.raises.}`.
- `t[k]` membaca dan ditandai `{.raises.}`; saat key-nya tidak ada ia melempar `KeyError`
  (`lib/std/tables.nim:167-187`).
- `hasKey(t, k)` dan `contains(t, k)` menjawab tanpa melempar (`lib/std/tables.nim:126`, `:121`).
- `getOrDefault(t, k, fallback)` menjawab dengan nilai cadangan kamu (`lib/std/tables.nim:149`); bentuk satu
  argumennya menuntut tipe nilai yang punya default (`lib/std/tables.nim:141`).
- `getOrQuit(t, k)` mengakhiri program kalau key-nya hilang, setelah sebuah `assert`
  (`lib/std/tables.nim:158-163`). Itu fungsi yang tepat untuk key yang tanpanya program kamu tidak bisa
  lanjut, dan yang salah di semua tempat lain.

Karena satu pembacaan bisa melempar, membaca tabel di dalam routine yang tidak menangkap adalah compile error,
bukan kejutan saat runtime. Itu aturan yang sama dengan `parseInt`, dan perbaikannya sama bentuknya: tangkap
`ErrorCode`, atau tanya `hasKey` dulu, atau pakai `getOrDefault`. Sample bab ini memakai ketiganya, dan itu
gambaran yang jujur untuk kode tabel biasa di pin.

Iterasi memberimu `pairs`, `keys`, `values`, `mpairs` dan `mvalues` (`lib/std/tables.nim:252-270`). Tanpa
penghapusan, urutan yang mereka jalani adalah urutan penyisipan: tabel menyimpan pasangannya di sebuah data
sequence, dan `pairs` menjalani sequence itu (`lib/std/tables.nim:252-255`). Penghapusan mengubahnya. `Table.del`
tidak mempertahankan urutan, karena pasangan terakhir menempati tempat yang dihapus (`lib/std/tables.nim:309-312`).
`OrderedTable` adalah tabel yang mempertahankan urutan lewat `del` (`lib/std/tables.nim:431`, dan
`OrderedTable.del` di `:492`). Sebuah probe dengan tiga key membuktikannya: setelah `del("a")`, `Table` mencetak
`c` lalu `b`, dan `OrderedTable` mencetak `b` lalu `c` (`probes/g5/p20/del_order.nim`). Guide hanya menjanjikan urutan penyisipan sampai ada `del`, `pop` atau `take` (`doc/stdlib.md:381-383`), jadi kode yang
mungkin menghapus tidak boleh bergantung padanya. Akumulasikan sebuah jumlah, urutkan key
sendiri, atau cetak satu key yang kamu cari alih-alih membandingkan tabel yang dicetak.

Key harus memenuhi `Keyable`, yang dideklarasikan berkas yang sama sebagai `concept of Hashable` ditambah sebuah
`==` atas dua `Self` (`lib/std/tables.nim:6-7`), dengan `Hashable` dideklarasikan di `std/hashes`
(`lib/std/hashes.nim:13`). `string`, `int` dan tuple adalah key yang jelas. `seq[int]` juga key yang legal di
pin — `t[@[1, 2]] = "pair"` menyimpan dan tabelnya melaporkan panjang `1` — karena sequence punya `hash` dan
`==`. Itu layak diketahui sebelum kamu menyerialkan key gabungan jadi string.

## `std/sets`: nilai, bukan bitset

`HashSet[T]` membungkus `Table[T, bool]` (`lib/std/sets.nim:5-6`), jadi semua yang dikatakan bagian sebelumnya
soal key berlaku apa adanya: `Keyable` adalah syaratnya (`lib/std/sets.nim:5-8`), sequence adalah elemen yang
legal, dan `HashSet[int]` tetap bukan `Table[int, bool]`.

Permukaannya kecil. `initHashSet[T]()` (`lib/std/sets.nim:8`), `incl` dan `excl` (`:12`, `:16`), `contains`
(`:24`), `len` (`:46`), `clear` (`:20`), `intersection` (`:61`), dan dua yang menjawab pertanyaan sambil bekerja:
`containsOrIncl` mengembalikan true kalau elemennya sudah ada dan menyisipkannya kalau belum
(`lib/std/sets.nim:28`), dan `missingOrExcl` mengembalikan true kalau elemennya hilang dan membuangnya kalau ada
(`lib/std/sets.nim:34`). Di sample, `containsOrIncl("milk")` mencetak `true` dan `containsOrIncl("sugar")`
mencetak `false` sambil menambahkan elemen. Menyisipkan duplikat tidak mengubah apa pun, jadi `incl("hot")` dua
kali menyisakan panjang `1`.

Jangan tertukar dengan `set[char]`, yang merupakan bitset atas rentang karakter dan milik `system`. Pakai
`set[char]` ketika domainnya kelas karakter — itu yang diterima `strutils` untuk `split` dan `strip` — dan
`HashSet` ketika elemennya nilai dari tipe `Keyable` mana pun.

Pada 6.0.0 `std/sets` juga punya `OrderedSet[T]`, dengan `initOrderedSet[T]()`, `incl`, `excl` dan
`containsOrIncl`. Ia melakukan iterasi dalam urutan penyisipan (`lib/std/sets.nim:80-150`). Sebuah probe
membuktikan urutan penyisipan itu: `probes/g5/p20/ordered_set.nim` mencetak `b`, `a` dan `c` di bawah kedua
backend.

## `std/atomics`: operasi, bukan tipe

Ini satu-satunya modul di tur ini tempat kebiasaan Nim 2 harus dilepas, bukan disesuaikan. Nimony tidak punya
wrapper `Atomic[T]`. Header modulnya menyatakan desainnya dalam satu baris, "Atomics are operations, not type
properties" (`lib/std/atomics.nim:1-3`), dan kodenya cocok: kamu mendeklarasikan `var` biasa lalu memanggil
`atomicLoad`, `atomicStore`, `atomicFetchAdd`, `atomicExchange`, `atomicCompareExchange` dan kerabatnya padanya.

```nim
var hits = 0
discard atomicFetchAdd(hits, 1)
discard atomicFetchAdd(hits, 1)
echo atomicLoad(hits)      # 2
atomicStore(hits, 10)
echo atomicLoad(hits)      # 10
```

Setiap operasi menerima memory order, dan default-nya `moSequentiallyConsistent` (`lib/std/atomics.nim:49-50`),
yang paling ketat, jadi default-nya adalah default yang aman dan order adalah optimasi yang kamu tambahkan
ketika kamu bisa menyebut apa yang sedang kamu urutkan. Keenam order-nya adalah order C yang biasa
(`lib/std/atomics.nim:6-12`).

Ketakterbagiannya bukan sifat variabelnya. Tiap operasi di-lower ke builtin `__atomic_*` milik compiler C
dengan nama yang sama (`src/lengc/typenav.nim:87-100`), dan C yang dihasilkan tidak mendeklarasikan tipe
`_Atomic` (`lib/std/atomics.nim:2-3`): jaminannya datang dari builtin di panggilannya, dan itulah sebabnya
`var` biasa cukup.

Constraint-nya `Trivial`: integer, `bool`, enum, `ptr`, `pointer` (`lib/std/atomics.nim:14`). `string` ditolak
di panggilan dengan `string does not match constraint T`, dan pesan itu menyebut modul asal constraint-nya —
satu tempat lagi di mana pesannya memberi tahu aturannya. `AtomicFlag` ada sebagai `bool` tersendiri
(`lib/std/atomics.nim:16`) untuk kasus berbentuk flag.

Yang tidak diajarkan bab ini adalah thread kedua. Atomics soal operasinya yang tak terbagi, dan program
single-thread bisa memanggilnya dan melihat aritmetikanya. Bab 24 adalah tempat sisi lain pertanyaan itu berada.

## Modul lain mana pun

Untuk modul di luar tur, jalankan tes dua baris dan catat yang kamu lihat. Hasilnya punya tiga bentuk, dan
masing-masing memutuskan hal yang berbeda.

Modulnya tidak ada. `std/strformat` dan `std/re` gagal begitu di nimony 6.0.0, dan begitu juga `std/seqs` dan
`std/regex`. Kalau kamu sedang meraih `fmt"..."`, pakai operator `%` dari `strutils`, atau `&` untuk
penggabungan biasa. Kalau kamu meraih regex, pakai `std/rex`: ia bisa di-import dan berjalan di 6.0.0
(`re"a+b"` dengan `match` dan `find`). `re` adalah template yang didukung plugin di modul itu
(`lib/std/rex.nim:222`). `std/regex` tidak ada.

Modulnya ada dan panggilannya tidak. `std/json` bisa di-import dan `parseJson` menerima string, tetapi
`node["a"]` ditolak dengan `JsonTree does not match constraint T` dan daftar kandidat lengkap, karena `[]`
bukan accessor untuk pohon yang sudah di-parse. Jalur bacanya adalah `node{"a"}`, yang membutuhkan tree `var`,
karena `{}` menerima `var JsonTree` (`lib/std/json.nim:582`). Ia memberimu `JsonNode`, dan `getInt`, `getStr`
atau `kind` bekerja pada itu (`lib/std/json.nim:438`, `:443`). Dengan `let node`, `node{"a"}` ditolak dengan
`cannot pass node to var/out T parameter`. Guide pin tidak punya bagian `json` sama sekali
(`doc/stdlib.md:11-784`), jadi pembaca yang mencarinya tidak menemukan apa pun, dan bentuknya harus dipelajari
dari sebuah run.

Modulnya ada dan panggilannya jalan. `std/cookies` bisa di-import pada 6.0.0, dan `std/deques` serta
`std/heapqueue` masing-masing lolos import dan satu aksi. Putaran yang sama memuat dua peringatan.
`std/strtabs` bisa di-import lalu menolak `newStringTable()` dengan `too few arguments`, karena satu-satunya
konstruktor tanpa pasangan menerima mode (`lib/std/strtabs.nim:251`). Dan `std/logging`, yang didokumentasikan
penuh oleh guide pin (`doc/stdlib.md:503-526`), terkompilasi, menjalankan `info("started")`, dan tidak mencetak
apa pun: `info` adalah template yang mencatat ke handler terdaftar (`lib/std/logging.nim:404-409`), dan
mengimpor modulnya tidak mendaftarkan satu pun, jadi panggilannya senyap sampai kamu menambahkan satu.

Aturan buku ini mengikuti dari situ. Sebuah modul masuk tur ketika ada bab yang membawa run di pin, dan
pertanyaan terbuka di outline soal permukaan stdlib tetap terbuka: daftarnya tumbuh hanya dengan sample yang
terverifikasi, tidak pernah dari dokumentasi Nim 2 dan tidak pernah dari keberadaan sebuah berkas.

## Nim 2 delta

*Yang dilakukan Nim 2:* `std/strformat` dan `std/re` adalah import biasa, sequence punya operator `&`, dan
atomics berupa tipe wrapper, `var counter: Atomic[int]`, dengan anggota `load()` dan `store()`.
*Yang dilakukan Nimony:* `strformat` dan `re` tidak ada di 6.0.0, helper sequence tinggal di `system` dan
`std/sequtils`, `&` mencakup string dan sequence, dan atomic adalah variabel biasa dengan fungsi bebas yang
beroperasi padanya.
*Yang rusak kalau kebiasaannya dibawa:* `import std / strformat` menghentikan build di import, dan
`Atomic[int]` ditolak sebagai undeclared identifier. `xs & ys` pada dua sequence sekarang berhasil dikompilasi,
jadi kebiasaan itu tidak merugikan di sana. Penggantinya satu panggilan jauhnya di tiap kasus: `%` dari
`strutils`, `concat` dari `sequtils`, dan `atomicLoad` pada `var` biasa.

## Samples

`samples/20-stdlib/stdlib.nim`, dijalankan di nimony 6.0.0. `nimony n -r` pada berkas yang sama mencetak baris
yang sama:

```
nimony c -r samples/20-stdlib/stdlib.nim
```

Output yang diharapkan, yang dicetak verifier sample secara penuh:

```
42
not a number: 4x
-1
2
tea
2
tea and coffee
---
4
2 2
3 9
2 2
3
2 6
2
9
false
2
missing: milk
0
2
true
true
false
2
10
```

Baris demi baris: `parseInt` di balik `try` (`42`, lalu kegagalan yang tertangkap dan `-1`); `split` dan
`strip` pada record berpadding (`2`, `tea`, `2`); `join` dan `repeat` (`tea and coffee`, `---`); `add`,
`setLen` dan `delete` dari `system` (`4`, lalu `2 2`); `insert`, `delete` rentang dan `concat` dari
`sequtils` (`3 9`, `2 2`, `3`); `map` dan `filter` (`2 6`, `2`); jumlah tabel dengan satu jawaban `hasKey`
(`9`, `false`); pembacaan yang melempar ditangkap dan key hilang dilaporkan (`2`, `missing: milk`, `0`);
keanggotaan set (`2`, `true`, `true`, `false`); dan operasi atomic (`2`, `10`).

## Cek

1. Tulis probe dua baris untuk `std/heapqueue`: push tiga integer, cetak minimum yang di-pop. Output yang
   diharapkan: nilai terkecil yang kamu push.
2. `echo @[1, 2]` adalah error. Ubah satu hal supaya ia mencetak sesuatu yang informatif, tanpa menulis
   loop. Diharapkan: satu baris berisi kedua angkanya.
3. Panggil `parseInt` tanpa `try`. Diharapkan: compile error yang menyebut `.raises`, sebelum programnya
   jalan.
4. Baca `counts["milk"]` dari tabel di sample tanpa penjaga dan tanpa `try`. Diharapkan: compile error,
   bukan crash saat runtime.
5. Ganti `counts.getOrDefault("tea", 0) + 1` dengan `counts["tea"] + 1`, dan bungkus assignment-nya dalam `try`
   dengan cabang `except ErrorCode:`. `try` tanpa cabang ditolak, jadi cabangnya wajib. Diharapkan: output yang
   sama dengan sample.
6. Tanya apakah `std/cookies` ada di nimony 6.0.0, dan jawab dari output sebuah perintah, bukan dari ingatan.
   Diharapkan: modulnya ada di pohon dan bisa di-import. Edisi 0.6.3 bilang modul itu tidak ada.
