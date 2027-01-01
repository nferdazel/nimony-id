---
chapter: 10
title: Arrays, Sequences, and Tuples
job: Choose between fixed-size `array`, growable `seq` and heterogeneous `tuple`, with their slicing and unpacking rules.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/10-arrays-sequences-tuples/collections.nim"]
glossary_added: ["openArray", "view", "place", "tuple unpacking", "value semantics"]
---

# Array, Seq, dan Tuple

## Untuk apa bab ini

Bab 9 memilih routine berdasarkan tipe argumen. Bab ini memilih container berdasarkan apa yang harus dilakukan
data. Tiga bentuk menutupi sebagian besar kebutuhan: `array` kalau panjangnya sudah diketahui sebelum program
jalan, `seq` kalau tumbuh selama program jalan, dan `tuple` kalau bagian-bagiannya adalah sekumpulan field tetap
dengan tipe berbeda.

Ketiganya value. Meng-assign satu menyalinnya. Parameter by-value bukan place, jadi routine tidak bisa menulisnya;
lewatkan sebagai `var` kalau memang harus menulis. Itulah kenapa menulis satu elemen array tidak mengubah array
asal salinannya, dan kenapa parameter `seq` tidak bisa ditumbuhkan di tempat: `add` butuh `var`, jadi routine yang
mau lebih banyak elemen menyalin parameter ke `var` lokal dulu. Pilihan di antara ketiganya soal bentuk dan izin,
bukan kecepatan: mana yang bisa tumbuh, apa yang boleh mengindeksnya, dan apa yang dikembalikan sebuah slice.

## Tiga bentuk, satu keputusan

| Bentuk | Panjang | Tipe elemen | Akses |
| --- | --- | --- | --- |
| `array[N, T]` | tetap sebelum program jalan | satu, semuanya `T` | posisi, dengan tipe ordinal apa pun |
| `seq[T]` | tumbuh selama program jalan | satu, semuanya `T` | posisi mulai dari 0, plus `add` dan `pop` |
| `tuple` | tetap, satu slot per field | satu per field, dan boleh berbeda | nama field atau posisi |

`doc/language.md:372-403` mendefinisikan array, `:404-437` sequence, dan `:541-589` tuple. Garis yang memisahkan
dua yang pertama dari yang ketiga adalah homogenitas: `array` dan `seq` menyimpan satu tipe elemen, sementara
tuple adalah penyimpanan heterogen. Tuple boleh mencampur tipe:

```
import std/syncio
let mixed = (1, "a", true)
echo mixed[0]
echo mixed[1]
echo mixed[2]
```

```
1
a
true
```

## Array: panjangnya bagian dari tipe

Konstruktor array adalah sepasang kurung siku. Tipe elemen diambil dari elemen pertama, dan setiap elemen lain
harus bisa dikonversi ke tipe itu (`doc/language.md:384-387`):

```
import std/syncio
let a = [10, 20, 30]
echo a.len
echo a.low
echo a.high
let f = [1.0, 2, 3]
echo f[1]
```

```
3
0
2
2.0
```

`2` menjadi `2.0` karena elemen pertama menetapkan tipe elemen sebagai `float`. Tipenya bukan `array[10, 20,
30]`: sintaks kurung siku adalah konstruktor, dan `array[N, T]` adalah tipenya. Itu dua peran berbeda untuk
kurung siku yang sama, dan deklarasi `var xs: array[3, int] = [1, 2, 3]` memakai keduanya dalam satu baris.

Panjangnya harus diketahui sebelum program jalan. Menuliskannya dari variabel ditolak, dan pesannya menyebut
variabelnya alih-alih mengatakan "not constant":

```
import std/syncio
var n = 3
var a: array[n, int]
```

```
a2.nim(3, 14) Error: invalid array index type: n
```

Pemeriksaannya ada di `src/nimony/semtypes.nim:875` (dan `:881` untuk nilai yang tidak bisa dievaluasi). Panjang
konstanta bekerja (`const N = 3; var a: array[N, int]`, probe `const-length`). Sintaksnya punya dua bentuk, dan keduanya
tidak berarti sama (`doc/language.md:381-382`):

```
import std/syncio
var five: array[5, int]
var six: array[0..5, int]
echo five.len
echo six.len
```

```
5
6
```

`array[5, T]` adalah panjang: lima elemen, diindeks `0..4`. `array[0..5, T]` adalah rentang: batas bawahnya 0 dan
batas atasnya 5, jadi isinya enam. Bentuk panjang diubah menjadi rentang indeks `0 .. length-1` di
`src/nimony/semtypes.nim:886-893`. Kalau kamu mau jumlah, tulis jumlahnya; kalau kamu mau batas eksplisit, tulis
batasnya dan harapkan satu elemen lebih banyak daripada selisihnya.

Rentang dengan batas bawah berbeda memindahkan indeks yang valid dan tetap menjaga panjangnya:

```
import std/syncio
type Row = array[1..3, int]
var row: Row = [5, 6, 7]
echo row[1]
echo row.low
echo row.high
for x in row:
  echo x
```

```
5
1
3
5
6
7
```

Konstruktor tetap mengisi dari posisi pertama array, bukan dari indeks 1, dan loop `for` tetap mengunjungi
elemen secara berurutan. Mengindeks dengan 0 adalah error compile, karena compiler tahu nilainya di luar rentang:

```
import std/syncio
type Row = array[1..3, int]
var row: Row = [5, 6, 7]
echo row[0]
```

```
~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(516, 5) Error: value out of range: 0 notin 1..3 [in code expanded from a6.nim(4, 10)] [pass --verbose for the Final IR]
```

Error itu menunjuk ke dalam template `echo`, dan catatan `[in code expanded from a6.nim(4, 10)]` menunjukkan ekspresi
indeksnya. Pesan itu adalah pemeriksaan statis pada indeks literal. Dengan indeks variabel, kesalahan yang sama
tertangkap saat runtime, dan program keluar dengan pesan dari `lib/std/system/panics.nim:75-84`:

```
import std/syncio
let a = [10, 20, 30]
var i = 5
echo a[i]
```

```
index out of bounds: 5 notin 0..2
```

Exit code 1, tanpa nilai yang dicetak.

Dua bentuk di 6.0.0 masih lolos dari pemeriksaan: penyimpanan yang hook salin atau hapusnya punya efek samping, dan
pemanggilan yang mengoper nilai ke parameter `sink`. Pembacaan di handler `except` setelah body menulis ulang
indeksnya dulu lolos di 0.6.3; sekarang diperiksa. `ERRATA.md` mencatat dua bentuk yang tersisa di bawah `nim-lang/nimony#3001`.

Tipe ordinal apa pun bisa mengindeks array (`doc/language.md:379`), termasuk enum:

```
import std/syncio
type Color = enum red, green, blue
var counts: array[Color, int]
counts[green] = 5
echo counts[green]
echo counts.len
echo counts.low
echo counts.high
```

```
5
3
red
blue
```

Array itu tiga elemen karena `Color` punya tiga nilai, dan `low` serta `high` mengembalikan nilai tipe indeks —
dicetak lewat `$`-nya, makanya terbaca sebagai nama, bukan angka. Elemen yang tidak pernah ditulis membaca nilai
nolnya, sama dengan default yang didapat `var` level modul (Bab 3); `five[4]` di sample mencetak `0` karena alasan
itu.

Array hanya bisa ditulis di sebuah indeks kalau array itu sendiri bisa ditulis. `[]` bawaan mengembalikan `var T`
(`lib/std/system.nim:27`), jadi array `var` bisa ditulis lewat situ; array `let` tidak bisa:

```
import std/syncio
let a = [1, 2, 3]
a[0] = 9
```

```
~/.local/opt/nimony/6.0.0/lib/std/system.nim(39, 4) Error: cannot mutate expression a[0]
```

Penolakan itu berasal dari template `[]=` array di `lib/std/system.nim:36-39`. Pesannya menunjuk ke `:39`, varian
yang menerima indeks `SomeInteger` apa pun, sehingga penulisan tidak pernah sampai ke storage. Array disalin saat
assignment, jadi salinannya independen:

```
import std/syncio
var a = [1, 2]
var b = a
b[0] = 9
echo a[0]
echo b[0]
```

```
1
9
```

Array bisa disarangkan tanpa sintaks khusus: `array[2, array[2, int]]` adalah tabel dua-kali-dua, dan `grid[1][0]`
menelusurinya dalam dua langkah indeks.

## Seq: storage yang tumbuh

Sequence ditulis dengan konstruktor array yang sama ditambah `@` (`doc/language.md:406-408`):

```
import std/syncio
var xs = @[1, 2, 3]
xs.add 4
echo xs.len
echo xs.pop
echo xs.len
echo xs[0]
echo xs.high
```

```
4
4
3
1
2
```

`add` menambahkan satu elemen (`lib/std/system/seqimpl.nim:219`), dan `pop` menghapus lalu mengembalikan elemen
terakhir serta mensyaratkan sequence tidak kosong (`lib/std/system/seqimpl.nim:381`).

`&` menggabungkan sequence di pin ini. `xs & ys` menggabungkan dua sequence, dan `xs & 9` serta `0 & ys` menambahkan
satu elemen di kedua sisi (`lib/std/system/seqimpl.nim:413`, `:419`, `:425`):

```
import std/syncio
var xs = @[1, 2, 3]
var ys = @[4, 5]
var zs = xs & ys
echo zs.len
```

```
5
```

`add` tetap hanya menerima satu elemen. `xs.add ys` gagal, karena sequence bukan elemen dari `xs`:

```
import std/syncio
var xs = @[1, 2, 3]
var ys = @[4, 5]
xs.add ys
```

```
b5.nim(4, 3) Error: Type mismatch at [position]
xs. add, ys
[2] expected: int64 but got: seq[int64] (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/seqimpl.nim(219, 1))
[1] expected: string but got: seq[int64] (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/stringimpl.nim(567, 1))
[1] expected: string but got: seq[int64] (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/stringimpl.nim(593, 1))
[1] expected: string but got: seq[int64] (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/stringimpl.nim(1078, 1))
```

Untuk menambah sequence dengan sequence lain, pakai `&` untuk membangun sequence baru, atau tambahkan elemennya satu per
satu. Overload `&` untuk string dan char ada di `lib/std/system/stringimpl.nim:1047`, `:1075`, dan `:1076`.

Cara lain untuk mendapatkan storage adalah `newSeq`, yang menginisialisasi elemennya dengan default (`0` untuk `int`,
`lib/std/system/seqimpl.nim:76`):

```
import std/syncio
var ys = newSeq[int](4)
echo ys.len
echo ys[3]
```

```
4
0
```

Literal kosong tidak punya tipe elemen untuk diinferensi, jadi ia butuh anotasi di sisi kiri:

```
import std/syncio
let e = @[]
echo e.len
```

```
b6.nim(2, 9) Error: could not infer type for T
b6.nim(3, 1) Trace: instantiation from here
b6.nim(3, 7) Error: undeclared field: 'len' for type auto
```

Baris pertama menyebut tipe yang tidak bisa diinferensi compiler, yaitu `T`. Dua baris berikutnya adalah error lanjutan
di pemakaian `e`, yang tidak punya tipe. Taruh anotasinya di deklarasi untuk memperbaikinya.

`let e: seq[int] = @[]` terbangun. Panjang sequence kosong adalah `0` dan `high`-nya `-1`
(`lib/std/system/seqimpl.nim:372`); berbeda dengan array, sequence kosong adalah value biasa yang bisa kamu tumbuhkan:

```
import std/syncio
let e: seq[int] = @[]
echo e.len
echo e.high
```

```
0
-1
```

Sequence disalin seperti value lain: assignment menyalin elemennya, dan routine yang menerima sequence secara
by-value tidak bisa mengubah sequence pemanggil sama sekali. Menumbuhkan salinan tidak mengubah aslinya:

```
import std/syncio
var a = @[1, 2]
var b = a
b.add 3
echo a.len
echo b.len
```

```
2
3
```

Melewati pemanggilan, aturannya lebih ketat daripada "salinannya independen": parameter sequence adalah value, dan
`add` butuh `var`, jadi menumbuhkan parameter itu sendiri ditolak.

```
import std/syncio
proc grow(xs: seq[int]): int =
  xs.add 3
  result = xs.len
```

```
b8.nim(3, 3) Error: cannot pass xs to var/out T parameter
```

Salin dulu ke `var` lokal. Lalu routine mengembalikan panjang yang lebih panjang dan sequence pemanggil tidak berubah:

```
import std/syncio
proc grow(xs: seq[int]): int =
  var copy = xs
  copy.add 3
  result = copy.len

var s = @[1, 2]
echo grow(s)
echo s.len
```

```
3
2
```

Ini aturan parameter `var` yang sama dengan yang dijelaskan Bab 8, dilihat dari sisi container: argumen untuk `add`
harus berupa place, dan parameter by-value bukan place.

Mengindeks sequence diperiksa berbeda dari array. `[]` untuk `seq` membawa klausa `requires`,
`i < s.len and i >= 0` (`lib/std/system/seqimpl.nim:245`), dan indeks yang buruk memicu itu sebagai assertion alih-alih
mencetak baris "index out of bounds":

```
import std/syncio
var xs = @[1, 2, 3, 4]
var i = 9
echo xs[i]
```

```
~/.local/opt/nimony/6.0.0/lib/std/system/seqimpl.nim(245, 41): i < s.len [AssertionDefect]
```

Exit code 1. Kedua container menolak kesalahan yang sama dengan dua cara berbeda; keduanya tidak mengembalikan nilai.

`@` juga mengonversi array menjadi sequence, dan konversinya menyalin:

```
import std/syncio
let fixed = [7, 8]
var grown = @fixed
grown.add 9
echo grown.len
echo fixed.len
```

```
3
2
```

## Slicing: salinan untuk `seq`, view untuk `array`

Slice ditulis dengan `..` atau `..<` di dalam kurung siku. Untuk sequence hasilnya adalah sequence baru dengan salinan
elemen (`lib/std/system.nim:715-719`), jadi menumbuhkannya tidak menyentuh sumbernya:

```
import std/syncio
var xs = @[1, 2, 3, 4]
var mid = xs[1..2]
mid.add 99
echo mid.len
echo xs.len
```

```
3
4
```

Batasnya di-clamp, bukan diperiksa: `xs[2..10]` mempertahankan apa pun yang dimiliki sumber mulai dari indeks 2, dan
batas bawah yang lebih besar dari batas atas menghasilkan sequence kosong, bukan error. Implementasinya meng-clamp
dengan `max(x.a, 0)` dan `min(x.b, s.len - 1)`, dan ia menetapkan panjang `(b - a) + 1` hanya ketika `b >= a`
(`lib/std/system.nim:715-719`):

```
import std/syncio
let xs = @[1, 2, 3, 4]
echo xs[2..10].len
echo xs[5..1].len
echo xs[1..^1].len
echo xs[0..<2].len
```

```
2
0
3
2
```

`^1` adalah indeks terakhir, jadi `xs[1..^1]` membuang elemen pertama; `..<` tidak menyertakan batas atasnya
(`lib/std/system.nim:641`, `:653`, `:669-673`).

Array tidak punya operator slice. `a[1..2]` gagal, karena overload slice dideklarasikan hanya untuk `string` dan `seq`
(`lib/std/system.nim:706`, `:715`, `:730`) dan array tidak punya kandidat:

```
import std/syncio
let a = [1, 2, 3, 4]
let sl = a[1..2]
```

```
d3.nim(3, 10) Error: Type mismatch at [position]
a[1 .. 2]
[1] array[0..3, int64] does not match constraint T (declared in .../lib/std/system.nim(26, 1))
[2] expected: int64 but got: HSlice[int64,int64] (declared in .../lib/std/system.nim(27, 1))
[2] HSlice[int64,int64] does not match constraint J (declared in .../lib/std/system.nim(28, 1))
... 18 more candidate lines
[2] expected: int64 but got: HSlice[int64,int64] (declared in .../lib/std/system/openarrays.nim(20, 1))
[2] expected: BackwardsIndex but got: HSlice[int64,int64] (declared in .../lib/std/system.nim(676, 1))
```

Listing itu punya 23 baris kandidat, setiap overload `[]` dan slice yang bisa dicoba compiler. Blok ini mencetak tiga
pertama dan dua terakhir; `...` mewakili 18 di tengah. Slice `seq` yang dibutuhkan pemanggilan ini ada di tengah
(`lib/std/system.nim:715`). Baris terakhir adalah compiler mencoba bentuk `^`, `BackwardsIndex`, yang bukan argumen ini.
Intinya ada di baris pertama: `[]` milik array sendiri menerima indeks integer, dan tidak ada overload yang menerima
array plus rentang.

Bersiaplah untuk noise lanjutan: binding yang gagal membuat `sl` tidak punya tipe, jadi `sl.len` gagal dengan
`undeclared field: 'len' for type auto`, dan `sl[0]` menghasilkan error sendiri dengan daftar kandidatnya. Ketiga statement itu bersama-sama mencetak 52 baris, termasuk baris `nifmake` dan `FAILURE` dari build driver (probe
`probes/ch10/slice-followon` di review sheet), jadi baca error pertama dan abaikan sisanya.

Jalur array adalah `toOpenArray`, view di atas storage array alih-alih salinan (`lib/std/system/openarrays.nim:157`,
`:161`). View itu read-only. Penulisan lewat view ditolak, bahkan ketika array-nya `var`:

```
import std/syncio
var letters = [10, 20, 30, 40]
let view = letters.toOpenArray(1, 2)
view[0] = 99
echo view.len
echo letters[1]
```

```
d5.nim(4, 1) Error: Type mismatch at [position]
view[0] = 99
[1] openArray[int64] does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/system.nim(34, 1))
[1] expected: array[I, T] but got: openArray[int64] (declared in ~/.local/opt/nimony/6.0.0/lib/std/system.nim(36, 1))
... 16 more candidate lines
```

View yang bisa ditulis adalah `toMutOpenArray` (`lib/std/system/openarrays.nim:183`), dan ia butuh array `var`. Sample
memakainya:

```
import std/syncio
var letters = [10, 20, 30, 40]
let view = letters.toMutOpenArray(1, 2)
view[0] = 99
echo view.len
echo letters[1]
```

```
2
99
```

Menulis lewat view mengubah array. `let` mengikat view, bukan storage: view adalah pointer plus panjang
(`lib/std/system/openarrays.nim:6`, `:10`, keduanya `{.view.}`), dan `[]`-nya mengembalikan `lent T` untuk `openArray`
(`lib/std/system/openarrays.nim:17`) dan `var T` untuk `MutOpenArray` (`:20`). Array `let` tidak bisa menghasilkan view
yang bisa ditulis:

```
import std/syncio
let letters = [10, 20, 30, 40]
let view = letters.toMutOpenArray(1, 2)
view[0] = 99
```

```
d10.nim(3, 12) Error: cannot pass letters to var/out T parameter
```

Membaca lewat view `let` tidak masalah. `toOpenArray` di atas array `let` terbangun, dan `view[0]` mencetak `20`:

```
import std/syncio
let letters = [10, 20, 30, 40]
let view = letters.toOpenArray(1, 2)
echo view[0]
```

```
20
```

Pemeriksaan read-only untuk view ada di `borrowsFromReadonly` (`src/nimony/derefs.nim:490-520`); kasus view di
`:513` memeriksa local tempat view dibangun. Penulisan lewat view karena itu butuh array `var` dan `toMutOpenArray`.
Sample berakhir dengan kombinasi itu.

Tipe yang sama dipakai routine untuk menerima kedua container tanpa konversi (`doc/language.md:449`):

```
import std/syncio
func total(v: openArray[int]): int =
  result = 0
  for x in v:
    result = result + x

let arr = [1, 2, 3]
let sq = @[4, 5]
echo total(arr)
echo total(sq)
echo total([6, 7, 8])
```

```
6
9
21
```

Parameter `var openArray` menulis kembali ke pemanggil, baik pemanggil mengoper array maupun sequence:

```
import std/syncio
proc bump(v: var openArray[int]) =
  v[0] = v[0] + 100

var a = [1, 2, 3]
bump(a)
echo a[0]
```

```
101
```

Tanpa `var`, penulisan ditolak. `v[0] = 0` pada parameter `openArray` biasa gagal di assignment dengan
`Type mismatch at [position]`, bukan error `var` (probe `openarray-noframe`, exit 1). Deklarasikan parameternya sebagai
`var openArray[int]` kalau routine memang harus mengubahnya.

Satu aturan dari Bab 9 berlaku di sini, dan bab ini tidak mengulangnya: `[]` bawaan untuk array dan untuk sequence
mengembalikan `var T` (`lib/std/system.nim:27`, `lib/std/system/seqimpl.nim:245`), itulah kenapa kedua container ini
bisa ditulis tanpa mendeklarasikan `[]=`. Container yang kamu tulis sendiri mengikuti aturan di Bab 9, bukan salinannya di sini.

## Tuple: field, urutan, dan salinan

Tuple adalah produk berurutan: urutan field tetap, masing-masing dengan tipenya sendiri. Dua tipe tuple adalah tipe
yang sama kalau mendefinisikan field yang sama dengan urutan yang sama, dan panduan menambahkan bahwa nama-namanya
juga harus sama (`doc/language.md:547-550`). Bangun satu dengan kurung, sesuai urutan field (`doc/language.md:541-550`):

```
import std/syncio
type Person = tuple[name: string, age: int]
var p: Person = (name: "Ada", age: 36)
var q: Person = ("Bob", 20)
echo p.name
echo p.age
echo p[0]
echo q.name
```

```
Ada
36
Ada
Bob
```

Konstruksi posisional dan bernama adalah tuple yang sama: tipe yang dideklarasikan menyediakan nama-namanya, jadi
`q.name` bekerja walaupun literalnya tidak punya nama. Urutan tidak opsional — `(36, "Ada")` untuk `Person` ditolak
dengan type mismatch yang mencetak kedua tuple,
`got: tuple[int64, string] but wanted: tuple[name: string, age: int64]`.

Yang tidak bekerja adalah sintaks object-constructor. `Person(name: "Ada", age: 36)` ditolak:

```
import std/syncio
type Person = tuple[name: string, age: int]
var p = Person(name: "Ada", age: 36)
echo p.name
```

```
e6.nim(3, 15) Error: expected type symbol for object constructor
```

Tuple mendapat bentuk kurung; pemanggilan dengan field bernama adalah milik `object`, yang dibahas Bab 11.

Nama tinggal di tipe, bukan di literal. Tuple yang ditulis tanpa tipe yang diharapkan hanya punya field posisional,
jadi meminta nama gagal:

```
import std/syncio
let q = ("Bob", 20)
echo q.name
```

```
e7.nim(3, 1) Trace: instantiation from here
e7.nim(3, 7) Error: undeclared field: 'name' for type tuple[string, int64]
```

Sebaliknya juga berlaku di pin ini, dan panduan tidak sepakat dengannya. Dua tipe tuple dengan tipe field yang sama dalam
urutan yang sama tetapi nama field berbeda bisa di-assign:

```
import std/syncio
type P = tuple[name: string, age: int]
type Q = tuple[label: string, years: int]
var p: P = ("Ada", 36)
var q: Q = p
echo q.label, q.years
```

```
Ada36
```

`doc/language.md:547-550` menyatakan nama-namanya juga harus sama; pin hanya membandingkan tipe field dan urutannya,
yang dinyatakan langsung oleh sumbernya — "only the type of the field is important" (`src/nimony/sigmatch.nim:2748`).
Itu disengaja sejak awal, bukan cacat, jadi buku mengajarkan perilaku pin dan mencatat `doc/language.md:547-550` sebagai
celah dokumentasi di `ERRATA.md`. Jangan memakainya sebagai rename — tidak ada yang menjamin kedua nama tetap bisa
dipertukarkan — dan jangan berasumsi compiler akan menolaknya.

Tipe tetap harus cocok. Mengubah tipe satu field gagal, dan pesannya menampilkan kedua sisi:

```
import std/syncio
type P = tuple[name: string, age: int]
type R = tuple[label: string, years: string]
var p: P = ("Ada", 36)
var r: R = p
```

```
e9.nim(5, 12) Error: type mismatch: got: tuple[name: string, age: int64] but wanted: tuple[label: string, years: string]
```

Tuple disalin field demi field saat assignment (`doc/language.md:629`). Routine yang menerimanya secara by-value tidak
bisa menulisnya. Penulisan lewat template `[]=` tuple (`lib/std/system.nim:34-35`), dan parameter by-value bukan
place, jadi compiler menolaknya:

```
import std/syncio
type Person = tuple[name: string, age: int]
proc setAge(p: Person) =
  p.age = 37
```

```
e12.nim(4, 4) Error: cannot mutate expression p[1]
```

Salinan itu independen. Mengubah salinan tidak mengubah aslinya:

```
import std/syncio
type Person = tuple[name: string, age: int]
var person: Person = ("Ada", 36)
var other = person
other.age = 37
echo person.age
echo other.age
```

```
36
37
```

Tuple `let` tidak bisa ditulis, dan pesannya menyebut field dengan posisi alih-alih nama, karena akses field
diturunkan menjadi `[]` (`lib/std/system.nim:26`) dan penulisannya lewat template `[]=`:

```
import std/syncio
type Person = tuple[name: string, age: int]
let p: Person = ("Ada", 36)
p.age = 37
```

```
e11.nim(4, 2) Error: cannot mutate expression p[1]
```

Unpacking adalah alasan tuple sering menjadi tipe kembalian untuk beberapa nilai. Ia bekerja di statement `var`, `let`,
dan `const` (`doc/language.md:1786`), `_` melewatkan sebuah field (`:1787-1795`), dan pola itu bisa disarangkan
(`:1817-1823`):

```
import std/syncio
proc pair(): (int, int) = (4, 2)
let (a, b) = pair()
echo a
echo b
let (x, _, z) = (1, 2, 3)
echo x
echo z
let (m, (n, o)) = (1, (2, 3))
echo m
echo n
echo o
```

```
4
2
1
3
1
2
3
```

Kalau nilainya adalah literal tuple, setiap nama di-assign langsung tanpa temporary (`doc/language.md:1804-1811`);
kalau nilainya adalah pemanggilan, tuple dibangun sekali dan dibaca berdasarkan posisi (`doc/language.md:1795-1802`),
yang penting kalau pemanggilannya punya efek.

Dua bentuk kecil melengkapi tipenya. Tuple satu field ditulis dengan koma di akhir, `(1,)`, dan koma itu boleh di setiap
konstruksi tuple (`doc/language.md:564-575`); tipenya juga bisa ditulis di section `type` dengan indentasi alih-alih
daftar field (`:580-588`).

## Memilih

- Panjang diketahui saat kamu menulis program, satu tipe elemen, tanpa tumbuh: `array`. Utamakan bentuk jumlah
  `array[N, T]`; pakai rentang hanya saat indeksnya sendiri membawa makna.
- Panjang ditentukan saat program jalan, satu tipe elemen: `seq`. Tumbuhkan dengan `add`, baca dengan `[]`.
- Sekumpulan field dengan tipe berbeda yang tetap, biasanya dikembalikan dari routine atau disimpan sebagai satu baris: `tuple`.
- Routine yang seharusnya menerima kedua container: terima `openArray[T]`. Tambahkan `var` hanya kalau harus menulis balik.
- Slice dari `seq` adalah salinan; slice dari `array` ditulis dengan `toOpenArray` dan merupakan view. Tentukan mana yang
  kamu butuhkan sebelum menulis kurung siku.

## Samples

`samples/10-arrays-sequences-tuples/collections.nim` — ketiga bentuk, slicing kedua arah, dan unpacking, di pinned
commit. Jalankan lewat kedua backend; outputnya sama di keduanya:

```
$ nimony c -r samples/10-arrays-sequences-tuples/collections.nim
$ nimony n -r samples/10-arrays-sequences-tuples/collections.nim
2
3
5
6
0
5
1
3
5
red
4
4
3
1
2
3
3
1
0
2
2
4
3
6
6
2
99
Ada
36
36
37
4
2
1
3
1
2
3
```

Empat angka pertama adalah array dua-kali-dua: panjangnya `2`, lalu `grid[1][0]`, lalu `5` dan `6` untuk bentuk jumlah
dibanding bentuk rentang. `0` adalah `five[4]`, elemen yang belum ditulis dan membaca nilai nolnya. `5`, `1`, `3` adalah
baris dengan indeks tidak mulai dari nol: elemen, `low`, `high`; `5` dan `red` adalah nilai array yang diindeks enum dan
`low`-nya. Bagian sequence menjalankan `4`, `4`, `3`, `1`, `2`: panjang setelah `add`, elemen yang di-pop, panjang
baru, elemen pertama, `high`. `3` dan `3` adalah panjang slice setelah `add`-nya sendiri dan panjang sumber yang tidak
berubah; `1`, `0`, `2` adalah slice yang di-clamp, terbalik, dan `^1`. Lalu `2`, `4`, `3` membandingkan salinan array-ke-sequence
dengan dua sequence yang di-assign, dan `6`, `6` adalah dua pemanggilan `openArray`. `2` dan `99` adalah panjang view dan
elemen array yang diubahnya. Sisanya adalah tuple: `Ada`, `36`, `36`, `37` untuk field bernama, akses posisional, dan
salinan, lalu tiga unpacking.

## Cek

1. Tulis `let a = [10, 20, 30]` dan cetak `a.len`, `a.low`, `a.high`. Harapan: `3`, `0`, `2`.
2. Tulis `let f = [1.0, 2, 3]` dan cetak `f[1]`. Harapan: `2.0`.
3. Tulis `var n = 3; var a: array[n, int]`. Harapan: `invalid array index type: n`. Ganti `n` dengan
   `const N = 3`. Harapan: ia terbangun.
4. Deklarasikan `array[5, int]` dan `array[0..5, int]`. Harapan panjang `5` dan `6`.
5. Deklarasikan `array[1..3, int] = [5, 6, 7]`, cetak `[1]`, `low`, `high`, lalu indeks `[0]`. Harapan: `5`, `1`,
   `3`, lalu `value out of range: 0 notin 1..3`.
6. Indeks array tiga elemen dengan variabel yang berisi `5`. Harapan: `index out of bounds: 5 notin 0..2`,
   exit code 1.
7. Tulis `var xs = @[1, 2, 3]; xs.add 4; echo xs.pop`. Harapan: `4`, dan `xs.len` setelahnya `3`.
8. Tulis `let e = @[]`. Harapan: `could not infer type`. Tambahkan `: seq[int]`. Harapan: ia terbangun dan `high`-nya
   `-1`.
9. Tulis `var a = @[1, 2]; var b = a; b.add 3`. Harapan: `a.len` adalah `2`, `b.len` adalah `3`.
10. Slice `@[1, 2, 3, 4]` dengan `[2..10]`, `[5..1]`, dan `[1..^1]`. Harapan panjang `2`, `0`, `3`.
11. Slice `[1, 2, 3, 4]` dengan `[1..2]`. Harapan: daftar 23 kandidat; slice `seq` yang dibutuhkan ada di tengahnya.
    Deklarasikan `var a = [10, 20, 30, 40]`, ganti slice dengan `toMutOpenArray(1, 2)` dan tulis
    `view[0] = 99`. Harapan: `2` dan `99`.
12. Tulis `func total(v: openArray[int])` dan panggil dengan array, sequence, dan literal. Harapan: nilai yang sama
    dengan yang dicetak sample, dari ketiganya.
13. Deklarasikan `type P = tuple[name: string, age: int]` dan dua nilai `("Ada", 36)` dan `(name: "Bob", age: 20)`.
    Cetak `p.name` dan `p[0]`. Harapan: `Ada` dan `Ada`.
14. Tulis `Person(name: "Ada", age: 36)` untuk tipe tuple. Harapan: `expected type symbol for object
    constructor`.
15. Unpack `(1, (2, 3))` sebagai `let (m, (n, o)) = ...` dan cetak ketiganya. Harapan: `1`, `2`, `3`. Ganti `n`
    dengan `_`. Harapan: ia tetap terbangun.
