---
chapter: 14
title: Ownership and Borrow Checking
job: Show who owns a value, which aliasing and escaping-borrow shapes the compiler rejects, and why `move` is not a checked operation at this pin.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: [samples/14-ownership-borrow/ownership.nim]
glossary_added: [ownership, borrow, alias, moved-from state, ensureMove]
---

# Ownership dan Pemeriksaan Borrow

## Untuk apa bab ini

Bab 13 memberimu dua cara mencapai storage milik nama lain: `ref` yang dikelola dan `ptr` mentah. Bab
ini soal aturan yang datang bersama cara itu. Siapa yang bertanggung jawab atas sebuah nilai, kapan dua nama
boleh menunjuk storage yang tumpang tindih, dan apa yang compiler tolak sebelum program kamu sempat jalan.

Di pin ini compiler menegakkan tiga aturan, dan hanya tiga. Sebuah panggilan tidak boleh mengirim lokasi yang
sama sekali sebagai argumen mutable dan sekali sebagai argumen yang membaca storage pemanggil. Sebuah borrow
tidak boleh hidup lebih lama dari storage yang ia pinjam. Sebuah jalur yang sedang di-borrow tidak boleh
dimutasi selama borrow-nya berjalan. Sebagian besar yang programmer Nim 2 kelompokkan sebagai "ownership" tidak
ditegakkan di sini, pemeriksaan move yang paling atas, jadi paruh kedua bab ini menuliskan apa yang pin
lakukan, bukan mengajarkan aturan yang tidak dimiliki compiler-nya.

## Apa artinya "memiliki" sebuah nilai

Mulai dari yang assignment sudah lakukan. `var b = a` menyalin, dan kedua nama mencapai storage terpisah,
kecuali tipenya `ref`, yang berarti kedua nama mencapai satu cell (Bab 13). Jadi pemilik sebuah nilai
adalah nama yang salinannya dihancurkan di akhir scope-nya. Tidak ada yang menandainya di tipe, dan tidak ada
yang melacaknya saat runtime.

Compiler punya hook untuk momen itu — `=destroy`, `=dup`, `=copy`, `=wasMoved`, `=sink` — dideklarasikan di
`lib/std/system.nim:115-119`. Itu routine biasa yang dipanggil runtime; bukan flow analysis, dan sebuah tipe
bebas mendefinisikannya atau tidak. `string` dan `seq` memakainya untuk melepas buffer. `int` tidak butuh satu
pun dari itu. Pemindahannya, nanti di bab ini, adalah satu-satunya kasus ketika nilai nama lama berubah walaupun
tidak ada hook yang bekerja.

Tipe yang mendefinisikan `=destroy` juga harus mendefinisikan `=wasMoved`. Tanpanya compiler menolak tipenya:
`type 'H' has a '=destroy' but no '=wasMoved'` (`src/nimony/semmain.nim:615-616`).

`doc/language.md:958-1041` mendokumentasikan anotasi `owned` untuk tipe `ref` dan closure. Di pin ini anotasi itu
tidak berada di balik feature gate: field `owned nil Node` atau variabel `owned Node` compile tanpa pragma. Pragma
`{.feature: "ownedRefs".}` hanya melakukan satu hal: ia mengetik konstruksi object sebagai `owned`
(`src/nimony/sem.nim:6136`). Dengan pragma itu aktif, `let b = a` pada referensi owned gagal dengan
`'=dup' is not available for type <owned ref …>`, dan `owned seq[int]` ditolak dengan
`'owned' is only valid for 'ref' and closure types`. Bab ini tidak memakai anotasi itu, dan tidak ada aturan di
bawah yang bergantung padanya.

## Pemeriksaan aliasing di call site

Setiap panggilan diperiksa soal argumen yang tumpang tindih. Pemeriksaannya `borrowCheckForCall`, di
`src/nimony/contracts_fir.nim:4791-4833`, dan ia punya dua paruh.

Argumen mutable tidak boleh tumpang tindih dengan argumen immutable, kalau argumen immutable itu membaca storage
pemanggil. Kalau iya, panggilannya ditolak:

```
Error: mutable argument aliases with immutable parameter
```

Dua argumen mutable juga tidak boleh tumpang tindih, dan paruh itu berlaku begitu jalurnya bertumpuk:

```
Error: mutable argument aliases with mutable parameter
```

Kapan paruh kedua berlaku mudah dilihat. `swap(x, x)` pada dua parameter `int` ditolak
(`src/nimony/contracts_fir.nim:4831`), karena dua penulisan lewat satu lokasi membuat hasilnya bergantung pada
urutan callee menulis, dan tidak ada properti tipe yang bisa menyelamatkan itu. Field yang berbeda dari satu
object aman, dan `swap(p.x, p.y)` jalan — itu blok pertama sample bab ini.

Paruh pertama bergantung pada tipe, dan itu bagian yang layak dipelajari. `passedByPointer`
(`src/nimony/contracts_fir.nim:4889-4900`) menjawab satu pertanyaan — bisakah salinan milik callee berubah
karena mutasi lewat argumen lain? — dan ia menjawab iya pada empat kondisi:

- parameternya `lent`, atau `varargs`;
- tipenya view, misalnya `openArray`;
- nilainya dikirim sebagai const reference: di atas 24 byte kecuali tipe atau parameternya membawa `{.bycopy.}`, atau
  berukuran berapa pun kalau tipe atau parameternya membawa `{.byref.}` (`passByConstRef`, `src/nimony/sizeof.nim:322-329`; ambangnya `typeIsBig`,
  `src/nimony/sizeof.nim:298-304`);
- tipenya bisa memiliki heap.

`ownsNoHeap` (`src/nimony/contracts_fir.nim:4834-4888`) adalah daftar untuk yang keempat: integer, float, `bool`,
`char`, enum, range, `ptr`, `pointer`, `cstring`, set, array dan tuple dari semua itu, plus object tanpa destroy
hook yang semua field-nya ada di daftar. Apa pun yang tidak ia pahami diperlakukan sebagai memiliki heap,
sengaja konservatif.

Kondisi ketiga yang mengejutkan pembaca, karena tidak ada hubungannya dengan heap. Object polos berisi tiga
`int` berukuran 24 byte dan tetap disalin, jadi panggilannya compile; satu `int` lagi membuatnya 32 byte,
compiler mengirimnya sebagai const reference, dan panggilan yang sama ditolak:

```nim
type Obj24 = object
  a, b, c: int

type Obj32 = object
  a, b, c, d: int

proc f(x: var int, y: Obj24) = x = y.a
proc g(x: var int, y: Obj32) = x = y.a

var t = Obj24(a: 1)
var u = Obj32(a: 1)

f(t.a, t)     # compiles, prints 1: 24 bytes, disalin
g(u.a, u)     # Error: mutable argument aliases with immutable parameter: 32 bytes, const ref
```

Menambahkan `{.bycopy.}` ke `Obj32` membuat `g(u.a, u)` compile lagi, tanpa mengubah field-nya — pragma itulah
yang dibaca `passByConstRef` (`src/nimony/sizeof.nim:327`), jadi ukuran saja bukan aturannya.

Kondisi keempat punya satu titik buta yang disengaja. **Object warisan atau variant selalu dihitung memiliki
heap**, apa pun field-nya: `ownsNoHeap` mengembalikan false untuk object dengan penanda warisan — komentarnya
bilang "a derived value may own more" (`src/nimony/contracts_fir.nim:4877`) — dan untuk object `case`, jadi
parameter by-value dari salah satu bentuk itu adalah pointer untuk pemeriksaan ini, bahkan saat isinya hanya 16
byte data polos. Warisan belum jadi topik buku ini; kalimatnya ada di sini supaya pembaca tidak terkejut oleh
penolakan yang tidak bisa ia jelaskan dari field-nya.

Cabang heap adalah yang pertama ditemui pembaca, dan satu field membalikkannya:

```nim
type Plain = object
  x, y: int

type Named = object
  x: int
  name: string

proc update(a: var int, b: Plain) = a = b.x
proc updateNamed(a: var int, b: Named) = a = b.x

var plain = Plain(x: 1, y: 2)
var named = Named(x: 1, name: "n")

update(plain.x, plain)        # compiles, prints 1
updateNamed(named.x, named)   # Error: mutable argument aliases with immutable parameter
```

Aturan yang ditunjukkan kedua panggilan itu bukan "argumen tidak boleh tumpang tindih dengan induknya". Bunyinya:
**parameter by-value memblokir tumpang tindih dengan argumen mutable setiap kali ia membaca storage pemanggil** —
view, `lent`, `varargs`, nilai yang dikirim sebagai const reference (di atas 24 byte kecuali `{.bycopy.}`, atau berukuran berapa pun dengan `{.byref.}`), atau tipe yang bisa memiliki heap. Hanya kalau keempatnya salah, seperti pada salinan data polos
yang pendek, panggilannya compile.

`doc/language.md:2723-2730` memperlihatkan pemeriksaan ini dengan object dua `int` dan menyatakan panggilannya
error. Di pin ini program yang sama compile dan mencetak `1`. Contoh manual itu hanya benar untuk object dengan
field heap atau yang melewati 24 byte; buku mengajarkan aturan di atas, bukan contoh itu, dan ketidakcocokannya
tercatat di `ERRATA.md`.

## Borrow yang hidup lebih lama dari subjeknya

Aturan kedua soal view: `openArray`, `lent`, dan apa pun yang dikembalikan hasil `var T`. Nilai seperti itu
memegang borrow atas storage yang ia tuju, dan borrow-nya harus berakhir sebelum storage itu berakhir.

Menyimpannya di tempat yang hidup lebih lama dari pemiliknya ditolak. Menulisnya ke global adalah kasus paling
blak-blakan:

```nim
var g: openArray[int]

proc escape =
  var a = [1, 2, 3]
  g = toOpenArray(a)
```

```
Error: borrow of 'a' escapes the proc; it does not live long enough
Error: unsynchronized access to global variable 'g'; pass it to a `.sync` routine or use `{.cast(assumeSync).}`
```

Dua error, dan yang kedua sama sekali bukan soal borrow: aturan akses global dari Bab 13 berlaku di baris
yang sama (`src/nimony/contracts_fir.nim:4583-4590`). Pembaca yang hanya membaca baris pertama tidak akan tahu
kenapa assignment biasa ke global jadi masalah; harapkan keduanya.

Aturan yang sama berlaku di dalam satu proc, antar scope:

```nim
proc outlivesSource =
  var view: openArray[int]
  block:
    var a = [1, 2, 3]
    view = toOpenArray(a)   # Error: borrow of 'a' escapes its scope; it does not live long enough
```

View yang dikembalikan adalah bentuk ketiga, dan ia punya kalimat sendiri karena perbaikannya berbeda: ia hanya
boleh meminjam dari parameter pertama, dan tidak dari yang lain.

```nim
proc head(i: int; s: string): openArray[char] =
  result = s.toOpenArray(0, 1)   # Error: borrow of 's' escapes the proc;
                                 # a returned view can only borrow from the first parameter
```

Sebabnya calling convention. Parameter pertama routine yang mengembalikan view dikirim by reference, jadi
view-nya menunjuk ke storage pemanggil. Parameter setelahnya bisa jadi salinan milik callee — string pendek
menyimpan karakternya inline — dan view atas salinan akan menggantung. Pemeriksaannya `checkResultBorrow`
(`src/nimony/contracts_fir.nim:840-853`); paruh parameter pertama itulah sebabnya
`proc window(s: seq[int]): openArray[int]` di sample legal.

Hasil `var T` mengikuti aturan yang sama, dan dari situ pernyataan Bab 9 berasal. `validBorrowsFrom`
(`src/nimony/derefs.nim:279-353`) menjawab satu pertanyaan — apakah expression ini diturunkan dari parameter
pertama routine, atau dari pointer? — lalu pemeriksaan signature, pemeriksaan assignment (`trAsgn`, `src/nimony/derefs.nim:1382`), dan `trReturn` (`src/nimony/derefs.nim:571-591`) menolak sisanya:

```nim
proc p(a: int; b: var int): var int =
  result = b            # Error: a `var` result must be derived from the first parameter, but 'int64' is a plain value that cannot be borrowed from
```

Pesan itu berasal dari pemeriksaan signature, yang jalan sebelum body: parameter pertama `a: int` tidak punya apa-apa
untuk dipinjam, jadi signature-nya ditolak apa pun isi body-nya. Pesan itu menyebut apa yang harus diturunkan oleh hasilnya,
dan tipe parameter pertama `a` (`'int64'`, nilai polos). Compiler mencetak `int64` untuk `int` di target 64-bit ini. Dengan parameter pertama yang bisa
dipinjam, body-nya yang diperiksa: `proc p(a: var int; b: var int): var int = result = b` ditolak dengan
`cannot borrow from b` (`src/nimony/derefs.nim:1382`, di `trAsgn`; `return b` sampai ke pesan yang sama di `:578`, di `trReturn`), pesan yang sama seperti di 0.6.3. Manual menyatakan aturannya di `doc/language.md:2599-2612`,
dengan contoh `forward`. Dijalankan apa adanya di 6.0.0, `forward` ter-build dan `forward(q) = 5` mencetak 5, dan
pemakaian yang meminjam ditolak dengan `cannot borrow from forward(x)`, bukan dengan kata-kata manual.

Membaca nilai lewat borrow menyalinnya, jadi ia bebas keluar. Proc yang menyusuri seq dan mengembalikan elemen
pertamanya bukan mengembalikan view:

```nim
proc first(s: seq[int]): int =
  for x in s: return x
  return -1
```

## Jalur borrow selama iterasi

Iterasi meminjam jalur yang ia susuri. Selama loop berjalan, jalur itu tidak boleh dimutasi, dan aturannya
prefix exclusion: kalau `a.b.c` di-borrow, `a`, `a.b`, maupun `a.b.c` tidak boleh ditulisi, sementara saudara di
level yang sama tetap bisa ditulis (`doc/language.md:2767-2798`).

```nim
proc addItem(s: var seq[int]; val: int) = s.add val

var s = @[1, 2, 3]
for x in s:
  addItem(s, x)     # Error: 's' is borrowed and cannot be mutated
```

Error-nya dibangun di `checkBorrowConflict` (`src/nimony/contracts_fir.nim:714-735`; pesannya ada di baris 734),
dan ia menyebut jalur yang di-borrow, bukan callee-nya. Blok kedua sample adalah paruh yang legal: mengiterasi
`c.elements` sambil menulis `c.name` compile dan jalan, karena `name` adalah saudara dari jalur yang di-borrow.
Menyusuri seq yang sama lewat indeks juga legal — `for i in 0 ..< s.len: s[i] += 1` tidak pernah mengambil borrow
yang diambil bentuk `for x in`.

Borrow yang sama juga bertahan untuk argumen satu panggilan. Pada `show(s[0], clear(s))` argumen pertama
di-borrow sampai panggilan kembali, jadi argumen kedua tidak boleh memutasi `s`:

```nim
proc clear(s: var seq[string]): int =
  s.shrink 0
  result = 0

show(s[0], clear(s))  # Error: 's' is borrowed and cannot be mutated
```

View yang dibawa sebuah nilai juga memegang borrow. `let r = reader(s)` meminjam `s`, dan `s.add 4` ditolak
selama `r` masih dipakai di bawahnya (`doc/language.md:2799-2817`). Pragma `establishesBorrow` di manual
(`doc/language.md:2825-2840`) memberi tahu compiler bahwa hasil sebuah routine tetap memegang borrow atas
parameter pertamanya. Itu design intent manual, dan edisi ini memeriksanya. Routine beranotasi yang mengembalikan holder `ptr` diterima,
dan borrow itu bertahan melewati mutasi pemanggil: setelah `grab(s)`, `s.add 4` ditolak dengan
`'s' is borrowed and cannot be mutated` selama holder masih di scope, di `c` dan `n`. Borrow bertahan selama holder
masih di scope, bukan sampai pembacaan terakhirnya: `s.add 4` setelah pembacaan terakhir juga ditolak.

## `move` itu panggilan library; yang diperiksa adalah `ensureMove`

`move` bukan konstruksi bahasa. Di pin ini ia routine library, di `lib/std/system.nim:154-164`:

```nim
func move*[T: HasDefault](x: var T): T {.nodestroy, inline, noSideEffect.} =
  result = x
  x = default(T)
```

Ia menyalin nilainya keluar, lalu mengembalikan nama ke default tipe. `HasDefault` adalah concept
(`lib/std/system/defaults.nim:1`), jadi tipe tanpa nilai default tidak bisa dilempar ke `move` sama sekali. Doc
comment pada `move` (`lib/std/system.nim:155-162`) menjelaskan kenapa ini berbeda dari move yang disisipkan
compiler di last use: move itu hanya menjalankan `=wasMoved`, dan membiarkan nama dalam keadaan yang dihasilkan
hook itu.

Isi nama lama setelah `move`, diukur di pin ini:

| nilai yang dipindah | isi nama lama sesudahnya |
| --- | --- |
| `string` | `""`, `len` 0 |
| `seq[int]` | kosong, `len` 0 |
| `ref object`, bisa nil | `nil`. Nama tujuan juga bisa nil, jadi membacanya butuh guard. |
| `ref object`, tidak nil | ditolak: referensi tidak-nil tidak punya nilai default untuk dikembalikan |
| object dengan field `seq` dan `string` | kedua field dikosongkan |
| `int` | `0` |

Baris `int` adalah yang berubah sejak edisi 0.6.3, yang menampilkan 5 di sini. Di 0.6.3 `move` hanya menjalankan
`=wasMoved`, dan `int` tidak punya hook seperti itu. Di pin ini `move` menulis `default(T)` sendiri, jadi setiap
tipe yang punya default ikut direset, termasuk `int`. Nilai yang dipindah tetap 5, dan nama lama berisi 0.

Membaca nama lama setelah `move` compile di setiap baris tempat move-nya sendiri compile. Satu-satunya baris yang butuh guard adalah
referensi yang bisa nil, dan guard-nya diletakkan pada nama tujuan: `let o = move(c)` memberi `o` yang bisa nil,
jadi `o.n` saja ditolak dengan `cannot prove expression is not nil: o`. Tidak ada error yang bisa ditangkap di
nama lama, itu sebabnya bab ini tidak mengajarkan "compiler menghentikan use after move". Di pin ini ia tidak,
dan aturan yang diajarkan di sini akan salah di program berikutnya.

`=wasMoved` masih magic (`lib/std/system.nim:118`, `src/nimony/magics.nim:128`). Ia hanya bekerja di tempat sebuah
tipe punya spesialisasi: `string` (`lib/std/system/stringimpl.nim:296-297`), `seq[T]`
(`lib/std/system/seqimpl.nim:59-61`), dan beberapa tipe handle. Move yang dilakukan compiler menjalankannya dan
tidak lebih, jadi untuk tipe tanpa spesialisasi move itu tidak mengubah apa pun, dan nama lama tetap menyimpan
nilainya. Compiler tidak akan memberi tahu bahwa kamu memakainya lagi.

**`ensureMove` adalah yang diperiksa.** Ia dideklarasikan sebagai magic di samping deklarasi hook
(`lib/std/system.nim:122`), dan ia menanyakan analisis last-usage sebelum bertindak. Di dalam proc, memakai nama
setelah `ensureMove` menghentikan build:

```nim
proc handover =
  var a = "text"
  let b = ensureMove(a)
  echo b
  echo a          # Error: not the last usage of: a
```

Buang baris terakhir dan proc yang sama compile dan mencetak `text`, jadi beda yang dilihat pembaca persis
pembacaan kedua itu. Analisisnya `trEnsureMove` (`src/hexer/duplifier.nim:1696-1739`), error-nya dibangun di
`:1734`, dan `doc/language.md:3955-3971` mendokumentasikannya sebagai error statis saat move tidak bisa dibuktikan
aman. Jadi kalimat yang jujur harus dibatasi: membaca nama setelah `move` compile, membacanya setelah `ensureMove`
tidak. Pakai `ensureMove` kalau kamu mau compiler memeriksa penyerahannya.

Satu catatan lagi sebelum kamu memakainya: analisisnya hanya berjalan pada nama yang bisa ia lacak — `var`, `let`,
atau parameter `sink` di scope lokal. Variabel level modul ditolak apa pun yang menyusul, karena `isLastRead`
memang sengaja memperlakukan global sebagai tidak bisa dianalisis (`src/hexer/duplifier.nim:106-144`; cabang
global diberi komentar di baris 131). Jaga penyerahannya di dalam proc.

Hal yang sama berlaku untuk `sink`. Parameter `sink` menerima argumennya dan callee memiliki salinannya; variabel
pemanggil tidak tersentuh sesudahnya. Mengirim `string` ke parameter `sink string` membuat `payload` milik
pemanggil tetap terbaca `shared` setelah panggilan, dan `sink seq[int]` membuat `v.len` milik pemanggil tetap 3.
Apa yang compiler lakukan di balik itu bukan urusan bab ini; bentuk yang bisa diamati itulah yang ia ajarkan.

## Nim 2 delta

Nim 2 meng-compile panggilan yang Nimony tolak, dan bedanya ada pada kapan kamu tahu.

*Apa yang Nim 2 lakukan.* `take(s, s)` dengan `(var seq[int], seq[int])` compile dan mencetak `1` di Nim 2.4.0;
begitu juga loop yang menambahkan ke seq yang sedang ia iterasi, yang lalu mati saat runtime dengan
`the length of the seq changed while iterating over it`. Edisi 0.6.3 mengukur keduanya di Nim 2.4.0. Edisi ini
menjalankan ulang loop-nya di Nim 2.4.4, dan ia tetap mati dengan pesan itu. Edisi ini juga memastikan `take(s, s)`
masih ter-compile di sana. Angka `1` yang dicetak bergantung pada body-nya, dan body 0.6.3 tidak disimpan, jadi nilai itu dibawa dari 0.6.3.

*Apa yang Nimony lakukan.* Keduanya ditolak sebelum apa pun berjalan, di baris yang bermasalah:
`mutable argument aliases with immutable parameter` dan `'s' is borrowed and cannot be mutated`.

*Apa yang rusak kalau kebiasaannya dibawa.* Kode yang mengirim container dan elemennya ke panggilan yang sama —
bentuk `gotcha(myseq, myseq[0])` — berhenti compile, dan perbaikannya menyalin elemennya dulu atau memecah
panggilannya. Kode yang memutasi koleksi di tengah iterasi juga berhenti compile, dan perbaikannya loop indeks.
Kedua kegagalan itu murah; kegagalan Nim 2 adalah jawaban yang salah dan assertion runtime.

`move` berperilaku sama di kedua compiler, termasuk nilai yang ditinggalkannya: untuk `int`, Nim 2.4.4 juga memberi
0 pada nama lama (diukur untuk edisi ini), jadi program Nim 2 yang memindahkan string tetap jalan. Yang tidak ikut
pindah adalah anggapan bahwa compiler melacak move-nya tanpa diminta. `ensureMove` ada di keduanya, tapi Nim 2.4.4
merumuskan penolakannya berbeda (`cannot move 'a', which introduces an implicit copy`) dari
`not the last usage of: a` di pin ini.

## Samples

`samples/14-ownership-borrow/ownership.nim`, dikompilasi dan dijalankan di commit yang di-pin di kedua backend:

```
$ nimony c -r samples/14-ownership-borrow/ownership.nim
pair 2 1
during 1
during 2
name new
window 3 first 10
taken payload left 0
cell 7 gone true
kept shared payload shared
```

`nimony n -r` mencetak delapan baris yang sama. Delapan baris, dalam urutan itu. `tools/verify-samples.sh`
meng-compile dan menjalankannya di kedua backend bersama semua sample lain di buku ini, dan keluar 0 hanya kalau
semuanya jalan. Ia tidak membandingkan stdout, jadi delapan baris di atas adalah output yang diharapkan dan hal
yang dicek dengan mata.

## Cek

1. Tulis `take(a: var int, b: int)` lalu panggil `take(x, x)`. Ia compile. Ubah `b` jadi `seq[int]` dan panggil
   `take(s, s)`. Ia tidak. Sekarang buat `b` bertipe `array[25, uint8]` dan panggil `take(v[0], v)`, yang juga
   gagal. Sebutkan properti parameter kedua yang memutuskan di tiap kasus, satu kalimat masing-masing.
2. Ambil pasangan `Plain`/`Named` dari bab ini dan tambahkan satu field `string` ke `Plain`. Compile kedua
   panggilannya lagi dan sebutkan mana yang sekarang gagal, dan kenapa error-nya menunjuk `plain.x`, argumen
   mutable itu.
3. Tulis ulang loop `addItem(s, x)` sebagai loop indeks. Kedua versi melakukan kerja yang sama; sebutkan apa yang
   tidak diambil versi indeks.
4. Pindahkan sebuah `string` ke sebuah `let`, cetak panjang nama lamanya, lalu cetak nama lamanya itu sendiri.
   Tuliskan dugaan kamu sebelum menjalankannya, dan periksa nilai moved-from-nya cocok dengan kolom kedua tabel.
   Lakukan hal yang sama dengan `int`: apa yang kini dipegang nama lama? Lalu ganti `move` dengan `ensureMove`:
   catat apa yang berubah, dan kenapa kegagalannya datang sebelum program berjalan.
