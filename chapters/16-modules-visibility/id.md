---
chapter: 16
title: Modules and Visibility
job: Split a program across files, mark what leaves a module with `*`, and import selectively.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: [samples/16-modules-visibility/modules.nim]
glossary_added: [module, export marker, attached routine, re-export, include]
---

# Modul dan Visibilitas

## Untuk apa bab ini

Setiap program sejauh ini adalah satu berkas. Program sungguhan tidak begitu, dan alasannya bukan kerapian: batas
berkas adalah tempat bahasa memutuskan siapa boleh memanggil apa. Keputusan itu adalah seluruh subjek di sini.
Nimony tidak punya package manifest, tidak punya header modul dan tidak punya deklarasi namespace. Sebuah berkas
adalah sebuah modul, namanya adalah namanya, dan satu `*` pada deklarasi adalah yang membuat berkas lain bisa
melihatnya.

Urutannya di bawah mengikuti pembaca yang memecah satu berkas menjadi dua: bagaimana berkas kedua di-compile sama
sekali, apa yang sebenarnya dibawa `import`, apa yang tetap privat dan apa yang dikatakan compiler saat kamu
menjangkaunya, lima ejaan import dan apa yang disembunyikan masing-masing, lalu aturan yang kebanyakan pembaca belum
pernah temui di bahasa lain — sebuah panggilan juga melihat routine yang menempel ke tipe argumennya, walaupun
pemanggil tidak meng-import-nya.

## Modul adalah berkas

Nama berkas adalah nama modul, dikurangi `.nim`. `support/shapes.nim` adalah modul `shapes`, dan itulah nama yang
dipakai import dan pemanggilan berkualifikasi, bukan path-nya:

```nim
import support/shapes
echo shapes.describe(square)
```

Kedua baris itu berfungsi di pin ini: import menerima path dengan `/`, dan bentuk berkualifikasi menerima nama
modul. Subdirektori bukan namespace, jadi dua berkas bernama `shapes.nim` di direktori berbeda adalah dua modul yang
sama-sama bernama `shapes`. Meng-import keduanya lewat path tidak masalah selama nama yang mereka ekspor berbeda dan
pemanggilannya tidak berkualifikasi. Pemanggilan `shapes.aval()` yang berkualifikasi lalu gagal dengan
`ambiguous identifier`, dan perbaikannya adalah alias pada salah satu import: `import a/shapes as sa` membiarkan
`shapes.` menunjuk modul yang lain. Kalau kedua modul mengekspor nama yang sama, pemanggilan tanpa kualifikasi juga
ambigu.

Statement level-modul dari modul yang di-import berjalan sebelum body berkas yang meng-import-nya, walaupun import
itu ada di tengah berkas:

```nim
# util.nim
echo "module init"
var ready* = 1

# main.nim
echo "main start"
import util
echo "ready ", ready
```

Itu mencetak `module init`, `main start`, `ready 1`. Import adalah statement compile-time yang posisinya di sumber
tidak mengurutkan apa pun: statement milik modul yang di-import sudah berjalan sebelum `main start` muncul.

## Apa yang dibawa `import`

`import` membawa nama top-level yang diekspor dari modul ke dalam scope, tanpa kualifikasi:

```nim
# util.nim
proc greet*(name: string) =
  echo "hello ", name

# main.nim
import util
greet("ada")
```

Tidak ada prelude implisit untuk diwarisi. Setiap modul menyatakan apa yang ia pakai, termasuk `std/syncio` sebelum
ia bisa memanggil `echo`, itulah sebabnya setiap modul di buku ini diawali import itu. Modul yang memanggil `echo`
tanpa import ditolak dengan `undeclared identifier: 'echo'`.

Import tidak transitif. Kalau `b` meng-import `d`, berkas yang meng-import `b` tetap tidak bisa memanggil routine
milik `d`; ia harus meng-import `d` sendiri. Itu disengaja, dan itulah sifat yang mencegah perubahan di `d` diam-diam
memperluas apa yang dilihat pemanggil `b`.

## Penanda export

Deklarasi tanpa `*` bersifat privat terhadap modulnya. Pemanggilan ke situ dari berkas lain gagal, dan pesannya tidak
memakai kata private:

```
main.nim(3, 1) Error: undeclared identifier: 'secret'
```

Itu pesan yang sama dengan nama yang tidak dideklarasikan, dan itulah seluruh diagnostiknya. Tidak ada baris "declared
here but not exported" untuk dibaca, jadi pembaca memeriksa deklarasi untuk `*` lebih dulu.

Penanda ditaruh pada setiap deklarasi yang ingin kamu biarkan keluar dari modul: `proc`, `type`, `const`, `let` atau
`var`. Ia ditaruh pada field object secara terpisah, dan field adalah tempat aturannya paling mudah terlihat:

```nim
# util.nim
type Point* = object
  x: int
  y*: int

proc make*(a, b: int): Point = Point(x: a, y: b)

# main.nim
let p = make(1, 2)
echo p.y
echo p.x
```

`p.y` tercetak, dan `p.x` ditolak dengan `undeclared field: 'x' for type Point`. Tipenya diekspor dan field-nya tidak,
jadi pemanggil bisa memegang `Point` dan tidak bisa membaca separuhnya. Enum itu semua-atau-tidak-sama-sekali:
mengekspor tipenya membuat anggotanya bisa dipakai dengan nama, dan tidak ada penanda yang mengekspor satu anggota
dan tidak saudaranya.

Aturan field punya satu celah lunak yang layak kamu ketahui sebelum mengandalkannya. Pemanggilan constructor dari luar
modul tidak harus menyebut field privat:

```nim
let p = Point(y: 2)
```

Itu compile, dan `x` yang privat mengambil default-nya, `0`. Routine di dalam modul yang mencetak `p.x` menampilkan
`0`. Tidak ada peringatan. Constructor bukan pemeriksaan bahwa setiap field sudah dipertimbangkan, jadi object dengan
field privat butuh routine constructor yang mengesetnya, dan pemanggil sebaiknya tidak membangun object itu sendiri.

## Membaca apa yang bukan nama

Tipe privat yang dikembalikan routine yang diekspor adalah handle yang bisa dipakai:

```nim
# util.nim
type Hidden = object
  v: int
proc make*(): Hidden = Hidden(v: 5)
proc show*(h: Hidden) = echo "hidden ", h.v

# main.nim
let h = make()
show(h)
```

Itu mencetak `hidden 5`. Pemanggil tidak bisa menyebut `Hidden` — `var x: Hidden` ditolak dengan `undeclared identifier: Hidden` —
tidak bisa membaca `h.v`; ia bisa memegang nilainya, mengembalikannya, dan membiarkan routine modul bekerja di atasnya.
Ini enkapsulasi termurah yang ditawarkan bahasa ini, dan harganya satu `*` yang tidak ditulis.

## Lima ejaan import

`import m` polos adalah yang di atas. Empat lainnya mempersempitnya, dan mereka berbeda dalam apa yang tetap terlihat,
bukan dalam apa yang dimuat.

```nim
import util as u        # calls go through u., and util. is no longer a name
import util except greet
from util import greet  # only greet, unqualified
from util import nil    # nothing unqualified; util.greet still works
```

`import util as u` memberi modul nama kedua dan mengambil nama pertama: sesudahnya `u.greet("ada")` bisa di-build dan
`util.greet("ada")` gagal dengan `undeclared identifier: util`. Yang tidak ia lakukan adalah menyembunyikan nama tanpa
kualifikasi — `greet("ada")` tetap berfungsi, karena alias mengganti kualifier, bukan simbol yang di-import.

`import util except greet` meng-import semuanya kecuali `greet`, dan memanggil `greet` lalu gagal sebagai identifier
yang tidak dideklarasikan. Daftarnya tidak diperiksa terhadap apa yang diekspor modul: menyebut nama yang tidak ada
di dalamnya diterima diam-diam (`import util except nosuch` bisa di-build, dan `greet` tetap bisa dipanggil), jadi
salah ketik di daftar `except` tidak mempersempit apa pun dan tidak melaporkan apa pun.

`from util import greet` meng-import satu nama itu dan tidak lebih; routine kedua yang diekspor dari modul yang sama
tidak dideklarasikan. Menyebut routine privat di sana diterima tanpa diagnostik, seperti typo di daftar `except`; panggilan pertama ke sana
ditolak dengan pesan `undeclared identifier` yang sama.

`from util import nil` tidak meng-import nama sama sekali dan mempertahankan bentuk berkualifikasi, itulah cara sebuah
modul bisa dipakai sepenuhnya lewat pemanggilan `util.name`. Ini berpadu dengan bagian berikutnya: routine yang menempel
ke sebuah tipe tetap bisa di-resolve walaupun tidak ada yang di-import tanpa kualifikasi.

## Routine yang menempel ke tipe argumen

Inilah aturan yang membuat sebuah pemanggilan ter-compile saat tidak ada yang di scope mendeklarasikan routine-nya.
`doc/language.md:1389-1426` menyatakannya: untuk setiap argumen yang tipenya adalah tipe nominal yang dideklarasikan di
modul lain, routine top-level yang diekspor dari modul itu dengan nama pemanggilan dan sebuah parameter bertipe itu
ikut menjadi kandidat, seolah-olah di-import. Tipenya boleh berada di balik `var`, `sink`, `lent`, `out`, `ref` atau
`ptr`, dan untuk instance generik, modul yang dimaksud adalah modul yang mendeklarasikan generiknya.

Jadi ini ter-compile hanya dengan tipenya yang di-import:

```nim
# inner.nim
type Thing* = object
  v*: int
proc show*(t: Thing) = echo "thing ", t.v
proc banner*() = echo "unrelated"

# main.nim
from inner import Thing
let t = Thing(v: 3)
show(t)
```

`show` ter-resolve dan `banner` tidak, karena `banner` tidak pernah menyebut `Thing`. Batasnya ada pada daftar
parameter, bukan pada modul: routine dari modul yang sama yang menerima tipe itu bisa dijangkau, dan yang tidak
menerimanya tidak. Bukan juga modul argumennya secara umum — routine yang dideklarasikan di modul ketiga yang kebetulan
menerima `Thing` tidak ikut menempel, dan tetap tidak terlihat kecuali modul itu di-import.

Dua konsekuensi penting dalam praktik. Sebuah modul bisa di-import dengan `from m import nil` dan tetap dipakai lewat
routine tipe-tipenya, berkualifikasi atau tidak. Dan routine yang tidak diekspor tidak pernah menempel, jadi menjadikan
sebuah routine privat sudah cukup untuk membuatnya keluar dari lookup ini juga.

## `export` meneruskan

Sebuah modul yang membungkus modul lain bisa meneruskannya, sehingga pemanggilnya tidak perlu meng-import keduanya:

```nim
# support/report.nim
import shapes
export shapes
```

Sesudah itu, berkas yang meng-import `support/report` melihat `Shape`, `shape` dan `describe` tanpa meng-import
`shapes`. Kualifier `shapes.` juga tetap berfungsi untuk `export shapes` seluruh modul, dan sample bergantung padanya.

Forwarding juga bisa menyebut satu simbol, `export shapes.Shape`. Maka tipenya menyeberang, tetapi nama modulnya tidak:
`shapes.describe(s)` ditolak dengan `undeclared identifier: shapes`. Routine milik modul tetap sampai ke importer
kalau ia menempel ke tipe itu, seperti aturan bagian sebelumnya, jadi `describe(s)` berfungsi dan routine yang tidak
menerima `Shape` tidak. Pertahankan bentuk seluruh-modul kalau pemanggil membutuhkan kualifier.

Nama dalam statement `export` adalah nama modul, bukan path, dan ia di-resolve seperti import: relatif terhadap berkas
yang melakukan export. Modul di dalam subdirektori karena itu meng-import saudaranya sebagai `import shapes`, bukan
sebagai `import support/shapes`, dan mengekspornya dengan cara yang sama.

Pembedaan terakhir itu bukan kosmetik. Operand `export` yang bukan nama polos atau `module.name` — path adalah cara
realistis untuk mengenainya, tetapi `export 3` polos sudah cukup — tidak pernah melaporkan apa pun: front end berputar
dengan CPU penuh dan memakan memori tanpa output, dan ia tidak berhenti sendiri. Terukur di pin ini: `export 3` dan
`export support/shapes` masing-masing berjalan sampai batas 60 detik dan keluar dengan 142, tanpa pesan. Kegagalannya
ada di statement export, bukan di resolve path-nya, jadi `import` yang benar di atasnya tidak menyelamatkan build.

## `include`

`include` bukan import. Ia menempelkan teks berkas ke modul yang meng-include, sehingga tidak ada yang diekspor dan
tidak ada visibilitas yang berlaku:

```nim
# part.nim
proc twice(n: int): int = n * 2

# main.nim
include part
echo twice(4)
```

Itu mencetak `8` tanpa `*` di mana pun, karena `twice` sekarang adalah deklarasi `main`. Pakai `include` untuk memecah
body satu modul ke beberapa berkas, jangan pernah untuk berbagi kode antar modul: apa yang dideklarasikan berkas yang
di-include menjadi milik pengirimnya, termasuk nama-nama privatnya.

## Siklus

Dua modul yang saling meng-import ditolak:

```
Error: import cycle: 'b.nim' imports 'a.nim' without {.cyclic.}; every import on a cycle needs it
```

Pragma pada setiap import di dalam siklus membuatnya ter-build. Ini opt-in yang disengaja, dan pesannya menyebut berkas
dan import yang kekurangan pragma itu, jadi perbaikannya dijabarkan: taruh `{.cyclic.}` di keduanya.

## Saat dua modul mengekspor nama yang sama

Dua import yang membawa nama yang sama membuat pemanggilan ambigu, dan pesannya mendaftar kedua deklarasi beserta
berkas dan baris masing-masing:

```
main.nim(3, 5) Error: ambiguous call: 'show'
proc (n: int64) (declared in one.nim(2, 1))
proc (n: int64) (declared in two.nim(2, 1))
```

Perbaikannya adalah mengeluarkan satu sisi dari import polos: `import one except show`, atau pemanggilan berkualifikasi
`one.show(...)`, atau mempersempit kedua sisi, `from one import show` bersama `from two import nil`. `from` di satu sisi
saja tidak menyelesaikannya selama sisi lain masih import polos — kedua deklarasi tetap ada di scope dan pemanggilannya
tetap ambigu. Terukur: `from one import show` dengan `import two` ditolak, dan pasangan yang sama dengan
`from two import nil` di-build dan mencetak `one 3`.

## Global mutable melintasi batas modul

`var` yang diekspor bukan state bersama seperti yang diharapkan pembaca. Sebuah body routine yang membacanya atau
menulisnya ditolak, di modul sendiri maupun di modul lain:

```
util.nim(3, 21) Error: unsynchronized access to global variable 'counter'; pass it to a `.sync` routine or use `{.cast(assumeSync).}`
```

Pesan di atas untuk `proc show*() = echo counter` di `util.nim`. Penulisan dari body routine, `inc counter`, ditolak
dengan cara yang sama.

Statement level-modul dikecualikan, karena inisialisasi modul berjalan single-threaded, jadi `counter = 9` di awal
berkas ter-compile dan berfungsi. Body routine perlu pengecekannya dimatikan untuk akses itu, dan `{.cast(assumeSync).}:`
di sekitar blok melakukannya:

```nim
proc bump() =
  {.cast(assumeSync).}:
    inc counter
```

Saran pesan itu sendiri adalah jalur keempat dan itu nyata: serahkan global — atau salah satu field atau elemennya — ke
parameter `var` atau `ptr` sebuah routine `.sync`, yang boleh kamu tulis sendiri: `proc own(p: var int) {.sync.}` lalu
`own(counter)` ter-build, dan dua panggilan seperti itu diikuti pembacaan di bawah `{.cast(assumeSync).}` mencetak `2`. `.sync` dipercaya, tidak diperiksa. Jadi jalurnya
adalah statement level-modul, `{.cast(assumeSync).}:`, `{.feature: "assumeSync".}`, dan routine `.sync`. Keempatnya
adalah janji yang kamu buat, bukan pemeriksaan yang dijatuhkan compiler. Fitur itu adalah pragma modul:
`{.feature: "assumeSync".}` di awal modul membiarkan routine-nya membaca global tanpa cast (baris manualnya ada di
`doc/language.md:5454`).

## Dua tempat manual tidak cocok dengan pin

Statement import diterima di dalam body routine. `doc/language.md:5096` menyatakan ia hanya boleh di level top, tetapi
routine dengan `import util` di body-nya ter-build, dan import itu berlaku untuk seluruh modul: pemanggilan sesudah
routine yang memuat import itu juga ter-build. Bab ini mengajarkan bentuk top-level. Yang lain lebih buruk. Operand
`export` yang bukan nama memutar front end tanpa output alih-alih gagal, seperti yang dijelaskan di bagian `export`.
Keduanya ada di catatan review dan di `ERRATA.md`; tidak satu pun mengubah apa yang diajarkan bab ini.

## Nim 2 delta

*Apa yang Nim 2 lakukan.* Modul juga berupa berkas, `*` berarti export, dan `import x as y`, daftar `except` serta
`from ... import` ada dengan ejaan yang sama. Nim 2 juga menyuntikkan `system` di mana-mana, jadi `echo` tidak butuh
import (terukur di Nim 2.4.4), dan resolusi overload-nya tidak menjangkau modul sebuah tipe untuk pemanggilan biasa:
dengan hanya `from inner import Thing` di scope, `show(Thing(v: 3))` ditolak sebagai identifier yang tidak
dideklarasikan (terukur di Nim 2.4.4).

*Apa yang Nimony lakukan.* Ejaannya bertahan; dua kebiasaan tidak. Setiap modul meng-import `std/syncio` sebelum
mencetak, dan sebuah pemanggilan bisa menemukan routine yang menempel ke tipe argumennya walaupun modul itu di-import
dengan `from m import nil`. Aturan variabel yang diekspor juga baru dalam praktik: global mutable ditolak dari body
routine, untuk pembacaan maupun penulisan, kecuali pengecekannya dimatikan untuk akses itu.

*Apa yang rusak kalau kebiasaannya dibawa.* Modul yang disalin dari Nim 2 gagal di-build pada `echo` sampai
`std/syncio` di-import, dan import berganti nama yang dipakai untuk menyembunyikan nama tidak benar-benar
menyembunyikannya — `import util as u` tetap membiarkan `greet` bisa dipanggil. Pakai `from` atau `except` ketika
yang kamu maksud adalah mempersempit.

## Samples

`samples/16-modules-visibility/modules.nim`, dengan tiga berkas di bawah `samples/16-modules-visibility/support/`,
dikompilasi dan dijalankan di commit yang di-pin di kedua backend:

```
$ nimony c -r samples/16-modules-visibility/modules.nim
square: 4 sides, 360 degrees
4 sides
square: 4 sides, 360 degrees
SQUARE
note: square
square has 4 sides
```

Enam baris, dalam urutan itu, dan `nimony n -r` mencetak enam baris yang sama. Yang pertama datang lewat modul yang
diteruskan, yang kedua dari routine yang ditambahkan modul itu, yang ketiga adalah routine yang sama dipanggil lewat
nama modul, dan tiga yang terakhir memperlihatkan routine dari modul kedua, routine dari berkas yang di-include, dan
pembacaan field. `tools/verify-samples.sh` meng-compile dan menjalankannya di kedua backend bersama sisa buku, dan
tidak membandingkan stdout, jadi enam baris ini adalah hal yang dicek dengan mata.

## Cek

1. Pecah program satu berkas menjadi dua, dengan mengekspor hanya routine yang dibutuhkan berkas lain. Baca pesan yang
   kamu dapat sebelum menambahkan `*`, lalu tambahkan dan pastikan tidak ada yang lain berubah.
2. Ambil `Point` dari bab ini dan bangun satu dari `main` tanpa menyebut `x`. Cetak `p.y`, lalu tambahkan routine di modul
   yang mencetak `p.x` dan jelaskan kenapa nilai yang kamu lihat adalah `0`.
3. Ubah `import util` menjadi `from util import nil` dan buat setiap pemanggilan berkualifikasi. Lalu hapus kualifikasi
   dari satu pemanggilan yang argumennya tipe yang diekspor, dan jelaskan kenapa ia tetap ter-build.
4. Buat dua modul saling meng-import, baca pesan siklusnya, lalu tambahkan `{.cyclic.}` di tempat yang diminta. Sebutkan
   apa yang harus kamu ubah di modul kedua, bukan hanya di yang pertama.
5. Ekspor sebuah `var` dan tulis dari body routine. Baca pesannya, lalu perbaiki dengan `{.cast(assumeSync).}` dan tulis
   apa yang kamu janjikan kepada compiler.
