---
chapter: 12
title: Sum Types and Exhaustive `case`
job: Express alternatives as variants and match the discriminator with an exhaustive `case`, preferring that over sentinel fields and flags.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/12-sum-types-case/sumtypes.nim"]
glossary_added: ["sum type", "discriminator", "exhaustive case"]
---

# Sum Type dan `case` yang Exhaustive

## Untuk apa bab ini

Sebuah bentuk bisa lingkaran, persegi panjang, atau segitiga, dan masing-masing butuh data berbeda untuk
menjelaskannya. Godaannya satu object dengan semua field dan flag `kind`, di mana separuh field mati pada nilai
mana pun. Godaan berikutnya boolean: `isCircle`, lalu `isRectangle`, lalu flag ketiga untuk kasus yang tidak
dicakup keduanya.

**Sum type** — object varian — mengatakannya sekali. Object-nya punya **discriminator**: field yang menyimpan
alternatif mana nilai ini. Tiap alternatif punya field sendiri, dan field alternatif lain bukan bagian dari
nilai itu sama sekali. `case` atas discriminator lalu mendaftar setiap alternatif, dan compiler menolak
membangun `case` yang melewatkan satu.

Penolakan itulah inti bab ini. Ia cek saat compile, dan itulah alasan memilih bentuk ini dibanding flag: alternatif
baru akan merusak setiap `case` yang lupa menanganinya, di build, bukan di produksi.

## Bentuk sebuah varian

Sebuah section `case` di dalam object mendeklarasikan alternatifnya (`doc/language.md:657-700`):

```nim
type
  ShapeKind = enum
    Circle, Rectangle, Triangle

  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
```

`kind` adalah discriminator. Ia harus berupa ordinal type: enum, integer, atau `bool` (`doc/language.md:692`).
Selector `string` ditolak dengan `selector must be of an ordinal type` (`src/nimony/sem.nim:3829`):

```nim
type
  Shape = object
    case kind: string
    of "circle":
      radius: float
```

```
string-selector.nim(3, 5) Error: selector must be of an ordinal type
```

Enum berlubang, bentuk yang ditunjukkan Bab 11 dengan ordinal eksplisit dan gap, juga ditolak dengan pesan yang
sama. `isOrdinalType` (`src/nimony/typeprops.nim:17-30`) hanya menerima enum berlubang jika pemanggilnya
mengizinkan hole. Pemeriksaan selector memanggilnya tanpa izin itu (`src/nimony/sem.nim:3828-3829`):

```nim
type
  TokenType = enum
    a = 2, b = 4, c = 89
  Shape = object
    case kind: TokenType
    of a:
      x: int
```

```
holey-selector.nim(5, 5) Error: selector must be of an ordinal type
```

Section harus mencakup setiap nilai, atau berakhir dengan `else` (`doc/language.md:692-693`). Melewatkan satu
adalah build error di deklarasi, dan pesannya mendaftar apa yang hilang:

```nim
type
  Kind = enum Circle, Rectangle, Triangle
  Shape = object
    case kind: Kind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
```

```
missing-branch.nim(4, 5) Error: not all cases are covered; missing: {Triangle}
```

Konstruksi yang menyebut alternatif yang hilang melaporkan informasi yang sama lewat error node milik object. Baris
yang tampil adalah baris `case`, dan pesannya datang terbungkus dan di-escape:

```nim
type
  Kind = enum Circle, Rectangle, Triangle
  Shape = object
    case kind: Kind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
var s = Shape(kind: Circle, radius: 1.0)
```

```
[Error] construct-missing.nim(4, 5) illformed AST inside case object: (err . "not all cases are covered; missing\3A \7BTriangle\7D")
```

Bacalah itu sebagai `not all cases are covered; missing: {Triangle}`. Dalam teks yang di-escape, `\3A` adalah `:`,
dan `\7B` serta `\7D` adalah kurung kurawal. Section object menyimpan error node dari deklarasi, dan membangun nilai dari tipe itu melaporkan
`illformed AST inside case object` (`src/nimony/sem.nim:5464`), sebab itu bungkusannya muncul hanya saat tipe itu dipakai. Pembungkusannya jelek,
dan itu dicatat di `ERRATA.md`, bukan diajarkan sebagai output normal.

`else` diterima di section, dan field-nya milik setiap nilai yang tidak disebut oleh cabang `of`:

```nim
import std/syncio
type
  Kind = enum Circle, Rectangle, Triangle
  Shape = object
    case kind: Kind
    of Circle:
      radius: float
    else:
      width: float
let s = Shape(kind: Rectangle, width: 2.0)
echo s.width
```

```
2.0
```

Untuk enum, menulis setiap member adalah kebiasaan yang lebih baik: `else` menyembunyikan member yang ditambahkan
suntingan berikutnya.

Dua aturan lagi, keduanya ditolak di deklarasi:

- Satu nama tidak boleh muncul di dua cabang. `of Circle: radius: float` di samping `of Rectangle: radius: float`
  memberi `attempt to redeclare: radius`. Cabang-cabang itu berbagi storage, seperti yang diukur oleh angka
  `sizeof` di bawah, jadi satu nama field tidak bisa mewakili dua cabang dari satu nilai
  (`src/nimony/semdecls.nim:770`):

  ```nim
  type
    Kind = enum Circle, Rectangle
    Shape = object
      case kind: Kind
      of Circle:
        radius: float
      of Rectangle:
        radius: float
  ```

  ```
  redeclare.nim(8, 7) Error: attempt to redeclare: radius
  ```

- Dalam bentuk ini discriminator adalah field bernama. Membiarkan namanya kosong adalah parse error: `case bool`
  tanpa nama memberi `':' or '=' expected, but got 'keyword of'`. Compiler mencetak pesan itu dua kali. Bentuk
  anonim — `case` tanpa nama dan tanpa selector — adalah sum type di bagian berikutnya, dan `else` di dalamnya
  ditolak (`src/nimony/sem.nim:3668`):

  ```nim
  type
    Flag = object
      case bool
      of true:
        x: int
      of false:
        y: int
  ```

  ```
  case-bool.nim(4, 5) Error: ':' or '=' expected, but got 'keyword of'
  case-bool.nim(4, 5) Error: ':' or '=' expected, but got 'keyword of'
  ```

## Mengonstruksi varian

Sebuah konstruksi menyebut discriminator dan field dari satu alternatif itu. Field alternatif lain tidak ditulis,
dan field yang dilewati mengambil default-nya (`doc/language.md:694-698`):

```nim
import std/syncio
type
  ShapeKind = enum
    Circle, Rectangle, Triangle
  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
echo Shape(kind: Rectangle, width: 1.0).height
echo Shape(kind: Rectangle).width
```

```
0.0
0.0
```

Discriminator dicek terhadap field yang kamu sebut. Tiga penolakan layak dikenali dari pesannya
(`src/nimony/sem.nim:5366-5380`). Setiap probe memakai deklarasi `Shape` di atas:

| Yang kamu tulis | Yang dikatakan compiler |
| --- | --- |
| `Shape(kind: Circle, width: 3.0)` (`probes/ch12/reject-conflict`) | `a case selecting discriminator 'kind' with value 'Circle' appears in the object construction, but the field(s) 'width' are in conflict with this value.` |
| `Shape(kind: Circle, radius: 1.0, width: 3.0)` (`probes/ch12/reject-together`) | `The fields 'radius' and 'width' cannot be initialized together, because they are from conflicting branches in the case object.` |
| `Shape(radius: 1.0)`, tanpa discriminator (`probes/ch12/reject-nodisc`) | `cannot prove that it's safe to initialize 'radius' with the runtime value for the discriminator 'kind'.` |

Ketiganya dilaporkan di baris konstruksi, kolom 14.

Pada pin ini, discriminator `const` bisa dibangun, dan field cabangnya mengikuti nilai konstanta itu. Nama
berkualifikasi seperti `ShapeKind.Circle` juga bisa dibangun (`probes/ch12/const-disc`):

```nim
import std/syncio
type
  ShapeKind = enum
    Circle, Rectangle, Triangle
  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
const k = Circle
let s = Shape(kind: k, radius: 1.0)
echo s.radius
let ok = Shape(kind: ShapeKind.Circle, radius: 1.0)
echo ok.radius
```

```
1.0
1.0
```

Tanpa field cabang yang disebut, discriminator runtime bisa dibangun, dan field cabang mulai dari default-nya
(`probes/ch12/runtime-disc`):

```nim
import std/syncio
type
  ShapeKind = enum
    Circle, Rectangle, Triangle
  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
var k = Rectangle
let s = Shape(kind: k)
echo s.width
echo s.kind
```

```
0.0
Rectangle
```

Variabel bertipe ini yang tidak diisi konstruksi mana pun mengambil cabang pertama: `kind` adalah `Circle`, dan field
cabang itu bernilai nol (`probes/ch12/default-value`):

```nim
import std/syncio
type
  ShapeKind = enum
    Circle, Rectangle, Triangle
  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
var d: Shape
echo d.kind
echo d.radius
echo d.width
echo Shape().kind
```

```
Circle
0.0
0.0
Circle
```

## Mencocokkan dengan `case`

Statement `case` dari Bab 6 adalah alatnya di sini. Ia menerima discriminator dan mendaftar alternatifnya
(`doc/language.md:1891-1986`):

```nim
func area(s: Shape): float =
  case s.kind
  of Circle:
    result = PI * s.radius * s.radius
  of Rectangle:
    result = s.width * s.height
  of Triangle:
    let p = (s.a + s.b + s.c) / 2.0
    result = sqrt(p * (p - s.a) * (p - s.b) * (p - s.c))
```

`PI` dan `sqrt` datang dari `std/math`, yang diimpor oleh sample.

Bentuk expression bekerja dengan cara yang sama dan menghasilkan nilai (`doc/language.md:2203-2215`):

```nim
let label =
  case r.kind
  of Circle: "round"
  of Rectangle: "boxy"
  else: "pointy"
```

### Yang dicek compiler

Pada pin ini, pemeriksaannya adalah `checkExhaustiveness` (`src/nimony/sem.nim:3209`). Statement `case` dan
expression `case` sampai ke sana lewat `semCaseImpl` (`src/nimony/sem.nim:3920`). Jika kamu melewatkan member enum,
build berhenti di kepala `case` dengan nilai yang hilang disebut:

```nim
type
  ShapeKind = enum Circle, Rectangle, Triangle
proc name(k: ShapeKind): string =
  case k
  of Circle: "circle"
  of Rectangle: "rect"
```

```
case-missing.nim(4, 3) Error: not all cases are covered; missing: {Triangle}
```

Daftar itulah alasan memilih bentuk ini. Tambahkan alternatif keempat ke `ShapeKind` dan setiap `case` yang
memakainya gagal dibangun sampai ditangani. Dengan `bool` dan dua flag, tidak ada yang gagal.

Aturan lain yang akan kamu temui:

- Selector yang bukan enum mendapat pesan yang sama tanpa daftar. `case` `int` tanpa `else` memberi
  `not all cases are covered` (`probes/ch12/int-case`, di `int-case.nim(2, 3)`). Sebuah `int` tidak pernah bisa
  dicakup, jadi compiler tidak berpura-pura menamai apa yang hilang.
- Label yang diduplikasi adalah `value already handled`, dilaporkan di duplikatnya (`probes/ch12/dup-label`, di (6, 6)).
- Label yang salah eja adalah `undeclared identifier: Cirlce`, dan daftar yang hilang mengikutinya
  (`probes/ch12/misspell`):

  ```nim
  type
    ShapeKind = enum Circle, Rectangle, Triangle
  proc name(k: ShapeKind): string =
    case k
    of Cirlce: "a"
    of Rectangle: "b"
    of Triangle: "c"
  ```

  ```
  misspell.nim(5, 6) Error: undeclared identifier: Cirlce
  misspell.nim(4, 3) Error: not all cases are covered; missing: {Circle}
  ```

- Dua nilai enum dalam satu `of` sah, dan begitu juga range pada selector ordinal (`probes/ch12/multi-label`):

  ```nim
  import std/syncio
  type
    ShapeKind = enum Circle, Rectangle, Triangle
  proc name(k: ShapeKind): string =
    case k
    of Rectangle, Triangle: "poly"
    of Circle: "round"
  echo name(Triangle)
  proc small(n: int): string =
    case n
    of 0..3: "few"
    else: "many"
  echo small(2)
  ```

  ```
  poly
  few
  ```

- `else` diizinkan walau enum sudah tercakup penuh. Itu kode mati, jadi pilih daftar penuh
  (`probes/ch12/else-full`):

  ```nim
  import std/syncio
  type
    ShapeKind = enum Circle, Rectangle, Triangle
  proc name(k: ShapeKind): string =
    case k
    of Circle: "round"
    of Rectangle: "boxy"
    of Triangle: "pointy"
    else: "never"
  echo name(Circle)
  ```

  ```
  round
  ```

- `bool` punya dua nilai, jadi `of true:` dan `of false:` tidak butuh `else` (`probes/ch12/bool-case`):

  ```nim
  import std/syncio
  proc f(b: bool): string =
    case b
    of true: "yes"
    of false: "no"
  echo f(false)
  ```

  ```
  no
  ```

- Statement `case` juga menerima enum berlubang sebagai selector. Jalur statement tidak menjalankan tes
  discriminator, jadi tipe itu diterima karena tidak ada yang mengeceknya (`probes/ch12/holey-case-stmt`):

  ```nim
  import std/syncio
  type
    TokenType = enum
      a = 2, b = 4, c = 89
  proc f(t: TokenType): string =
    case t
    of a: "a"
    else: "other"
  echo f(b)
  ```

  ```
  other
  ```

### Yang tidak dicek compiler

Ini bagian yang memakan satu sesi debugging jika tidak dikatakan dengan jelas. Field-field cabang berbagi satu blok
storage, dan pin ini tidak mengeluarkan **pemeriksaan runtime** atas cabang mana yang aktif. Membaca field dari
cabang yang tidak aktif bisa dikompilasi dan mengembalikan apa pun yang ada di storage (`probes/ch12/no-check-read`):

```nim
import std/syncio
type
  ShapeKind = enum
    Circle, Rectangle, Triangle
  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
let s = Shape(kind: Circle, radius: 1.0)
echo s.width
echo s.height
```

```
1.0
0.0
```

Nilai pertama adalah radius, sebab radius menempati slot itu. Slot kedua tidak tersentuh. Menulis berjalan
sebaliknya, ke storage yang sama, dan tidak menyentuh discriminator (`probes/ch12/write-inactive`):

```nim
import std/syncio
type
  ShapeKind = enum
    Circle, Rectangle, Triangle
  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
var s = Shape(kind: Circle, radius: 1.0)
s.width = 99.0
echo s.width
echo s.kind
```

```
99.0
Circle
```

Menugaskan discriminator secara langsung sah pada `var`. Ia tidak menghapus atau membangun ulang apa pun, dan byte
lama tetap ada lalu ditafsirkan ulang (`probes/ch12/kind-assign`):

```nim
import std/syncio
type
  ShapeKind = enum
    Circle, Rectangle, Triangle
  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
var s = Shape(kind: Circle, radius: 1.0)
s.kind = Rectangle
s.width = 3.0
echo s.radius
```

```
3.0
```

Pada `let`, penugasan yang sama ditolak lebih awal dengan `cannot mutate expression s.kind`
(`probes/ch12/let-kind`, `src/nimony/derefs.nim:1385`):

```nim
import std/syncio
type
  ShapeKind = enum
    Circle, Rectangle, Triangle
  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
let s = Shape(kind: Circle, radius: 1.0)
s.kind = Rectangle
```

```
let-kind.nim(14, 2) Error: cannot mutate expression s.kind
```

Tidak ada yang mengecek cabang saat akses. Layout di bawah menjelaskan mengapa: cabang-cabangnya adalah union tanpa
tag yang dibaca saat akses. Nama `FieldDefect`, yang dipakai Nim 2 untuk pemeriksaan semacam ini, hanya muncul dalam
satu komentar di source (`src/arkham/risc/value.nim:749`), dan tidak ada pemeriksaan di `lib/` atau `src/` yang
melemparnya. Penjaganya harus kamu tulis sendiri. `case` adalah cara menulisnya; cabang yang dibaca harus cabang yang
cocok dengan `kind`.

`sizeof` menunjukkan layout yang menjadi sumber biayanya: satu byte untuk discriminator, lalu cabang terbesar,
dibulatkan ke alignment `float`. Untuk `Shape` tiga cabang di atas, `sizeof(ShapeKind)` adalah `1` dan
`sizeof(Shape)` adalah `32`: satu byte plus cabang segitiga 24 byte, dipadatkan ke 8 (`probes/ch12/sizeof-3`):

```nim
import std/syncio
type
  ShapeKind = enum
    Circle, Rectangle, Triangle
  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
echo sizeof(ShapeKind)
echo sizeof(Shape)
```

```
1
32
```

Shape dua cabang dengan jenis yang sama mengukur `24` (`probes/ch12/sizeof-2`). Cabang yang field-nya tumpang tindih
dalam ukuran berbagi ruang itu, dan tidak ada tag yang menandai setiap akses.

Satu bentuk lagi yang harus dihindari, dan ini diagnostik yang hilang, bukan aturan. Dalam routine yang
mengembalikan nilai, statement `case` yang cabang `of`-nya berupa nilai polos, dan cabang lainnya berisi loop `for`
yang menugaskan `result`, mati di dalam compiler dengan assertion `result.typeKind != AutoT`
(`src/hexer/xelim.nim:122`, probe `probes/ch12/xelim-crash`). Outputnya dump panjang yang berakhir dengan
`[AssertionDefect]`. Nilai polos yang sama mendapat pesan bersih dalam bentuk lain. Dalam routine tanpa result, ia
ditolak dengan ``expression of type `int64` must be discarded`` (`probes/ch12/bare-value`):

```nim
proc f(b: bool) =
  case b
  of true:
    1
  else:
    discard
```

```
bare-value.nim(4, 5) Error: expression of type `int64` must be discarded
```

Loop yang hanya membuang nilainya memberi pesan bersih yang berbeda dalam routine yang mengembalikan `int`
(`probes/ch12/loop-discard`):

```nim
proc f(b: bool): int =
  case b
  of true:
    1
  else:
    for i in 0..2:
      discard i
    result = 2
```

```
loop-discard.nim(8, 12) Error: type mismatch: got: void but wanted: int64
```

Jadi crash itu bukan pesan compiler untuk kode ini. Tulis penugasan di setiap cabang, dan statement itu terbangun
(`probes/ch12/assign-builds`):

```nim
import std/syncio
proc f(b: bool): int =
  case b
  of true:
    result = 1
  else:
    result = 0
    for i in 0..2:
      result = result + 1
echo f(true)
echo f(false)
```

```
1
3
```

Dicatat di `ERRATA.md`: baris watch 0.6.3, dan pemeriksaan ulang 6.0.0 yang menunjukkan assertion masih menyala untuk
bentuk ini. Di 6.0.0 ia ada di `src/hexer/xelim.nim:122` (probe `probes/ch12/xelim-crash`).

## Varian bersarang

Sebuah cabang boleh memegang `seq` dari tipe yang sama, dan begitulah pohon ditulis (`doc/language.md:700-716`).
Probe membangun pohon itu dan mencetak jumlah anak, nilai leaf pertama, dan total (`probes/ch12/tree`):

```nim
import std/syncio
type
  NodeKind = enum
    Leaf, Branch

  Node = object
    id: int
    case kind: NodeKind
    of Leaf:
      value: string
    of Branch:
      children: seq[Node]

func total(n: Node): int =
  case n.kind
  of Leaf:
    result = n.id
  of Branch:
    result = n.id
    for child in n.children:
      result = result + total(child)

let tree = Node(id: 1, kind: Branch, children: @[
  Node(id: 2, kind: Leaf, value: "a"),
  Node(id: 3, kind: Leaf, value: "b")])
echo tree.children.len
echo tree.children[0].value
echo total(tree)
```

```
2
a
6
```

Varian `ref object` juga bekerja, dengan konstruksi dan `case` yang sama (`probes/ch12/ref-variant`):

```nim
import std/syncio
type
  NodeKind = enum
    Leaf, Branch
  Node = ref object
    id: int
    case kind: NodeKind
    of Leaf:
      value: string
    of Branch:
      children: seq[Node]
let n = Node(id: 7, kind: Leaf, value: "x")
echo n.id
echo n.value
```

```
7
x
```

## Sum type tanpa discriminator

Section `case` boleh tidak menyebut nama discriminator. Nama cabang lalu dipakai untuk mengonstruksi object, dan
`case` atas object mencocokkannya. Default sebuah sum type adalah cabang pertamanya, dengan field cabang itu
mengambil default (`doc/differences.md:7`):

```nim
import std/syncio
type
  Shape = object
    case
    of Circle:
      r: float
    of Rect:
      w, h: float
let s = Circle(r: 2.0)
case s
of Circle(r):
  echo r
of Rect(w, h):
  echo w
var d: Shape
case d
of Circle(r):
  echo r
of Rect(w, h):
  echo w
```

```
2.0
0.0
```

Dua penolakan dalam bentuk ini. Nama cabang berkualifikasi di sebuah pola ditolak dengan
`identifier expected for sum type branch name` (`src/nimony/sem.nim:3600`), dan itu meninggalkan error berikutnya
(`probes/ch12/sum-qualified`):

```nim
import std/syncio
type
  Shape = object
    case
    of Circle:
      r: float
    of Rect:
      w, h: float
let s = Circle(r: 2.0)
case s
of Shape.Circle(r):
  echo r
of Rect(w, h):
  echo w
```

```
sum-qualified.nim(11, 16) Error: identifier expected for sum type branch name
sum-qualified.nim(12, 3) Trace: instantiation from here
sum-qualified.nim(12, 8) Error: undeclared identifier: r
sum-qualified.nim(10, 1) Error: not all cases are covered; missing: {Circle}
```

`else` di section ditolak dengan `sum type case objects cannot have an else branch`
(`src/nimony/sem.nim:3668`, `probes/ch12/anon-else`):

```nim
type
  Shape = object
    case
    of Circle:
      r: float
    else:
      w: float
```

```
anon-else.nim(6, 5) Error: sum type case objects cannot have an else branch
```

> **Nim 2 delta — pemeriksaan field runtime sudah hilang**
>
> *Apa yang dilakukan Nim 2* → membaca field dari cabang yang tidak aktif memunculkan `FieldDefect: field 'width' is not
> accessible for type 'Shape' using 'kind = Circle'`, dan menugaskan discriminator memunculkan `FieldDefect:
> assignment to discriminant changes object branch` (`nim2/n1.nim`, `nim2/n2.nim` di host compiler).
> *Apa yang dilakukan Nimony* → keduanya tidak dicek. Pembacaan mengembalikan storage union, dan penugasan adalah
> penulisan field biasa (`probes/ch12/no-check-read`, `probes/ch12/kind-assign`).
> *Apa yang rusak kalau kebiasaannya dibawa* → kode yang mengandalkan defect itu untuk menangkap cabang yang salah
> sekarang mencetak angka yang tampak wajar, dan port yang mengganti `kind` pada nilai yang sudah ada tetap memakai
> byte lama. Jaga dengan `case` sebelum setiap pembacaan cabang; jangan bergantung pada compiler untuk menangkap
> yang lain.

Fakta Nim 2 di dalam box ini diukur ulang di Nim 2.4.4 (Homebrew) untuk edisi ini, dan berlaku di sana. Nim 2.4.0,
host edisi 0.6.3, tidak terpasang di sini, jadi pengukurannya dibawa dari 0.6.3.

## Samples

Satu berkas membuktikan bab ini: `samples/12-sum-types-case/sumtypes.nim`. Jalankan lewat kedua backend. Output-nya
sama di keduanya:

```
$ nimony c -r samples/12-sum-types-case/sumtypes.nim
$ nimony n -r samples/12-sum-types-case/sumtypes.nim
```

Output-nya, berurutan:

```
circle(1.0)
rect(2.0x3.0)
tri(3.0,4.0,5.0)
3.141592653589793
6.0
6.0
boxy
0
4
0.0
0.0
2.0
99.0
Rectangle
true
Branch
2
a
6
```

Tiga baris pertama adalah `$` pada tiap varian. Lalu tiga luas: lingkaran, persegi panjang `2x3`, dan segitiga `3-4-5`
lewat rumus Heron. `boxy` adalah expression `case` dengan `else`. `0` dan `4` adalah dua jawaban `sides`. `0.0` dan
`0.0` adalah field persegi panjang yang dilewati: `height` ketika hanya `width` yang ditulis, lalu `width` ketika
keduanya tidak ditulis. Lalu `2.0` dan `99.0`: salinannya berubah, aslinya tidak, dan `Rectangle` serta `true` adalah
discriminator hasil salinan dan kesamaan per field. Empat baris terakhir adalah pohonnya: `Branch`, dua anak, nilai
leaf pertama, dan `6`, jumlah ketiga `id`.

## Cek

1. Deklarasikan `Shape` dari bab ini dan konstruksi `Circle` serta `Rectangle`. Harapan: keduanya terbangun; lingkaran
   tidak punya `width` dan persegi panjang tidak punya `radius`.
2. Beri `ShapeKind` member keempat dan bangun ulang tanpa menyentuh `area`. Harapan:
   `not all cases are covered; missing: {<member baru>}` di kepala `case`.
3. Hapus `of Triangle` dari section `case` di object itu sendiri. Harapan: deklarasi melaporkan
   `not all cases are covered; missing: {Triangle}` di baris `case`. Konstruksi yang menyebut `Triangle` melaporkan
   teks yang sama di dalam `illformed AST inside case object`.
4. Konstruksi `Shape(kind: Circle, width: 3.0)`. Harapan: baris `...field(s) 'width' are in conflict with this
   value.`.
5. Konstruksi dengan `radius` dan `width` bersamaan. Harapan: `The fields 'radius' and 'width' cannot be
   initialized together...`.
6. Konstruksi `Shape(radius: 1.0)` tanpa discriminator. Harapan: `cannot prove that it's safe to initialize
   'radius' with the runtime value for the discriminator 'kind'.`
7. Taruh `Circle` dalam `const` dan konstruksi `Shape(kind: k, radius: 1.0)`. Harapan: terbangun, dan `radius` terbaca
   kembali sebagai `1.0`. `Shape(kind: ShapeKind.Circle, ...)` juga terbangun.
8. Bangun `Circle` dengan `radius: 1.0`, lalu cetak `s.width` dan `s.height`. Harapan: `1.0` dan `0.0`, tanpa
   diagnostik — pembacaan tidak dicek, dan radius menempati slot pertama.
9. Pada `Circle` berupa `var`, tugaskan `s.kind = Rectangle` dan `s.width = 3.0`, lalu cetak `s.radius`. Harapan:
   `3.0`, dari storage yang dipakai bersama.
10. Lakukan penugasan discriminator yang sama pada `let`. Harapan: `cannot mutate expression s.kind`.
11. Tulis `case` atas `ShapeKind` yang mengulang `of Circle` dua kali. Harapan: `value already handled`.
12. Tulis `of Cirlce`. Harapan: `undeclared identifier: Cirlce` plus daftar yang hilang.
13. Cetak `sizeof(ShapeKind)` dan `sizeof(Shape)` untuk versi tiga cabang. Harapan: `1` dan `32`.
14. Bangun pohon `Node` dari bab ini dan cetak `total`. Harapan: `6`.
