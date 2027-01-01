---
chapter: 17
title: Generics and Concepts
job: Parameterize routines, types and constraints that are checked structurally, using concepts instead of implicit type-class generics.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: [samples/17-generics-concepts/generics.nim]
glossary_added: [type parameter, static parameter, concept inheritance, Self, deferred body check]
---

# Generic dan Concept

## Untuk apa bab ini

Sebuah routine generic adalah satu potong sumber yang menjadi beberapa routine, satu per tipe yang memakainya.
Concept adalah constraint yang menentukan tipe mana yang boleh dipakai sama sekali. Nimony memeriksa keduanya di
definisi, bukan dengan menempel teks lalu berharap: body generic diperiksa tipenya sekali, terhadap apa yang
dijanjikan parameternya, dan concept diperiksa sebagai sekumpulan panggilan terhadap tipenya saat instansiasi. Itu
sebabnya error di bab ini muncul sebelum program berjalan, dan sebabnya pesannya menyebut sebuah constraint
alih-alih hasil ekspansi template.

## Type parameter pada proc

Kurung siku sesudah nama routine memperkenalkan type parameter:

```nim
proc id[T](x: T): T = x

echo id(3)        # 3
echo id("s")      # s
```

Tipenya diinfer dari argumen, dan routine-nya diinstansiasi sekali per tipe. Instansiasinya juga bisa ditulis
eksplisit saat inferensi bukan yang kamu mau:

```nim
echo id[int](3)   # 3
```

Dua nama bersaing saat dua-duanya cocok. Routine konkret mengalahkan yang generic: dengan `pick(x: int)` dan
`pick[T](x: T)` di scope, `pick(3)` memanggil yang konkret dan `pick("s")` jatuh ke yang generic. Kandidat generic
dipertimbangkan sesudah yang biasa, jadi routine generic adalah cadangan kecuali tidak ada kandidat konkret sama
sekali.

## Tipe generic

`type` menerima kurung siku yang sama, dan parameternya bisa dipakai di field-nya dan di constructor:

```nim
type Box[T] = object
  v: T

let b = Box[int](v: 3)
echo b.v          # 3
```

Bentuk eksplisitnya menamai instance-nya, `Box[int](v: 3)`. `Box(v: 3)` yang telanjang juga build, karena tipe
field-nya adalah `T` dan argumennya yang menentukan; tulis instance-nya saat kamu mau panggilannya menyebut `T` mana
yang dihasilkan. Constraint boleh duduk di type parameter juga, dan tiap instance lalu harus memenuhinya:

```nim
type Box[T: Addable] = object
  v: T
```

Constraint juga bisa menamai tipe object, dan subtipe memenuhinya. Dengan `type Sub = object of Base`,
`proc show[T: Base](x: T): string` menerima `Sub` dan menolak object lain yang tidak berhubungan dengan pesan
`Other does not match constraint Base`. Constraint hanya menjanjikan relasi subtipe dan tidak lebih, jadi `x.id` pada
`T: Base` ditolak dengan `undeclared field: 'id' for type T`. Tulis `Base(x).id`, atau ambil `x: Base` saat field
itulah yang kamu butuhkan.

## Beberapa parameter, dan apa yang kembali

Parameter dipisah koma di dalam satu kurung siku, dan mereka independen: `proc pair[A, B](a: A, b: B): (A, B)`
mengembalikan tuple yang kedua belahnya mempertahankan tipenya sendiri, jadi `pair(1, "x")[1]` adalah `string`.
Routine generic juga boleh membangun dan mengembalikan container bertipe parameternya:

```nim
proc pairUp[T](a: T): seq[T] = @[a, a]
echo pairUp(7).len   # 2
```

Tidak ada bagian dari tipe hasil yang perlu dieja di call site; instansiasinya mengikuti argumennya.

## Parameter static

`static int` adalah parameter nilai yang diketahui saat compile, bukan tipe:

```nim
proc fill[N: static int](x: int): seq[int] =
  var s = @[0]
  s.setLen(0)
  for i in 0..<N: s.add x
  s

echo fill[3](7).len   # 3
```

Dua baris yang memulai `s` bukan upacara. `var s: seq[int]` lalu `s.add x` ditolak dengan `cannot prove that s has
been initialized`, yang merupakan aturan definite assignment Bab 3 dan bukan urusan parameter static; `seq`
kosong yang dibangun dari literal memberi body sebuah nilai yang bisa dibuktikan sudah ditulis.

Bentuk kurung siku adalah cara nilainya disuplai, karena tidak ada argumen untuk menginfernya. Body boleh memakai
`N` di mana pun sebuah konstanta diizinkan.

## Diperiksa, bukan ditempel

Body generic diperiksa di titik definisi terhadap apa yang dijanjikan parameternya. Menulis field yang tidak
dimiliki parameter gagal di sana, bukan di panggilan. Untuk body yang berisi `result = x.nonexistent`, compiler mencetak
baris ini sebelum panggilan mana pun ada:

```
main.nim(2, 13) Error: undeclared field: 'nonexistent' for type T
```

Konsekuensinya, routine generic ter-compile untuk tiap tipe yang memenuhi atau tidak sama sekali, dan compiler tidak
menunggu instansiasi untuk memberi tahu bahwa body-nya omong kosong.

`when` yang kondisinya bergantung pada type parameter adalah pengecualian yang terlihat seperti lubang. Ia
diperiksa sebagai `if` dengan kondisi konstan: tiap cabang diperiksa terhadap constraint-nya, dan tiap cabang punya
scope sendiri. Nama yang dideklarasikan di dalam cabang seperti itu karena itu tidak terlihat sesudahnya, dan
error-nya datang di definisi, bahkan saat tidak ada yang memanggil routine itu:

```nim
proc f[T](x: T) =
  when T is int:
    var y = 1
  else:
    var y = "a"
  echo y          # Error: undeclared identifier: y
```

Deklarasikan namanya sebelum `when` saat kedua cabang membutuhkannya. `{.untyped.}` menghapus batasan ini dan
memindahkan pemeriksaannya sepenuhnya ke instansiasi, di mana `when` adalah conditional biasa dan cabang-cabangnya
berbagi scope:

```nim
proc show[T](x: T): string {.untyped.} =
  when T is string:
    "str: " & x
  elif T is int:
    "int: " & $x
  else:
    "other"

echo show("a")    # str: a
echo show(2)      # int: 2
```

Pilih bentuk yang diperiksa. `{.untyped.}` adalah janji bahwa tiap instansiasi ter-compile, dibuat sebelum kamu
melihat satu pun.

## Concept: constraint adalah daftar panggilan

Concept menjelaskan apa yang harus bisa dilakukan sebuah tipe, sebagai daftar signature routine:

```nim
type Addable = concept
  proc `+`(a, b: Self): Self
```

`Self` berarti tipe yang sedang diperiksa (`doc/language.md:4768`). Sebuah tipe memenuhi concept saat tiap
requirement, dibaca sebagai panggilan dengan `Self` diganti tipe itu, resolve lewat overload resolution biasa dan
mengembalikan sesuatu yang bisa di-assign ke hasil yang dideklarasikan (`doc/language.md:4766-4782`). Jadi ini
menerima `int` karena `+` pada dua `int` ada dan mengembalikan `int`:

```nim
proc twice[T: Addable](x: T): T = x + x
echo twice(3)     # 6
```

Concept dengan type parameter adalah concept container, dan parameternya diikat dari requirement-nya. `Findable[T]`
dari manual adalah contoh kerjanya: `iterator items(x: Self): T` plus `==` pada `T` memberi generic itu tipe elemen
sekaligus perbandingan yang dibutuhkannya, jadi collection buatan sendiri jalan tanpa satu deklarasi pun yang
menyebutnya:

```nim
type Findable[T] = concept
  iterator items(x: Self): T
  proc `==`(a, b: T): bool

proc find[T; C: Findable[T]](x: C; elem: T): int = ...
```

Dengan `MyCollection` yang menyediakan `items`, `find(myCollection, 3)` mencetak `2` (`doc/language.md:4859-4875`).
Parameter `C: Findable[T]` juga bukan hiasan; bagian terakhir bab ini menunjukkan apa yang dilakukan ejaan
`x: Findable[T]` sebagai gantinya.

## Saat sebuah tipe tidak memenuhinya

Concept diperiksa di panggilan, dan pesannya menyebut tipe, constraint-nya, dan di mana routine yang dibatasi itu
dideklarasikan:

```
main.nim(8, 1) Trace: instantiation from here
main.nim(8, 11) Error: Type mismatch at [position]
twice(n)
[1] NoAdd does not match constraint Addable (declared in main.nim(6, 1))
```

Tiga hal di pesan itu layak dibaca, bukan di-skim. Baris trace adalah instansiasinya, bukan deklarasinya. `[N]`
adalah posisi argumen yang gagal cocok, dan baris yang tercetak di bawahnya adalah kandidat yang dicoba di posisi
itu, jadi panggilan dua argumen yang gagal di argumen kedua melaporkan `[2]`. Dan kegagalannya dilaporkan terhadap
constraint, bukan terhadap routine yang hilang: panggilan routine tidak mencetak baris `missing: proc ...`, jadi
jangan berharap pesannya mendaftar requirement mana yang kurang. Kalimat yang perlu dibaca adalah yang terakhir.

Satu bentuk memang mencetak baris kedua itu, dan itu tipe, bukan panggilan: `Box[NoAdd]` memberi `NoAdd does not
match constraint Addable` lalu `missing: proc +(a: Self, b: Self)`. Argumen tipe generic yang gagal menamai
requirement-nya; panggilan routine yang gagal hanya menamai constraint-nya.

## Pewarisan concept

`concept of` menambahkan requirement induk ke milik anak, dan keduanya diperiksa dengan cara yang sama:

```nim
type
  Named = concept
    proc name(x: Self): string
  Aged = concept of Named
    proc age(x: Self): int

proc describe[T: Aged](x: T): string = name(x) & " " & $age(x)
```

`Person` dengan kedua routine memenuhi `Aged`, dan `describe` mencetak `ada 3`. Tipe yang punya `age` tapi tidak
punya `name` gagal di requirement warisannya, dan pesannya menamai anaknya: `P2 does not match constraint Aged`.
Requirement induknya yang gagal, tapi pesannya tidak bilang yang mana dari keduanya, jadi bacalah constraint yang
kamu tulis, bukan yang kamu warisi.

## `Self` dan `var Self`

`Self` di sebuah requirement berarti tipe yang sedang diperiksa, dan qualifier-nya mengatakan apa yang boleh
dilakukan routine itu pada argumennya. Requirement `var Self` adalah yang ditulis untuk routine yang memutasi, dan
routine yang type parameternya `var T` bisa meneruskannya:

```nim
type Bumpable = concept
  proc bump(x: var Self)

proc bump(x: var C) = x.v += 1
proc run[T: Bumpable](x: var T) = bump(x)

var c = C(v: 1)
run(c)            # c.v becomes 2
```

Qualifier-nya tidak ditegakkan saat concept dipenuhi. Requirement `var Self` menerima kandidat yang mengambil
nilai, dan mutasi yang dijanjikan requirement itu tidak pernah terjadi; requirement `Self` biasa menerima kandidat
`var`, dan mutasinya terjadi. Yang ditegakkan adalah panggilan di body-nya sendiri: `run[T](x: var T)` bisa
meneruskan `x`, dan `run[T](x: T)` tidak bisa — `cannot pass x to var/out T parameter`. Tulis qualifier yang kamu
maksud, lalu biarkan panggilan di body yang jadi pemeriksanya, bukan requirement-nya.

## Dua aturan manual, diperiksa di 6.0.0

Dua-duanya ada di `doc/language.md`. Di nimony 6.0.0 manual dan compiler sepakat pada keduanya. Edisi 0.6.3 bab ini
melaporkan kebalikannya untuk masing-masing, jadi pembaca yang mengikuti teks lama sebaiknya memeriksa kodenya lagi.

Yang pertama adalah batasan inferensi. `doc/language.md:4927-4948` bilang `var T` dan `typedesc[T]` tidak bisa diinfer
dalam instansiasi generic, dan contohnya ditolak. Di 6.0.0 compiler menolaknya seperti yang dikatakan manual:
`g(v, i)` gagal dengan `invalid type 'var int64' for a generic argument`, dan bentuk eksplisit `g[var int](v, i)`
juga ditolak. Untuk mengubah variabel si pemanggil lewat routine generic, tulis `var` pada parameter-nya, seperti
`proc run[T: Bumpable](x: var T)` di bagian `Self` dan `var Self`, supaya `T` diinfer dari nilainya.

Yang kedua adalah kalimat di `doc/language.md:4877`: concept "hanya bisa dipakai sebagai constraint sebuah type
parameter". Compiler menegakkannya. Deklarasi `proc f(x: Addable) = echo "took it"` ditolak di definisinya dengan
`type class 'Addable' cannot be used as a parameter type`, dan pesannya lalu menyarankan parameter generic yang
eksplisit. Tidak ada panggilan yang sampai. Edisi 0.6.3 menunjukkan panggilan pertama jalan dan panggilan kedua
membuat backend crash. Jalur itu sekarang berada di balik feature `implicitGenerics`, yang dijelaskan di Nim 2 delta
di bawah. Bab ini tetap menulis constraint di type parameter, `[T: Addable]`, setiap kali.

Contoh manual yang berhubungan, `proc find[T](x: Findable[T]; elem: T)`, gagal satu langkah lebih awal dan karena
sebab yang sama: ia ditolak di definisinya, pada `items(x)` dan pada `a == elem`, sebelum ada panggilan. Memanggilnya
mengulang penolakan itu di call site — `expected: Findable[T] but got: MyCollection` — tapi pesan itu bukan yang
memperbaikinya; signature-nya. Tulis container-nya sebagai parameter sendiri, `proc find[T; C: Findable[T]](x: C;
elem: T)`, yang merupakan bentuk yang dipakai bagian di atas.

Bentuk yang sama muncul saat nama concept itu sendiri dipakai di tempat `Self`. Requirement di dalam concept-nya,
``proc `<`(a, b: Comparable): bool``, ditolak di 6.0.0 dengan `type class 'Comparable' cannot be used as a parameter
type` pada baris requirement itu sendiri. Proc yang mengambil `Comparable` sebagai tipe parameter ditolak di
definisinya sendiri, dan panggilan seperti `sortOne(3)` melaporkan `invalid parameter type`. Di dalam concept, nama
yang ditulis adalah `Self`; di luarnya, concept bukan tipe parameter.

## Nim 2 delta

*Apa yang Nim 2 lakukan.* Type class di posisi parameter membuat generic implisit: `proc f(x: Addable)` adalah
singkatan untuk routine yang diinstansiasi per tipe yang memenuhi, dan Nim 2 menyubstitusi tipe argumennya ke body
tanpa memeriksanya lebih dulu. Template, concept dan generic semuanya berbagi rasa tempel-lalu-coba itu, dan
sebuah body bisa memuat akses field yang hanya gagal untuk tipe yang tidak memilikinya.

*Apa yang Nimony lakukan.* Bentuk kurung siku `[T]` adalah generic-nya, concept ditulis sebagai `[T: Addable]` di
tempat yang seharusnya, dan body-nya diperiksa di definisi. Concept di posisi parameter biasa ditolak di definisinya
kecuali modul mengatur `{.feature: "implicitGenerics".}` di level atas modul. Dengan feature itu ia build untuk tiap
tipe yang memenuhi. Dengan feature itu juga, `proc twice(x: SomeInteger): int` yang polos bisa di-compile, tapi
body-nya harus melakukan konversi: `x + x` yang mengembalikan `int` ditolak, dan `int(x) + int(x)` build.
`{.untyped.}` adalah opt-out eksplisit untuk kebiasaan tempel-lalu-coba itu.

*Apa yang rusak kalau kebiasaannya dibawa.* `proc f(x: Addable)` adalah compile error di definisinya kecuali
`implicitGenerics` diaktifkan, dan mengaktifkannya membawa kembali kebiasaan tempel-lalu-coba yang diperingatkan bab
ini. Body yang ditulis untuk satu tipe juga gagal di definisi walau tiap call site-nya sebenarnya baik-baik saja.
Tulis kurung sikunya, taruh concept di type parameter, dan raih `{.untyped.}` hanya saat body-nya benar-benar perlu
melihat tipenya.

## Samples

`samples/17-generics-concepts/generics.nim`, di-compile dan dijalankan di nimony 6.0.0. `nimony n -r` pada berkas yang
sama mencetak tiga baris yang sama:

```
$ nimony c -r samples/17-generics-concepts/generics.nim
42
6
12
```

Tiga baris itu adalah `twice(21)`, `sumAll` atas `@[1, 2, 3]`, dan `sumAll` atas dua nilai `Money`, jadi satu
concept mengikat tiga instansiasi dari dua routine, dan panggilan kedua meraih `+` yang dideklarasikan di berkas
yang sama.

## Cek

1. Tulis `proc id[T](x: T): T` dan panggil dengan `int` dan `string`. Lalu ganti body-nya dengan akses field yang
   tidak dimiliki parameternya, dan baca di mana error-nya mendarat.
2. Tambahkan tipe `Box[T]`, lalu `Box[T: Addable]` yang dibatasi, dan coba instansiasi yang kedua dengan tipe yang
   tidak punya `+`.
3. Pindahkan deklarasi nama ke dalam cabang `when T is int` dan panggil routine-nya. Baca error-nya, lalu
   deklarasikan namanya sebelum `when` dan pastikan ia build.
4. Tulis concept dengan dua requirement dan `concept of` sebuah concept ketiga. Hapus salah satu routine induk
   dari tipe itu dan sebutkan constraint mana yang dinamai pesannya.
5. Tulis `proc f(x: Addable) = echo "took it"` dan panggil dengan `int`. Catat baris mana yang ditolak compiler dan
   apa isi pesannya. Lalu tulis ulang signature-nya sebagai `proc f[T: Addable](x: T)`, panggil dengan `int` dan
   dengan tipe kedua yang memenuhi, dan pastikan kedua panggilan itu build.
