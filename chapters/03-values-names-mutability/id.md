---
chapter: 3
title: Values, Names, and Mutability
job: Introduce `let`, `var`, `const`, lexical scope, and the fact that names are case-sensitive.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/03-values-names-mutability/values.nim"]
glossary_added: ["let variable", "case-sensitive identifier", "scope (of a name)", "zero value"]
---

# Nilai, Nama, dan Mutabilitas

## Untuk apa bab ini

Nimony memberimu tiga cara menempelkan nama pada sebuah nilai, dan ketiganya hanya berbeda di satu pertanyaan:
*bisakah nama ini ditulis lagi setelah baris yang mendeklarasikannya lewat?* `const` bilang tidak, dan nilainya
ditetapkan sebelum program berjalan. `let` bilang tidak, dan nilainya ditetapkan saat deklarasinya dijalankan.
`var` bilang bisa.

Itu seluruh aturannya, dan layak dipelajari persis sekarang karena hampir semua bab berikutnya jadi lebih mudah
dibaca begitu kamu tahu nama mana yang boleh berubah. Bab ini juga membahas dua hal tentang nama itu sendiri:
ejaannya harus persis, yang berbeda dari Nim 2, dan sebuah nama hanya hidup di block yang mendeklarasikannya, yang
sama di kedua bahasa.

## Tiga deklarasi, tiga janji

### `const`: ditetapkan sebelum program berjalan

`const` terikat pada constant expression. `doc/language.md` di pin membatasinya ke literal, operator bawaan,
konstanta yang sudah dideklarasikan sebelumnya, dan panggilan routine yang semua argumennya bisa dievaluasi saat
compile time (`doc/language.md:25-32`). Nilainya selesai saat kompilasi, jadi ketika programmu mulai berjalan tidak
ada lagi yang perlu dihitung.

```
const Language = "nimony"
const Banner = Language & " / names and values"
```

Penyambungan string itu terjadi saat kompilasi. Panggilan routine juga, asal tidak ada bagian yang membutuhkan
program yang sedang berjalan:

```
proc double(x: int): int = x * 2
const Twice = double(4)          # 8, computed while compiling
```

Bagian const mengubah subjek setelah itu: simbol konstanta boleh dipakai sebagai constant expression, dan bagian nilai
dari tiap konstanta membuka scope-nya sendiri, jadi nama yang dideklarasikan di dalamnya tidak bocor ke baris
berikutnya (`doc/language.md:1837-1840`).

### `let`: satu kali penetapan

`let` mengikat nilai sekali, di titik deklarasinya dijalankan, lalu menolak setiap penulisan sesudahnya. Ini
deklarasi yang paling sering kamu pakai: kebanyakan nilai di program yang bentuknya bagus dibaca berkali-kali dan
ditulis sekali.

```
let limit = 3
```

Menulis ke sana adalah compile error, bukan error saat runtime:

```
Error: invalid reassignment to `let` variable
```

Language guide membuat dua klaim tentang `let` yang tidak keduanya berlaku di 6.0.0. Guide bilang variabel `let`
bukan l-value, jadi ia tidak bisa dilewatkan ke parameter `var`, dan alamatnya tidak bisa diambil
(`doc/language.md:1760-1761`). Bagian pertama berlaku: melewatkan `let` ke parameter `var` ditolak dengan
`cannot pass x to var/out T parameter` (`src/nimony/derefs.nim:1192`). Bagian kedua tidak berlaku. Bagian `addr`
di guide yang sama bilang mengambil alamat variabel `let` diizinkan (`doc/language.md:2315-2317`), dan
`let p = addr x` memang ter-compile di 6.0.0. Buku ini mengikuti compiler di sini dan mencatat kontradiksinya untuk
tech review manusia.

Guide juga bilang `let` wajib mendefinisikan nilai saat dideklarasikan, dengan satu pengecualian untuk pragma bergaya
`importc` (`doc/language.md:1765-1768`). Compiler tidak menegakkan aturan itu dalam bentuk yang diberikan guide.
`let x: int` di level modul tanpa nilai ter-compile dan terbaca `0`. `let x: int` lokal ter-compile saat setiap
jalur menetapkannya sebelum dipakai, dan bagian strict definitions memang mengizinkan bentuk itu
(`doc/language.md:2497-2499`). Jika ada jalur yang tidak menetapkannya, compiler berhenti dengan
`cannot prove that x has been initialized` (`src/nimony/contracts_fir.nim:4668`). Pengecualian `importc` berlaku di level modul. `let maxPath {.importc: "PATH_MAX", header: "<limits.h>".}: cint`
di level modul tanpa nilai ter-compile di kedua backend, tetapi keduanya mencetak nilai yang berbeda: `nimony c`
membaca header dan mencetak `1024` di macOS, sedangkan `nimony n` mencetak `0`, karena backend native tidak mengambil
nilai dari header C. Di dalam proc, `let` yang sama ditolak dengan `an importc/exportc variable must be global`
(`src/nimony/semdecls.nim:602-603`), kecuali juga memakai `{.global.}`. Dengan `{.global.}` versi proc ikut ter-compile, dengan pembagian yang sama: `1024` di `nimony c`, `0` di `nimony n`.

### `var`: yang boleh ditulis ulang

`var` mendeklarasikan nama yang bisa diubah. Inilah deklarasi yang berubah, dan di Nimony ini juga yang paling banyak
diperiksa:

```
var total = 0
for i in 1 .. limit:
  total = total + i
```

`var` di level modul mulai dari zero value tipenya, ditulis atau tidak ditulis: `int` terbaca `0`, `string` terbaca
`""`, dan object yang tersusun dari keduanya terbaca serba nol.

`var` di level modul adalah global, dan global punya satu aturan tambahan. Routine yang membaca atau menulis global
ditolak kecuali aksesnya disinkronkan. Untuk routine yang membaca satu global, compiler melaporkan:

```
Error: unsynchronized access to global variable 'g'; pass it to a `.sync` routine or use `{.cast(assumeSync).}`
```

(`src/nimony/contracts_fir.nim:4588`). Contoh di bab ini hanya menyentuh global dari kode level modul, jadi aturan
itu tidak terpicu di sini. Konkurensi ada di Bab 24.

Di dalam routine, aturannya berasal dari control flow analysis (`doc/language.md:1737`): sebuah local harus terbukti
sudah ditulis sebelum dibaca. `var chosen: int` yang tidak ditulis di jalur mana pun menghentikan build dengan
`Error: cannot prove that chosen has been initialized`; menulis di kedua cabang memenuhi analisisnya, menulis di satu
cabang saja tidak.

Pemeriksaannya soal bukti, bukan soal tipe: `int` juga gagal di situ. Kasus yang berbeda adalah `var` di level modul
dengan tipe yang tidak punya default value — itu langsung ditolak di deklarasinya:

```
Error: 'base' is of type 'ref int64 not nil', which has no default value (it contains a not-nil pointer): give it an initial value
```

`{.noinit.}` mematikan pemeriksaan itu dan menyerahkan storage mentahnya kepadamu: dibaca sebelum ditulis, isinya apa
pun yang kebetulan ada di memori, dan itu tidak harus `0` (`doc/language.md:1722-1723`).

Local yang dideklarasikan tetapi tidak pernah dibaca juga merupakan error di 6.0.0, dengan pesan
``'v' is declared but not used; mark it `{.used.}` if that is intended`` (`src/nimony/derefs.nim:768`). Variabel level
modul tidak diperiksa dengan cara ini.

## Nama peka huruf besar-kecil

Ini perbedaan pertama yang nyata dari Nim 2, dan perbedaannya hanya di ejaan.

Nimony case-sensitive: dua identifier yang beda huruf besar-kecil adalah dua identifier (`doc/language.md:7`;
`doc/differences.md:23`). Jadi ini ter-compile, dan kedua nama tetap hidup:

```
let step = 2
let Step = 5
echo step      # 2
echo Step      # 5
```

Tidak ada "mirip-mirip". Memakai ejaan yang tidak ada adalah error di titik pemakaiannya:

```
Error: undeclared identifier: my_value
```

padahal deklarasinya `let myValue = 1`. Alasan perubahan ini disebut terus terang di language guide — kesederhanaan
implementasi — dan bisa berubah di masa depan, yang justru jadi alasan buku ini menyebutnya di pin, bukan sebagai
kebenaran permanen.

Kalau kamu mem-port sebuah modul dan butuh aturan Nim 2 kembali, jalan keluarnya ada dan sifatnya per modul:

```
{.feature: "ignoreStyle".}
```

Dengan baris itu di atas, `myValue`, `my_value` dan `myvalue` menunjuk ke simbol yang sama (pencariannya ada di
`src/nimony/identstyle.nim:9`). Itu switch kompatibilitas, bukan gaya yang diajarkan buku ini; kode yang ditulis baru
sebaiknya mengeja nama dengan persis.

## Di mana sebuah nama hidup

Sebuah identifier berlaku dari titik deklarasinya sampai akhir block tempat ia dideklarasikan
(`doc/language.md:5204-5215`). Block yang lebih dalam boleh mendeklarasikan ejaan yang sama lagi, dan di dalam block
itu deklarasi dalamnya yang kamu dapat:

```
block:
  let step = 100
  echo step     # 100

echo step       # 2 — the outer let, untouched
```

Dua aturan membuat ini tidak jadi teka-teki. Sebuah identifier tidak bisa dideklarasikan ulang di block yang *sama*,
hanya di block yang bersarang — compiler-nya bilang `Error: attempt to redeclare: step`
(`src/nimony/sembasics.nim:575,676`). Dan nama khusus `_` tidak pernah masuk ke scope sama sekali, jadi `let _ = 123`
dievaluasi lalu dibuang, dan kamu boleh menulisnya ulang sesering yang kamu mau.

## Nim 2 delta: ejaan

> **Yang dilakukan Nim 2.** Identifier tidak peka gaya penulisan: `myValue`, `my_value` dan `myvalue` adalah satu
> nama, dan ejaan campur dalam satu berkas itu normal. Nilai `const` juga dihitung saat kompilasi, dan panggilan
> seperti `const Twice = double(4)` sudah berjalan.
>
> **Yang dilakukan Nimony.** Identifier harus persis (`doc/language.md:7`), dengan `{.feature: "ignoreStyle".}`
> tersedia per modul untuk kode hasil port. `const` mengikuti aturan yang sama (`doc/language.md:25-32`): panggilan
> routine diterima asal semua argumennya bisa dihitung saat kompilasi. Bagian ini bukan delta.
>
> **Apa yang rusak kalau kebiasaannya dipertahankan.** Kode hasil port berhenti di `undeclared identifier` pada
> varian ejaan yang dulu diterima Nim 2 — perbaikannya mekanis, tapi datangnya sebagai seratus error, bukan satu.
> Dan `const` yang nilainya bergantung pada `var` tetap compile error, jadi menghitung "konstanta" dari data runtime
> tetap mustahil; obatnya `let`, bukan pragma.

## Samples

- `samples/03-values-names-mutability/values.nim` — satu program yang mendeklarasikan ketiga bentuk, menghitung
  `const` lewat panggilan routine, menjaga dua nama yang beda huruf besar-kecil tetap hidup, membayangi salah satunya
  di block bersarang, dan mendeklarasikan `var` di level modul tanpa nilai yang kemudian ditulis oleh kedua cabang.
  Dibuktikan oleh `tools/verify-samples.sh` di bawah `nimony c -r` dan `nimony n -r`, yang mengompilasi dan
  menjalankannya lalu memeriksa exit code. Outputnya identik di kedua backend.

  Output yang diharapkan, berurutan — verifier memeriksa compile, run dan exit code, bukan stdout, jadi daftar ini
  adalah pemeriksaannya:

  ```
  nimony / names and values
  8
  6
  2
  5
  100
  2
  1
  ```

## Cek

1. Deklarasikan `let n = 1` lalu `n = 2`. Harapan: compile error `invalid reassignment to \`let\` variable`,
   dilaporkan di assignment-nya, bukan di deklarasinya.
2. Deklarasikan `let step = 2` dua kali di block yang sama. Harapan: `attempt to redeclare: step`. Pindahkan yang kedua
   ke dalam `block:` dan keduanya ter-compile.
3. Deklarasikan `let myValue = 1`, lalu `echo my_value`. Harapan: `undeclared identifier: my_value`. Tambahkan
   `{.feature: "ignoreStyle".}` di atas deklarasinya dan jalankan lagi: harapan, ia ter-compile dan mencetak `1`.
4. Hitung `const Twice = double(4)` dengan `double` sebuah proc satu baris. Harapan: ter-compile dan mencetak `8`.
   Lalu ganti argumennya dengan `var` level modul dan build lagi. Harapan: compile error di baris `const`,
   `undeclared identifier: x`. Jika `var`-nya ada di dalam proc, pesannya
   `cannot evaluate expression at compile time: double(x)`. Baca error pertama; baris setelahnya bisa berasal dari
   `std/syncio`.
5. Tulis `var chosen: int` di dalam sebuah proc tanpa menulisnya di jalur mana pun, lalu baca. Harapan:
   `cannot prove that chosen has been initialized`. Lalu pastikan setiap jalur menulis lebih dulu, dan build lagi:
   harapan, ia ter-compile. Perhatikan bahwa blok yang sama di level modul tidak gagal — di sana nilainya `0`.
