---
chapter: 11
title: Objects, Enums, and Distinct Types
job: Model data with nominal `object` types, ordinal `enum` types and representation-sharing `distinct` types, and explain value copy at assignment.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/11-objects-enums-distinct/objects.nim"]
glossary_added: ["nominal type", "enum type", "borrow"]
---

# Object, Enum, dan Distinct Type

## Untuk apa bab ini

Bab 10 memilih container berdasarkan apa yang harus dilakukan data. Bab ini memberi nama pada datanya
sendiri. `object` memberi satu nama untuk sekumpulan field yang berhubungan, jadi routine bisa menerima
`Point` alih-alih dua integer dengan urutan yang harus diingat. `enum` menamai sekumpulan nilai tetap dan
mengurutkannya, jadi `Color` bukan pengganti `int`. Tipe `distinct` mempertahankan satu representasi dan menolak
bercampur dengan base-nya, jadi jarak dalam meter tidak bisa dijumlahkan dengan durasi dalam detik secara tidak
sengaja.

Ketiganya value type biasa, dan aturan dari Bab 10 tetap berlaku: assignment menyalin. Yang berubah adalah
apa yang diizinkan compiler untuk kamu campur. Object itu nominal, jadi dua object dengan field identik tetap dua
tipe. Nilai enum terurut dan bisa ditelusuri. Tipe distinct berbagi byte dengan base-nya dan tidak berbagi apa pun
selain itu.

## Object

Object adalah sekumpulan field bernama, masing-masing dengan tipenya sendiri (`doc/language.md:541-544`).
Mendeklarasikan satu berarti menamai tipe baru. Dua object yang kebetulan mirip tetap tipe yang berbeda.

```nim
type Point = object
  x: int
  y: int
```

Field yang tidak diisi constructor tetap punya nilai. Manual menyatakan bahwa constructor tidak perlu mengisi
setiap field (`doc/language.md:649`). Probe di bawah mengukur nilai field `int` yang dihilangkan di 6.0.0
(`probes/ch11/defaults`). Bab ini tidak menyebut nilai nol untuk `bool` atau `string`, karena keduanya tidak
diukur di sini.

Field juga boleh mendeklarasikan default-nya sendiri. Default itu berlaku untuk `Badge()` dan untuk field apa pun
yang dilewati constructor (`doc/language.md:717-731`). Pada probe yang sama, `Badge().label` mencetak `new`, dan
`Badge(level: 4).label` tetap `new`, karena constructor hanya mengisi `level`.

```nim
import std/syncio

type Point = object
  x: int
  y: int
type Badge = object
  label: string = "new"
  level: int = 1

var empty = Point()
echo empty.x
echo empty.y
echo Point(x: 1).y
echo Badge().label
echo Badge(level: 4).level
echo Badge(level: 4).label
echo Badge(label: "x").label
```

```
0
0
0
new
4
new
x
```

Dua kesalahan layak dikenali dari pesannya. Menyebut field yang tidak dimiliki tipe ditolak di constructor
(`probes/ch11/undeclared-field`). Melewati sebuah field bukan kesalahan. Field itu mengambil default-nya.

```nim
import std/syncio
type P = object
  x: int
echo P(z: 1).x
```

```
undeclared-field.nim(4, 1) Trace: instantiation from here
undeclared-field.nim(4, 8) Error: undeclared field: 'z' for type P
```

Sebuah field bisa dijangkau dari modul lain hanya kalau ditandai `*` (`doc/language.md:612-613`). Dari luar
modul, field tanpa tanda terbaca sebagai `undeclared field: 'hidden' for type Widget` (`probes/ch11/hidden-field`,
dengan `widget.nim` yang mendeklarasikan `hidden: int` tanpa `*`). Compiler tidak membedakan "disembunyikan" dari
"tidak ada", dan itulah intinya.

### Copy saat assignment

Object itu value. Operator assignment untuk tuple dan object menyalin tiap komponen (`doc/language.md:629`).
Sesudah disalin, kedua object itu mandiri (`probes/ch11/copy-plain`):

```nim
import std/syncio
type Point = object
  x: int
  y: int
var a = Point(x: 1, y: 2)
var b = a
b.x = 99
echo a.x
echo b.x
```

```
1
99
```

Salinan itu masuk ke dalam field. Object yang menyimpan `seq` menyalin elemen sequence-nya, sehingga menulis lewat
salinan tidak menyentuh aslinya (`probes/ch11/copy-seq-field`):

```nim
import std/syncio
type Bag = object
  items: seq[int]
var a = Bag(items: @[1, 2])
var b = a
b.items[0] = 99
echo a.items[0]
echo b.items[0]
```

```
1
99
```

Ini juga menjelaskan aturan parameter dari Bab 10. Parameter object by-value bukan place, jadi routine tidak bisa
menulis object milik pemanggil. `var` yang membuatnya bisa ditulis.

### Object itu nominal

Ini bagian yang harus dilepas pembaca berlatar C. Tuple itu struktural: dua tuple dengan tipe field sama dalam
urutan sama adalah tipe yang sama. Object itu nominal: dua object dengan field identik adalah tipe berbeda
(`doc/language.md:613-614`). Compiler menolak assignment-nya (`probes/ch11/nominal-assign`):

```nim
import std/syncio
type A = object
  x: int
type B = object
  x: int
var a = A(x: 1)
var b = B(x: 2)
a = b
```

```
nominal-assign.nim(8, 5) Error: type mismatch: got: B but wanted: A
```

Aturan yang sama berlaku untuk perbandingan. `==` bekerja antara dua nilai bertipe object yang *sama* dan
membandingkan field per field, termasuk isi sequence (`probes/ch11/eq-same`):

```nim
import std/syncio
type Point = object
  x: int
  y: int
echo Point(x: 1, y: 2) == Point(x: 1, y: 2)
echo Point(x: 1, y: 2) == Point(x: 1, y: 3)
```

```
true
false
```

Kesamaan itu bukan magic compiler. Itu generic library `func ==*[T: tuple|object](x, y: T): bool` di
`lib/std/system.nim:506-510`. Generic itu menelusuri `fields(x, y)` dan mengembalikan false pada field pertama
yang tidak sama. Field `seq` dibandingkan lewat `==` milik seq di `lib/std/system.nim:512`. Perbandingan dua tipe
object yang berbeda ditolak (`probes/ch11/eq-different`). Compiler mencetak `Type mismatch at [position]` dan
24 baris kandidat. Kandidat kedua dari terakhir menamai generic itu: `[2] expected: A but got: B (system.nim(506, 1))`.
`doc/language.md` tidak punya paragraf tentang kesamaan object. Itu documentation gap, dicatat di `ERRATA.md`,
bukan defect di bahasanya.

Yang dibutuhkan pembaca adalah konsekuensinya: tipe berbeda tetap tipe berbeda, jadi sebuah nama untuk data
membeli pemeriksaan, bukan komentar.

### Mencetak object butuh `$`

`echo` menulis tipe bawaan. Object buatan kamu bukan salah satunya, jadi `echo p` adalah type error. Error itu
mendaftar overload `write` yang dicoba compiler. Kutipan di bawah menampilkan dua dari sebelas kandidat pertama
(`probes/ch11/echo-object`):

```
write stdout, P(x: 1)
[2] expected: string but got: P
[2] expected: bool but got: P
...
```

`echo` tidak menerapkan `$` untukmu. Definisikan `$` dan terapkan sendiri (`probes/ch11/echo-dollar`):

```nim
import std/syncio
type Point = object
  x: int
  y: int
func `$`(v: Point): string =
  "(" & $v.x & ", " & $v.y & ")"
var p = Point(x: 11, y: 9)
echo $p
```

```
(11, 9)
```

Tanpa pemanggilan `$`, `echo p` gagal dengan cara yang sama (`probes/ch11/echo-plain-after-dollar`).

Hal yang sama berlaku untuk tipe distinct yang punya `$`: `echo $m` mencetak, dan `echo m` tidak
(`probes/ch11/distinct-dollar-echo` dan `probes/ch11/distinct-echo-plain`). Itu terdokumentasi, bukan bug.
Template `echo` di Nimony mengulang `unpack()` dan menulis setiap argumen, tanpa konverter `$`
(`lib/std/syncio.nim:513-516`). `doc/porting.md:393-394` menyatakan object tidak punya `$` generik, jadi
definisikan satu untuk tipe object itu. Untuk tipe distinct, `doc/porting.md:390` menyatakan `$` tidak di-borrow
secara otomatis.

> **Nim 2 delta — `echo` tidak lagi menerapkan `$` milikmu**
>
> *Apa yang dilakukan Nim 2* → `echo p` menemukan overload `$` dan mencetak `P1`, dari source yang sama
> (diukur di edisi 0.6.3, di `~/.local/opt/nim-2.4.0`, probe `nim2check.nim`).
> *Apa yang dilakukan Nimony* → template `echo` di atas menulis nilainya sendiri; `$` buatan kamu adalah routine
> yang kamu panggil, jadi tulis `echo $p`.
> *Apa yang rusak kalau kebiasaannya dibawa* → `echo` pada object gagal dengan `write stdout, P(x: 1)` plus
> daftar kandidat, dan perbaikannya bukan mendefinisikan `$` tapi menerapkannya.

## Enum

Enum menamai sekumpulan nilai tetap dan memberi mereka urutan (`doc/language.md:197-201`). Urutannya adalah urutan
deklarasi, dan `ord` mengembalikan posisinya. Enum tanpa hole itu ordinal, jadi bisa mengindeks array dan `for`
bisa menelusurinya. Probe di bawah menunjukkan keduanya (`probes/ch11/enum-basic`):

```nim
import std/syncio
type Color = enum
  red, green, blue
echo ord(red)
echo ord(blue)
echo red < blue
echo Color.green
var counts: array[Color, int]
counts[green] = 5
echo counts.len
for c in Color:
  echo c
```

```
0
2
true
green
3
red
green
blue
```

`$` bawaan mencetak nama nilai (`doc/language.md:243-245`). Ordinal eksplisit dan string nilai mengubah apa yang
dicetak `$`, seperti dua bagian berikut tunjukkan.

### Ordinal eksplisit, hole, dan nama

Sebuah nilai boleh diberi ordinal eksplisit. Nilainya harus menaik, dan nilai tanpa ordinal mendapat nilai
sebelumnya plus satu. Gap diperbolehkan (`doc/language.md:225-236`). Di 6.0.0, compiler menegakkan aturan
menaik (`src/nimony/semdecls.nim:946-949`, `probes/ch11/enum-descending`):

```nim
import std/syncio
type T = enum
  a = 5, b = 3, c
echo ord(c)
```

```
enum-descending.nim(3, 14) Error: enum field values must be in ascending order
```

Tulis daftarnya secara menaik. Daftar yang menaik bisa dibangun dan menyimpan ordinal yang kamu beri
(`probes/ch11/enum-explicit`):

```nim
import std/syncio
type Token = enum
  word = (2, "word")
  number = 4
  symbol = 89
echo ord(word)
echo ord(symbol)
echo word
```

```
2
89
word
```

Bentuk pasangan melampirkan string ke nilai, dan `$` mencetak string itu (`doc/language.md:243-258`).

Hole adalah harga dari ordinal eksplisit. Enum dengan hole bukan ordinal. Ia tidak bisa mengindeks array, dan
`inc`, `dec`, `succ` serta `pred` tidak tersedia (`doc/language.md:238-240`). Probe berikut menunjukkan error
`inc` (`probes/ch11/enum-hole-inc`):

```nim
import std/syncio
type Token = enum
  word = (2, "word")
  number = 4
var t = word
inc t
echo t
```

```
enum-hole-inc.nim(6, 1) Error: Type mismatch at [position]
inc t
[1] Token does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(17, 1))
[1] Token does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(21, 1))
```

Pada enum tanpa hole, `inc` tersedia, dan tidak ada yang menghentikannya keluar dari himpunan
(`probes/ch11/enum-inc`):

```nim
import std/syncio
type Color = enum
  red, green, blue
var c = red
inc c
echo c
echo succ(blue)
```

```
green

```

`succ(blue)` mengembalikan ordinal 3, yang bukan member, sehingga tercetak sebagai baris kosong. Probe berikutnya
menunjukkan nilai yang sama dengan ordinalnya dan sebuah perbandingan (`probes/ch11/enum-past-last`):

```nim
import std/syncio
type Color = enum
  red, green, blue
var c = blue
inc c
echo ord(c)
echo c == red
echo c
```

```
3
false

```

Dua sisi kasar, keduanya diukur di 6.0.0. Pertama, `low` dan `high` adalah proc bawaan atas sebuah `typedesc`
(`lib/std/system/basic_types.nim:116-119`). Di posisi argumen, nama tanpa kualifikasi merujuk ke proc itu, bukan
ke member enum. Jadi enum dengan member bernama `low` gagal pada `ord(low)`, dan pesannya tidak pernah menyebut
enum kamu (`probes/ch11/enum-low-name`):

```nim
import std/syncio
type Level = enum
  low, high
echo ord(low)
```

```
enum-low-name.nim(4, 1) Trace: instantiation from here
enum-low-name.nim(4, 9) Error: Type mismatch at [position]
ord(low)
[1] auto does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/system.nim(220, 1))
```

Member-nya sendiri utuh. `ord(Level.low)` adalah `0` (`probes/ch11/enum-low-qualified`). Jadi kualifikasikan
nilainya sebagai `Level.low`, atau hindari kedua nama itu.

```nim
import std/syncio
type Level = enum
  low, high
echo ord(Level.low)
```

```
0
```

Kedua, enum tidak punya pemeriksaan batas atas pada `inc` maupun pada konversi. `Color(7)` pada enum tiga nilai
bisa dibangun dan mencetak baris kosong (`probes/ch11/enum-literal-7`). `Color(-1)` yang dibangun dari variabel
juga begitu (`probes/ch11/enum-computed-neg`):

```nim
import std/syncio
type Color = enum
  red, green, blue
echo Color(7)
```

```

```

```nim
import std/syncio
type Color = enum
  red, green, blue
var n = -1
echo Color(n)
```

```

```

Probe menunjukkan tidak ada pemeriksaan runtime di 6.0.0. Alasannya ada di logika range compiler. Ini pembacaan
dari source, bukan hasil ukuran: `staticRangeBounds` di `src/nimony/contracts_fir.nim:879-890` hanya
mengembalikan batas untuk tipe range (`RangetypeT`), dan enum bukan tipe range.

Nim 2 menolak literal `Color(7)` saat compile, me-raise `RangeDefect` untuk nilai yang dihitung, dan me-raise
`OverflowDefect` pada `inc blue`. Fakta Nim 2 itu diukur ulang di Nim 2.4.4 (Homebrew) untuk edisi ini, dan
berlaku di sana. Nim 2.4.0, host edisi 0.6.3, tidak terpasang di sini, jadi pengukurannya dibawa dari 0.6.3. Kasus enum dicatat di `ERRATA.md` sebagai watch row, bukan
diajarkan sebagai perilaku benar. Jangan menelusuri enum melewati nilai terakhirnya, dan validasi integer hasil
konversi sebelum kamu mempercayainya.

## Tipe distinct

Tipe distinct adalah tipe baru yang diturunkan dari base type. Tipe itu tidak kompatibel dengan base-nya, dan
konversi eksplisit diizinkan di kedua arah (`doc/language.md:1123-1131`). Ia berbagi representasi base-nya dan
tidak berbagi apa pun selain itu (`probes/ch11/distinct-basic`):

```nim
import std/syncio
type Meters = distinct int
let m = Meters(4)
echo int(m)
echo sizeof(Meters)
echo sizeof(int)
```

```
4
8
8
```

Konversinya harus ditulis. Tidak ada arah yang implisit (`probes/ch11/distinct-literal`):

```nim
import std/syncio
type Meters = distinct int
var m: Meters = 5
```

```
distinct-literal.nim(3, 17) Error: type mismatch: got: int64 but wanted: Meters
```

Arah sebaliknya gagal dengan cara yang sama (`probes/ch11/distinct-to-int`):

```nim
type Meters = distinct int
var i: int = Meters(4)
```

```
distinct-to-int.nim(2, 20) Error: type mismatch: got: Meters but wanted: int64
```

`int64` di pesan-pesan itu bukan salah tulis. Di pin ini `int` dan `int64` adalah tipe yang sama, yang sudah
ditetapkan Bab 9. Nama yang dipakai sebuah pesan mengikuti expression, bukan base tipe distinct-nya. Literal `int`
menamai `int64` bahkan untuk `distinct int32` (`probes/ch11/distinct-int32-literal`). Nilai yang sudah bertipe
`int32` menamai `int32` (`probes/ch11/distinct-int32-value`):

```nim
import std/syncio
type Meters = distinct int32
var m: Meters = 5
```

```
distinct-int32-literal.nim(3, 17) Error: type mismatch: got: int64 but wanted: Meters
```

```nim
import std/syncio
type Meters = distinct int32
var v: int32 = 5
var m: Meters = v
```

```
distinct-int32-value.nim(4, 17) Error: type mismatch: got: int32 but wanted: Meters
```

Baca pesan yang kamu dapat. Jangan menganggap pesannya selalu menyebut `int64`.

Operator juga tidak diwarisi. `Meters(2) + Meters(3)` adalah type error, begitu juga `Meters(2) == Meters(2)`,
sampai kamu menulis operatornya (`probes/ch11/distinct-plus-none` dan `probes/ch11/distinct-eq-none`). Error
pertama mendaftar 17 baris kandidat untuk `+`, dan error kedua 24 untuk `==`. Tulis body-nya dulu. Body itu
menyatakan operasinya (`probes/ch11/distinct-with-bodies`):

```nim
import std/syncio
type Meters = distinct int
func `+`(lhs, rhs: Meters): Meters = Meters(int(lhs) + int(rhs))
func `$`(v: Meters): string = $int(v) & "m"
echo int(Meters(2) + Meters(3))
echo $Meters(4)
```

```
5
4m
```

Kalau operasinya persis operasi base-nya, `{.borrow.}` adalah jalan pintasnya (`probes/ch11/distinct-borrow`):

```nim
import std/syncio
type Meters = distinct int
func `+`(lhs, rhs: Meters): Meters {.borrow.}
echo int(Meters(2) + Meters(3))
```

```
5
```

`borrow` tidak menyalin body. Compiler membangkitkan body yang mengonversi tiap operand distinct ke base,
memanggil operasi base, lalu mengonversi hasilnya kembali (`src/nimony/semborrow.nim:17-73`). Ia tidak membawa
`noSideEffect` dari base, jadi operator yang seharusnya murni dideklarasikan dengan `func`
(`doc/porting.md:61-77`). Body yang ditulis tangan adalah hal yang sama yang dieja penuh, dan itulah yang kamu
butuhkan ketika operasinya bukan operasi base. `$` tidak di-borrow secara otomatis (`doc/porting.md:390`).

Base-nya tidak harus numerik. Tipe distinct atas sebuah object mempertahankan akses field base-nya lewat konversi,
dan menambahkan nama yang tidak dibawa field itu sendiri:

```nim
import std/syncio
type Reading = object
  value: int
type Sample = distinct Reading

var s = Sample(Reading(value: 7))
echo s.Reading.value    # 7
```

Sampel mencetak nilai ini sebagai baris terakhirnya.

Apa yang dibeli tipe distinct, dalam satu kalimat: layout field-nya milik base, aritmetikanya bukan miliknya, dan
routine yang meminta `Meters` tidak bisa diberi `int` atau `Seconds` secara tidak sengaja.

## Samples

Satu berkas membuktikan bab ini: `samples/11-objects-enums-distinct/objects.nim`. Jalankan lewat kedua backend.
Output-nya sama di keduanya:

```
$ nimony c -r samples/11-objects-enums-distinct/objects.nim
$ nimony n -r samples/11-objects-enums-distinct/objects.nim
```

Output-nya, berurutan:

```
1
2
9
0
0
new
4
a
1
b
99
10
11
(11, 9)
0
2
true
green
1
5
3
red
green
blue
2
89
word
number
symbol
4
4
8
8
5
4m
7
```

Lima baris pertama adalah intinya: `x`, `y`, `y` sesudah assignment, lalu dua default dari `Point()`. `new` dan
`4` adalah default field yang dideklarasikan dan override dari constructor. Lalu `a`, `1`, `b`, `99`: nama dan
elemen salinannya berubah sementara aslinya tetap miliknya sendiri. `10` dan `11` adalah penjumlahan by-value dan
`x` sesudah `moveRight`; `(11, 9)` adalah `$p`. Blok enum berjalan `0`, `2`, `true`, `green`, `1` untuk ordinal,
urutan, kualifikasi dan `ord` lewat method syntax, lalu `5`, `3`, dan tiga nilai yang ditelusuri `for`. `2` dan
`89` adalah ordinal eksplisitnya; `word`, `number`, `symbol` adalah yang dicetak `$`. Lalu `4`, `4`, `8`, `8` —
dua konversi dan dua ukuran — dan `5`, `4m` untuk `+` yang di-borrow dan `$` distinct. `7` terakhir adalah
pembacaan field lewat konversi distinct.

## Cek

1. Deklarasikan `type Point = object` dengan `x, y: int`, lalu `echo Point(x: 1).y`. Harapan: `0`.
2. Beri sebuah field default (`label: string = "new"`), cetak `Badge().label` dan `Badge(label: "x").label`.
   Harapan: `new` dan `x`.
3. Konstruksi dengan field yang tidak dimiliki tipe. Harapan: `undeclared field: 'z' for type P`.
4. Salin sebuah object dan ubah field pada salinannya. Harapan: aslinya tidak berubah.
5. Salin object yang field-nya `seq`, lalu tulis `b.items[0] = 99`. Harapan: `a.items[0]` masih `1`.
6. Deklarasikan dua object dengan satu field yang sama dan assign satu ke yang lain. Harapan: `type mismatch:
   got: B but wanted: A`.
7. `echo` sebuah object tanpa `$`. Harapan: `write stdout, P(x: 1)` dan daftar kandidat. Definisikan `$` untuk
   tipe itu, lalu cetak `echo $p`. Harapan: tercetak.
8. Cetak `ord(blue)`, `red < blue` dan `Color.green` untuk enum tiga nilai. Harapan: `2`, `true`, `green`.
9. Indeks `array[Color, int]` dengan `green` dan cetak `.len`. Harapan: nilai yang kamu simpan, lalu `3`.
10. Deklarasikan enum dengan `a = 2, b = 4, c = 89` dan panggil `inc` pada salah satu nilai. Harapan: tidak
    terbangun — enum-nya tidak lagi ordinal.
11. Namai sebuah nilai enum `low` atau `high` dan panggil `ord` padanya. Harapan: type error, bukan angka yang
    salah. Kualifikasikan sebagai `Level.low` dan `ord`-nya kembali `0`.
12. `inc` sebuah nilai enum di member terakhirnya. Harapan: terbangun dan nilainya tercetak sebagai baris
    kosong — jangan diandalkan; jangan `inc` nilai yang sudah `high`, bandingkan dulu.
13. Bangun `Meters(4)`, cetak `int(m)`, `sizeof(Meters)` dan `sizeof(int)`. Harapan: `4`, `8`, `8`.
14. Tulis `var m: Meters = 5`. Harapan: `got: int64 but wanted: Meters`.
15. Tulis `Meters(2) + Meters(3)` tanpa operator yang didefinisikan. Harapan: type error. Tambahkan
    `{.borrow.}` ke `+` dan cetak `int(...)`. Harapan: `5`.
