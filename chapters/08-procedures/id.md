---
chapter: 8
title: Procedures, Parameters, and Results
job: Define `proc` and `func`, return through `result`, pass by `var` and `sink`, and use default and named arguments.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/08-procedures/procedures.nim"]
glossary_added: ["proc", "func", "result", "var parameter", "out parameter", "sink parameter", "default argument", "named argument"]
---

# Prosedur, Parameter, dan Hasil

## Untuk apa bab ini

Semua bab sebelumnya adalah program yang tersusun dari statement. Routine memberi satu rangkaian statement
sebuah nama dan signature, supaya bagian lain buku ini bisa memanggilnya alih-alih mengulanginya. Nimony punya
dua deklarasi untuk itu: `proc`, yang boleh melakukan apa saja, dan `func`, yang tidak boleh menyentuh apa pun di
luar argumen dan hasilnya sendiri.

Bab ini mengurus seluruh batas sebuah panggilan — bagaimana argumen masuk, bagaimana hasil keluar,
dan bentuk parameter mana yang dipakai. Overloading dan method dispatch ada di Bab 9; bab ini
mengasumsikan satu routine per nama.

## `proc` adalah blok statement dengan nama

```
proc greet(name: string) =
  echo "hi ", name

greet("nimony")
```

```
hi nimony
```

`=` memulai body, dan body adalah blok statement satu indent lebih dalam (`doc/language.md:2329-2331`). Tidak ada
tipe kembalian setelah `)` berarti routine itu tidak menghasilkan apa pun: kamu memanggilnya untuk apa yang
dikerjakannya.

Parameter ditulis di dalam tanda kurung sebagai `name: type`. Tipenya berlaku untuk setiap nama sebelumnya,
melewati koma, dan berhenti di titik koma (`doc/language.md:2331-2336`). Jadi ini legal dan `c` punya tipenya
sendiri:

```
proc add(a, b: int; c: float): float =
  float(a + b) + c
```

`add(1, 2, 0.5)` mencetak `3.5`. Peringatan di guide itu nyata di 6.0.0: buang tipe dari grup pertama dan
deklarasinya ditolak — `proc bad(a; b: int)` gagal dengan `type or init value expected`, dilaporkan di nama
parameternya.

Tipe kembalian ditulis setelah tanda kurung penutup. Body-nya lalu bisa ditulis dalam dua bentuk. Bentuk blok
yang dipakai `greet`. Bentuk satu expression menulis nilainya di baris yang sama:

```
proc triple(x: int): int = x * 3
```

`triple(5)` adalah `15`. Ini bukan bentuk deklarasi kedua yang dipilih sesuai selera — ini routine yang sama
dengan body satu expression, dan kedua bentuk ada di standard library: `lib/std/colors.nim:20` menulis satu dengan
cara ini, `lib/std/syncio.nim:282` memakai blok.

## Expression terakhir body adalah hasil

Body blok adalah statement list expression, dan statement list expression bernilai expression terakhirnya
(`doc/language.md:1669-1673` mendefinisikan bentuk berkurung `(stmt1; stmt2; …; ex)`; menerapkannya ke body proc
adalah probe `g2/c8/d02.nim`). Jadi ini compile dan mengembalikan `5`:

```
proc f(): int =
  echo "body"
  5
```

`echo` adalah statement yang jalan lebih dulu; `5` adalah nilai yang dihasilkan body. Tidak ada penanda bahwa
baris terakhir istimewa, dan itulah kenapa expression sisa di routine yang sudah mengisi `result` layak
diwaspadai: expression itu menjadi hasil meskipun `result` sudah diisi. `proc f(): int = result = 1` yang diikuti
`5` mengembalikan `5`, bukan `1`. Tulis `discard` kalau itu bukan maksudmu.

## `result` adalah variabel

Routine dengan tipe kembalian punya variabel yang dideklarasikan implisit bernama `result` yang menyimpan nilai
kembaliannya (`doc/language.md:2358-2360`). Isi di mana saja di dalam body; saat body selesai, `result` itulah
yang diterima pemanggil:

```
proc f(a, b: int): int =
  result = a + b

echo f(2, 3)
```

Itu mencetak `5` tanpa satu pun `return`. Karena `result` adalah variabel biasa, pengisiannya bisa dipecah ke
beberapa cabang, dan aturan Bab 3 berlaku untuknya: setiap jalur yang sampai ke akhir harus sudah menulisnya.
Routine yang tidak pernah menulisnya gagal di-build:

```
proc counter(): int =
  discard

echo counter()
```

```
Error: cannot prove that result has been initialized
```

Itu pemeriksaan definite assignment yang sama yang menangkap `if` expression tanpa `else`; nama di pesannya
`result` karena kali ini memang variabel itu (`src/nimony/contracts_fir.nim:7130-7131`, yang membangun kalimat ini
untuk `result`; parameter `out` memakai kalimat yang sama di `:7133-7134`).

## `return`

`return expr` itu gula, dan guide mengatakannya dengan jelas: artinya `result = expr` lalu `return`
(`doc/language.md:2034-2041`). `return` tanpa expression adalah singkatan dari `return result`
(`doc/language.md:2034-2041`), yang hanya berguna setelah ada yang sudah mengisi `result`:

```
proc sign(n: int): int =
  if n > 0:
    result = 1
    return
  result = 0
```

`sign(4)` adalah `1`, `sign(-4)` adalah `0`. `return` telanjang itu keluar di baris tersebut dengan apa pun yang
sedang dipegang `result`.

Dengan nilai, ia keluar lebih awal dan melewati sisa body:

```
proc grade(n: int): string =
  if n >= 50:
    return "pass"
  echo "checked ", n
  "fail"
```

`grade(70)` adalah `pass` dan tidak mencetak apa pun lagi; `grade(10)` mencetak `checked 10` lalu mengembalikan
`fail` lewat expression terakhir body. Keluar lebih awal itu alat kontrol alur, bukan gaya — pakai `result` plus
expression terakhir kalau routine-nya terbaca dari atas ke bawah.

## Nilai default

Parameter boleh punya default (`doc/language.md:2349-2354`):

```
proc pad(n: int; width: int = 3): int = n * width

echo pad(7)
echo pad(7, 2)
```

`21` dan `14`. Guide menambahkan satu detail yang mudah terlewat: default **dihitung ulang setiap kali routine
dipanggil**, bukan sekali saat deklarasi (`doc/language.md:2349-2352`). Penghitung di level modul akan
menunjukkannya, tapi pin ini menolak bentuk itu dari `proc` biasa:

```
var counter = 0
proc bump(): int =
  counter = counter + 1
  counter
proc show(x: int = bump()) = echo x
```

```
Error: unsynchronized access to global variable 'counter'; pass it to a `.sync` routine or use `{.cast(assumeSync).}`
```

(`src/nimony/contracts_fir.nim:4588`). Demonstrasinya karena itu tidak ditampilkan di sini. Aturan bukunya ada di
`CONTRIBUTING.md`: bab yang menampilkan state mutable level modul menyebut aturan `.sync` di pemakaian pertama.

Satu bentuk ditolak di pin ini: default yang ditulis dalam bentuk parameter sebelumnya.

```
proc scaled(x: int; factor: int = x): int = x * factor
```

```
Error: a default value cannot refer to parameter 'x'
```

Compiler melaporkannya di default (`src/nimony/sem.nim:2446`). Build berhenti dengan exit 1, dan body menambah
`Type mismatch` lanjutan di `x * factor`. Catatan 0.6.3 untuk bab ini punya `[Bug]` backend C untuk bentuk yang
sama. Di 6.0.0 errornya berasal dari front end, sebelum backend mana pun jalan. Aturan bukunya: default adalah
literal atau expression yang tidak menyebut parameter mana pun dari routine yang sama.

## Argumen bernama

Argumen boleh diberikan dengan nama alih-alih posisi. Guide tidak mendeskripsikan bentuk ini — satu-satunya jejak
di `doc/` adalah tag NIF untuk "explicitly named arguments in function calls" (`doc/tags.md:33`) — jadi seluruh
bagian ini hasil probe di 6.0.0, bukan kutipan:

```
proc pad(n: int; width: int = 3): int = n * width

echo pad(width = 2, n = 7)
```

`14`. Nama boleh datang tidak berurutan, dan parameter yang kamu lewati tetap memakai default-nya: `pad(n = 7)`
adalah `21`. Namanya diperiksa — `pad(count = 1)` gagal dengan `named argument not found` — dan jumlahnya juga:
`pad(1, 2, 3)` gagal dengan `too many arguments`. Keduanya dilaporkan di call site dengan deklarasinya disebut di
bawahnya (`src/nimony/sigmatch.nim:314` dan `:310`), dan itu bagian yang berguna ketika sebuah default membuatmu
mengirim satu argumen lebih banyak.

Pakai nama kalau panggilan punya dua argumen bertipe sama dan urutannya tidak jelas dari nama fungsinya.
`pad` simetris, jadi `pad(2, 7)` dan `pad(7, 2)` sama-sama `14`, begitu juga `pad(width = 2, n = 7)`. Urutan
penting untuk routine yang tidak simetris. Dengan `proc sub(a, b: int): int = a - b`, `sub(7, 2)` adalah `5`,
`sub(2, 7)` adalah `-5`, dan `sub(b = 2, a = 7)` adalah `5`. Bentuk bernama mengatakan angka mana yang mana,
jadi pembaca yang salah menebak urutannya tidak bisa salah membaca pemanggilannya.

## Parameter `var`

Awali tipenya dengan `var` dan parameternya menjadi pegangan ke variabel pemanggil
(`doc/language.md:2519-2522`):

```
proc bump(x: var int) =
  x = x + 1

var n = 5
bump(n)
echo n
```

`6`. Penulisan di dalam routine terlihat di luarnya, karena parameter `var` adalah pointer tersembunyi ke
argumennya (`doc/language.md:2519-2522`).

Argumennya harus sebuah place, bukan nilai. `bump(7)` ditolak:

```
Error: cannot pass 7 to var/out T parameter
```

Aturannya sama dengan yang dipakai Bab 3 untuk assignment: yang di kiri harus variabel yang punya
penyimpanan. `let` juga tidak bisa.

## Parameter `out`

`out T` adalah saudara yang hanya menulis (`doc/language.md:2989-2991`). Ia ada untuk kasus di mana routine
harus menghasilkan lebih dari satu hasil dan nilai kembalian saja tidak cukup:

```
proc split(a, b: int; q, r: out int) =
  q = a div b
  r = a mod b

var q, r: int
split(8, 5, q, r)
echo q, " ", r
```

`1 3`. Compiler memeriksa routine-nya, bukan tiap panggilan: setiap jalur sebelum return harus mengisi setiap
parameter `out` (`src/nimony/contracts_fir.nim:7133-7134`). Pindahkan pengisian `r` ke dalam blok `if false:` dan
routine berhenti bisa di-build dengan `cannot prove that r has been initialized` — kalimat yang sama dengan variabel
lokal yang mungkin dilewati sebuah cabang tanpa diisi.

Satu perbedaan dari deskripsi guide layak disebut terus terang. `doc/language.md:2991` bilang parameter `out`
"must be written to before it can be used"; di 6.0.0 routine-nya tetap bisa di-build kalau kamu membacanya
lebih dulu. Yang dibaca adalah nilai pemanggil saat itu, bukan nilai baru: `var v = 9` yang dikirim ke routine
yang meng-echo parameternya sebelum mengisinya mencetak `before 9`. Variabel yang baru saja dideklarasikan
pemanggil bernilai `0`, dan itu sebabnya bentuk ini terlihat aman di percobaan pertama. Yang ditegakkan
adalah pemeriksaan setiap jalur pada routine-nya, bukan penghalang baca. Jangan tulis routine yang membaca
parameter `out` sebelum mengisinya — ia tetap bisa di-build, dan yang dibacanya adalah isi penyimpanan pemanggil.

## Lebih dari satu hasil, dua cara

Parameter `var` dan `out` adalah satu cara mengembalikan beberapa nilai. Tuple cara lainnya, dan ia menaruh
hasilnya di tipe kembalian tempat pemanggil bisa melihatnya:

```
proc divmod(a, b: int): (int, int) = (a div b, a mod b)

let t = divmod(8, 5)
echo t[0], " ", t[1]
```

`1 3`. Tuple-nya dibangun di body expression dan di-index di call site. Bab 10 membahas akses tuple dengan
benar; yang penting di sini adalah pilihannya: parameter kalau routine-nya juga punya efek samping yang harus
dilaporkan, tuple kalau nilainya adalah seluruh jawabannya.

## Parameter `sink`

`sink T` menandai parameter yang boleh diambil alih routine (`doc/language.md:4028-4036`):

```
proc take(s: sink string) =
  echo "sink got ", s

var text = "abc"
take(text)
echo "sink after ", text
```

```
sink got abc
sink after abc
```

Variabel pemanggil masih berisi `abc` setelah panggilan, jadi di 6.0.0 `sink` pada `string` adalah izin, bukan
perpindahan yang terlihat: ia memberitahu compiler bahwa callee boleh menyimpan penyimpanan argumennya alih-alih
menyalinnya, dan tidak ada yang berubah di call site. Tulis kalau routine-nya memang menyimpan apa yang
diberikan — kode container di standard library melakukannya — dan jangan berharap ia mengosongkan variabelmu
atau membuat panggilan lebih murah dengan cara yang bisa kamu ukur.

## `func` adalah proc tanpa efek samping

`func` mendeklarasikan routine yang diperlakukan `noSideEffect` secara default, sementara `proc` diperlakukan
punya efek samping (`doc/language.md:3353-3355`). Bebas efek samping berarti, dalam kata-kata guide, tidak ada
akses ke variabel global atau thread-local, tidak ada panggilan routine yang punya efek samping, dan tidak ada
mutasi lewat `ref` atau `ptr`.

Aturan praktisnya pendek: kalau routine-nya hanya membaca argumen dan menghitung, tulis `func`. Kalau ia
meng-echo, menulis berkas, atau mengubah sesuatu yang bisa dilihat pemanggil, tulis `proc`.

Mencoba menipu akan tertangkap. `func` yang meng-echo gagal di-build:

```
Error: cannot call a routine with side effects from a `.noSideEffect` context
```

Error-nya menunjuk ke dalam `syncio`, karena `echo` adalah routine berefek samping yang dipanggil. Kalau efeknya
memang disengaja, deklarasinya bisa mengatakan itu — `{.sideEffect.}` pada `func` mengembalikan perilaku `proc`
dan panggilannya compile lalu jalan (`doc/language.md:3398`).

Satu nuansa yang guide sebutkan dan compiler tegakkan: `func` boleh menulis parameter `var`-nya sendiri —
variabel yang disebut pemanggil — tapi tidak apa pun di balik `ref` atau `ptr` (`doc/language.md:3367`). `func`
yang menambah ke `var seq[int]` lolos dan sequence pemanggil bertambah; `func` yang menulis `n.x` lewat objek
`ref` ditolak dengan ``cannot mutate n.x through a ref/ptr in a `.noSideEffect` context``. Menjumlah ke `result` di
atas sequence itu urusan lain: body-nya harus mengisi `result = 0` sebelum loop, atau routine-nya gagal di-build
dengan `cannot prove that result has been initialized` yang sama dengan jalur lain yang meninggalkannya kosong.

Tidak ada inferensi `noSideEffect` (`doc/language.md:3392`): `proc` tidak diam-diam diperlakukan murni karena
body-nya terlihat murni. Default-nya berasal dari deklarasinya, dan anotasinya yang menimpa.

## Nilai bukan statement

Posisi statement tidak menerima nilai. Memanggil routine yang mengembalikan sesuatu lalu mengabaikan hasilnya
adalah error statis (`doc/language.md:1692-1693`; `src/nimony/sem.nim:762`):

```
proc add(a, b: int): int = a + b

add(1, 2)
```

```
Error: expression of type `int64` must be discarded
```

Tulis `discard add(1, 2)` kalau nilainya memang tidak diinginkan (`doc/language.md:1685-1689`). Aturan yang sama
membuat routine void tidak bisa dipakai sebagai nilai: `let x = greet("a")` tidak bisa di-build, dengan
`expression 'greet("a")' has no type (or is ambiguous)`, karena tidak ada yang bisa diikat.

## Bentuk panggilan

Tiga bentuk, panggilan yang sama (`doc/language.md:2376-2386`).

**Posisional**, dengan tanda kurung: `add(1, 2)`.

**Bentuk dot**, di mana receiver menjadi argumen pertama (`doc/language.md:3062-3068`): `5.add(6)` adalah
`add(5, 6)` dan mencetak `11`. Ia berpadu dengan default: `1.optarg(optarg(8))` memanggil `optarg(1, optarg(8))`
dan mencetak `9`.

**Bentuk command**, tanpa tanda kurung, hanya di tempat panggilannya berupa statement
(`doc/language.md:3094-3100`):

```
proc note(msg: string) =
  echo "note ", msg

note "no parens"
```

Di posisi expression, bentuk command hanya menerima satu argumen: `let single = singlearg 2` compile. Dua argumen
di posisi itu adalah syntax error di 6.0.0 — `let r = add 1, 2` melaporkan `invalid indentation`. Tulis tanda
kurungnya kalau di posisi expression.

Dan panggilan tanpa argumen selalu butuh tanda kurungnya: nama telanjang adalah routine-nya sendiri, sebuah
nilai bertipe routine itu. `echo f` di mana `f` tidak butuh argumen adalah type mismatch; pesannya mendaftar
sebelas kandidat overload `write` di `lib/std/syncio.nim:378-419`, dan salah satu baris di daftar itu adalah
`expected: int64 but got: proc (): int64`.

## Rekursi dan urutan deklarasi

Routine boleh memanggil dirinya sendiri (`doc/language.md:2389`):

```
proc fact(n: int): int =
  if n <= 1:
    1
  else:
    n * fact(n - 1)
```

`fact(5)` adalah `120`. Rekursinya adalah panggilan biasa, bukan bentuk khusus; base case-nya adalah `if` yang
kembali tanpa memanggil dirinya lagi.

Urutan deklarasi tidak penting di level modul. Panggilan boleh muncul di atas deklarasi yang jadi tujuannya —
ini hasil probe di 6.0.0, bukan kutipan, karena guide tidak punya kalimat tentangnya:

```
echo later(4)

proc later(x: int): int = x + 1
```

Itu mencetak `5`. Seluruh modul ada dalam cakupan resolusi nama, jadi `proc` tidak butuh forward declaration
seperti prototype di C. Nama yang tidak ada di mana pun adalah error lain, dilaporkan sebagai
`undeclared identifier: 'nothere'` — pencarian seluruh modul itulah yang membuat panggilan di atas deklarasinya bekerja.

## Samples

`samples/08-procedures/procedures.nim` — setiap konstruksi di bab ini, berurutan. Jalankan dengan kedua backend:

```
nimony c -r samples/08-procedures/procedures.nim
nimony n -r samples/08-procedures/procedures.nim
```

Kedua jalan exit 0 dan mencetak 21 baris yang sama:

```
block 42
single 15
result hi!!
early pass
late checked 10
fail
bare 1 0
default 21
named 14
var 6
out 1 3
tuple 1 3
sink got abc
sink after abc
func 49
override ran
override 1
dot 11
note no parens
fact 120
later 5
```

Tiga baris membawa pelajarannya sendiri. `late checked 10` dan `fail` sesudahnya adalah satu routine: `echo`-nya
jalan, lalu expression terakhir body menjadi hasilnya, jadi label dan nilainya mendarat di baris terpisah.
`override ran` sebelum `override 1` adalah `func` ber-`{.sideEffect.}` yang mencetak sebelum nilainya dipakai.
`sink after abc` adalah parameter `sink` yang meninggalkan variabel pemanggil apa adanya.

## Cek

1. Tulis `proc double(x: int): int` dengan body blok `x * 2`, lalu bentuk satu expression dari routine yang sama.
   Harapan: nilai yang sama dari keduanya.
2. Tulis body blok yang meng-echo `body` lalu punya `5` sebagai baris terakhirnya. Harapan: `body`, lalu `5`.
3. Tulis `proc counter(): int` dengan body `discard`. Harapan: `cannot prove that result has been
   initialized`.
4. Jalankan contoh `sign`. Harapan: `1` untuk `4` dan `0` untuk `-4`. Ganti `return` telanjang dengan `return
   result`. Harapan: tidak berubah.
5. Jalankan contoh `grade` dengan `70` dan dengan `10`. Harapan: `pass` saja, lalu `checked 10` diikuti `fail`.
6. Tulis `pad(n: int; width: int = 3)`. Harapan: `pad(7)` adalah `21`, `pad(7, 2)` adalah `14`, `pad(width = 2,
   n = 7)` adalah `14`. Coba `pad(count = 1)`. Harapan: `named argument not found`. Coba `pad(1, 2, 3)`.
   Harapan: `too many arguments`.
7. Tulis `proc scaled(x: int; factor: int = x): int`. Harapan: `a default value cannot refer to parameter 'x'`.
   Ganti default-nya jadi `3`. Harapan: compile.
8. Jalankan contoh `bump`. Harapan: `6`. Ganti panggilannya jadi `bump(7)`. Harapan: `cannot pass 7 to var/out T
   parameter`.
9. Jalankan contoh `split`. Harapan: `1 3`. Pindahkan `r = a mod b` ke dalam `if false:` lalu build ulang.
   Harapan: `cannot prove that r has been initialized`.
10. Jalankan contoh `divmod`. Harapan: `1 3`.
11. Jalankan contoh `take`. Harapan: `sink got abc` lalu `sink after abc`.
12. Tulis `func square(x: int): int = x * x`. Harapan: `49`. Tambahkan `echo "side"` ke body-nya. Harapan:
    ``cannot call a routine with side effects from a `.noSideEffect` context``. Tambahkan `{.sideEffect.}` ke
    deklarasinya. Harapan: compile dan mencetak.
13. Panggil routine yang mengembalikan `int` sebagai statement. Harapan: ``expression of type `int64` must be
    discarded``. Bungkus dengan `discard`. Harapan: compile.
14. Tulis contoh `note` dengan `note "no parens"`. Harapan: `note no parens`. Coba `let r = add 1, 2` dengan
    `add` dua argumen. Harapan: `invalid indentation`. Tambahkan tanda kurungnya. Harapan: compile.
15. Tulis `echo f` di mana `f` routine `int` tanpa argumen. Harapan: type mismatch yang memuat `proc ():
    int64`. Tulis `echo f()`. Harapan: nilainya.
16. Jalankan contoh `fact`. Harapan: `120`. Tulis `echo later(4)` di atas `proc later(x: int): int = x + 1`.
    Harapan: `5`.
