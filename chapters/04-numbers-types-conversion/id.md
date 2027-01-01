---
chapter: 4
title: Numbers, Types, and Conversion
job: Cover integers, floats, booleans, characters, ranges, and explicit conversion, including the fact that integer overflow wraps instead of raising.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/04-numbers-types-conversion/numbers.nim"]
glossary_added: ["integer type", "floating-point type", "narrowing conversion", "wrapping overflow", "range type"]
---

# Angka, Tipe, dan Konversi

## Untuk apa bab ini

Setiap nilai dalam program Nimony punya tepat satu tipe, dan compiler sudah menyimpulkannya sebelum kamu
menyebutnya. Untuk angka, kesimpulan itu menentukan tiga hal yang langsung terasa: seberapa banyak ruang yang
dimiliki nilai itu, apa yang terjadi ketika sebuah perhitungan butuh ruang lebih besar dari itu, dan apakah dua
nilai bertipe berbeda boleh bertemu dalam satu expression.

Bab ini membahas tipe numerik, dua tipe non-numerik yang setiap hari kamu pegang di variabel — `bool` dan `char` —
dan satu tempat di mana tipe bukan sekadar label melainkan bukti: `range`. Konversi dapat bagiannya sendiri karena
Nimony relatif sedikit melakukannya untukmu.

## Tipe integer

`int` adalah integer yang kamu pakai sebagai default. Lebarnya sama dengan pointer pada mesin yang kamu compile
(`doc/language.md:63`), jadi di host 64-bit `sizeof(int)` adalah `8` dan jangkauannya dari `low(int)` sampai
`high(int)`. Kalau kamu butuh lebar yang tidak bisa diubah platform, sebut namanya: `int8`, `int16`, `int32`,
`int64`, dan keluarga unsigned `uint`, `uint8`, `uint16`, `uint32`, `uint64` (`doc/language.md:63-72`). Tabel yang
sama memberi sufiks literal kepada tiap tipe kecuali `int`, jadi literal-nya sendiri bisa membawa lebar:

```
let small = 127'i8
let big = 9223372036854775807'i64
let byte = 255'u8
```

Satu kebiasaan dari C sebaiknya ditinggalkan di sini: `int` bukan "32 bit, kira-kira". Ia adalah tipe yang lebarnya
mengikuti target, dan kode yang butuh lebar pasti menyebutkannya. Tipe unsigned sebagian besar ada untuk batas C,
yaitu Bab 22; untuk aritmetika di programmu sendiri, `int` adalah default-nya.

## Apa yang terjadi saat integer overflow

Aritmetika signed wrap. `doc/language.md:77-89` menyatakan aturannya di pin: ketika hasil matematis `+`, `-`, `*`
atau unary `-` pada tipe signed `T` tidak muat di `T`, hasilnya adalah nilai itu modulo `2^bits` dalam two's
complement. Jadi `127'i8 + 1'i8` adalah `-128'i8`, `high(int64) + 1` adalah `low(int64)`, dan tidak ada error —
baik saat compile time maupun runtime.

Itulah seluruh bedanya dengan Nim 2, dan ini bukan konfigurasi: `doc/differences.md:26` mencatat bahwa overflow
signed wrap **alih-alih** melempar `OverflowDefect`, dan backend C dikompilasi dengan `-fwrapv`
(`doc/language.md:83`) supaya compiler C tidak boleh menganggap sebaliknya. Flag itu hanya mencakup `+`, `-` dan `*`.
Nilai minimum yang dibagi atau di-mod dengan `-1` ditangani oleh helper di C prelude (`src/lengc/cprelude.nim:461-463`).
Tidak ada yang dilempar untuk kamu tangkap. `OverflowDefect` sekarang bahkan tidak lagi dideklarasikan (lihat kotak Nim 2
delta di bawah).

Konsekuensinya mudah diucapkan dan mudah dilupakan: angka yang kelihatan mustahil adalah cacat di aritmetika-mu,
bukan sinyal dari bahasa. Kalau sebuah nilai penting, periksa batasnya sebelum operasi, atau minta flag-nya.
`{.keepOverflowFlag.}` menjaga flag CPU tetap hidup di sekitar satu blok, dan `overflowFlag()` melaporkan apakah
`+`, `-` atau `*` signed terakhir di dalamnya overflow (`doc/language.md:91-99`):

```
var top = 9223372036854775807'i64
var wrapped: int64
var overflowed = false
{.keepOverflowFlag.}:
  wrapped = top + 1'i64
  overflowed = overflowFlag()
# wrapped is -9223372036854775808, overflowed is true
```

Sample menjalankan blok ini sebagai baris 19–26 dari `numbers.nim`.

Expression konstanta adalah pengecualiannya, dan itu compile error, bukan wrap. `const X = 127'i8 + 1'i8` menghentikan
build dengan `Error: expression overflow at compile time: 127'i8 + 1'i8` (`doc/language.md:101-102`; pengecekannya ada
di `src/nimony/expreval.nim:494`), karena konstanta yang tidak bisa memuat nilainya sendiri adalah kesalahan di
source, bukan kondisi runtime.

Pembagian dan modulo integer dengan nol bukan wrap, dan tidak ada yang menangkapnya. Divisor yang nol saat compile
time adalah compile error. Untuk `1 div 0` pesannya `division by zero: '0' is 0`; dengan `const z` yang bernilai nol pesannya
menyebut divisor, `'z' is 0` (`src/nimony/contracts_fir.nim:4553`). Di dalam ekspresi `const`, error-nya berbunyi
`expression overflow at compile time` (`src/nimony/expreval.nim:494`, dan pesan yang sama di operator lain di berkas itu). Divisor yang nol saat runtime menulis `division by zero` ke stderr lalu
menghentikan program (`lib/std/system/panics.nim:124-129`; `doc/differences.md:27`). Build `-d:danger` menghapus
pengecekan runtime itu (`src/nimony/nimony.nim:275-276`), dan language guide menyatakan hasilnya kemudian tidak
terdefinisi (`doc/language.md:115-116`). Di 6.0.0 build itu memang menghapus pengecekan: program yang berhenti di build default dan `-d:release`
tetap berjalan di `-d:danger`, mencetak `0` untuk `7 div z` dan keluar dengan exit 0, di `nimony c` maupun
`nimony n`. Nilai yang tercetak bukan hasil yang terdefinisi, jadi jangan mengirim build `-d:danger` berdasarkan satu
run ini.

## Dua keluarga angka yang tidak bercampur

`float` adalah tipe floating-point generik dan lebarnya 64 bit; `float32` dan `float64` ditulis lengkap saat lebar
itu penting (`doc/language.md:141-149`). Keduanya mengikuti IEEE 754, dan pengecualian IEEE — invalid, division by
zero, overflow, underflow, inexact — diabaikan saat eksekusi (`doc/language.md:157`).

Integer dan float tidak saling dikonversi dengan sendirinya. `doc/language.md:154-155` menyatakannya terang-terangan:
"Integer types are not converted to floating-point types automatically and vice versa." Yang dilakukan compiler adalah
menerima literal, karena literal angka belum punya tipe sampai konteksnya memberinya tipe (`doc/language.md:1214`;
relasi Convertible ada di `doc/language.md:1205-1216`):

```
var good: float = 3        # fine: the literal becomes 3.0
var i = 3
var bad: float = i         # Error: type mismatch: got: int64 but wanted: float64
```

Asimetri yang sama berjalan ke arah sebaliknya: `var n: int = 3.0` ditolak dengan `type mismatch: got: float64 but
wanted: int64`. Literal menyesuaikan diri dengan tipe yang kamu minta; nilai tidak.

Pembagian mengikuti dua keluarga itu. `/` selalu menghasilkan float, bahkan ketika kedua operand-nya integer,
sedangkan `div` dan `mod` tetap di tipe integer:

```
echo 7 div 2      # 3
echo 7 mod 2      # 1
echo 7 / 2        # 3.5
```

`div` memotong ke arah nol, jadi `-7 div 2` adalah `-3`, bukan `-4`. `mod` mengikuti tanda dividend:
`-7 mod 3` adalah `-1`. Tidak ada operator itu yang bisa dipertukarkan dengan `/`, dan menulis `7 / 2` ketika
maksudmu `3` adalah cara diam-diam untuk berakhir mengajarkan bab berikutnya dengan float.

## Konversi eksplisit

Konversi ditulis sebagai pemanggilan nama tipe (`doc/language.md:2253-2262`):

```
echo int(3.9)      # 3
echo int(-3.9)     # -3
echo float(3)      # 3.0
```

Float ke integer dipotong ke arah nol — `int(-3.9)` adalah `-3`, bukan `-4` — jadi pembulatan adalah keputusanmu, bukan
keputusan konversinya. Konversi juga cara kamu melakukan narrowing, dan narrowing tidak memeriksa apa pun. `int8(200)`
ter-compile dan mencetak `-56`, dan begitu pula `int8(v)` untuk `var v = 200` saat runtime (`probes/ch04/p04l_conv`).
Language guide menyatakan konversi yang gagal melempar exception (`doc/language.md:2255-2258`), dan di 6.0.0 itu
tidak terjadi untuk narrowing signed. Target unsigned tidak diperiksa secara sengaja, demi interoperabilitas dengan C
(`doc/language.md:2274-2277`). Test suite compiler sendiri mengharapkan wrap signed itu
(`tests/nimony/errmsgs/tconvsignchange.nim:84-88`, dengan komentar di baris 85). Kalau nilainya mungkin tidak muat,
uji dulu sebelum kamu mengonversinya.

Jangan meraih `toInt` atau `toFloat` di sini. `doc/language.md:2261-2262` menyebutnya idiom Nim, tetapi di 6.0.0
keduanya hanya ada untuk `Rational[T]` (`lib/std/rationals.nim:137,141`), bukan untuk `float` atau `int` — `3.7.toInt`
gagal dengan `undeclared field: 'toInt' for type float64`. Bentuk konversi yang ada.

## Boolean dan karakter

`bool` menampung `true` dan `false` dan lebarnya satu byte (`doc/language.md:164-187`). Nilai ordinal-nya tetap:
`ord(false)` adalah `0` dan `ord(true)` adalah `1`, dan operator biasa `not`, `and`, `or`, `xor` serta perbandingan
didefinisikan padanya. `and` dan `or` melakukan short-circuit (`doc/language.md:176-184`), itulah sebabnya
`p != nil and p.next != nil` aman ditulis untuk parameter, loop, dan local. `var p: nil Node = nil` di level modul
berbeda: prover 6.0.0 menolak tes yang sama dengan `cannot analyze expression is not nil: p`
(`src/nimony/contracts.nim:293`). Simpan pengecekan seperti itu di dalam routine.

`char` juga satu byte, dan byte itu adalah *bagian* dari karakter UTF-8, bukan karakter
(`doc/language.md:190-193`). Apa pun di luar ASCII tidak akan muat di satu `char`. Menulis literal karakter non-ASCII
adalah lexer error: `'é'` berhenti dengan `missing closing ' for character literal` (`src/nifler2/nimlexer.nim:858`).
Dua fungsi yang kamu butuhkan adalah `ord`, yang mengubah `char` menjadi nilai numeriknya, dan `chr`, yang mengubah
angka di `0..255` kembali menjadi `char` (`lib/std/system.nim:263`):

```
echo ord('a')     # 97
echo chr(97)      # a
echo 'a' < 'b'    # true
```

Perbandingan bekerja karena `char` itu ordinal: `'a' < 'b'` benar untuk alasan yang sama dengan `97 < 98`.

## Range

Range adalah tipe yang batasnya menjadi bagian dari tipe: `range[0..9]` bukan `int` yang kebetulan kecil, melainkan
tipe yang nilainya adalah sepuluh integer dari `0` sampai `9`. Kamu mendeklarasikannya dengan nama dan memakainya
seperti tipe lain:

```
type Digit = range[0..9]
var five: Digit = 5
echo ord(five)     # 5
```

Compiler menegakkan batas itu, dan melakukannya dengan bukti, bukan dengan pengecekan runtime. Literal di luar range
ditolak di deklarasinya dengan `Error: value out of range: 10 notin 0..9` (`src/nimony/contracts_fir.nim:2879`).
Nilai bertipe lain harus dibuktikan berada di dalam batas sebelum konversinya diterima:

```
var step = 10
var d: Digit = Digit(step)
# Error: cannot prove 'step' is in range 0..9   (src/nimony/contracts_fir.nim:2781)
```

Bungkus konversinya dengan guard dan ia ter-compile — prover menerima pengecekan yang bisa ia lihat:

```
if step >= 0 and step <= 9:
  d = Digit(step)
```

Bab 7 memakai range di loop; di sini poinnya hanya bahwa range memindahkan fakta yang tadinya kamu uji saat runtime
ke dalam tipe, dan compiler tidak akan membiarkanmu melewati pembuktiannya.

## Nim 2 delta: overflow wrap

> **Yang dilakukan Nim 2.** Overflow signed melempar `OverflowDefect` ketika pengecekan overflow aktif. Pengecekan itu
> aktif di build debug maupun `-d:release`, dan hanya `-d:danger` yang membuat nilainya wrap, jadi source yang sama
> bisa berperilaku dua cara tergantung saklar itu. Cara standar untuk menyelamatkannya adalah menangkap defect itu atau
> mematikan `overflowChecks`.
>
> **Yang dilakukan Nimony.** Overflow signed selalu wrap, dan backend C dikompilasi dengan `-fwrapv` supaya tidak ada
> bagian hilir yang boleh menganggap sebaliknya (`doc/differences.md:26`, `doc/language.md:77-89`). Cara eksplisit
> untuk menyadari overflow adalah `{.keepOverflowFlag.}` dengan `overflowFlag()`; expression konstanta yang overflow
> adalah compile error.
>
> **Apa yang rusak kalau kebiasaannya dipertahankan.** `try`/`except OverflowDefect` di sekitar aritmetika tidak lagi
> ter-compile di 6.0.0 (`undeclared identifier: OverflowDefect`), jadi kebiasaan itu gagal saat build, bukan saat
> runtime. Wrap-nya sendiri tetap diam: kode yang harus menyadari overflow wajib memakai `{.keepOverflowFlag.}`. Dan
> aritmetika yang ditulis dengan asumsi build debug akan melempar kini hanyalah aritmetika yang wrap.

## Sample

- `samples/04-numbers-types-conversion/numbers.nim` — satu program yang mencetak lebar `int`, membuat nilai signed dan
  unsigned wrap di batasnya, membaca overflow flag, membagi dengan `div`, `mod` dan `/`, mengonversi ke kedua arah
  termasuk narrowing yang wrap, memakai `bool` dan `char`, dan memakai tipe `range`. Dibuktikan oleh
  `tools/verify-samples.sh` di bawah `nimony c -r`. Ia satu-satunya sample yang dikecualikan dari `nimony n -r`:
  backend native berhenti dengan assertion arkham pada expression overflow (`emitValue(fused) expr ovf`), jadi klaim
  buku untuk sample ini dibuat di bawah backend C.

  Output yang diharapkan, berurutan — verifier memeriksa compile, run dan exit code, bukan stdout, jadi daftar ini
  adalah pemeriksaannya:

  ```
  8
  -128
  127
  -128
  0
  -9223372036854775808
  true
  3
  1
  3.5
  3
  -3
  3.0
  -56
  1
  1
  97
  a
  true
  5
  5
  ```

  Baris pertama adalah `sizeof(int)` pada host 64-bit ini. Build 32-bit akan mencetak `4`; edisi ini tidak membuat
  build untuk target 32-bit, jadi nilai itu belum diverifikasi.

## Cek

1. Cetak `sizeof(int)`, `low(int8)` dan `high(int8)`. Harapan: `8`, `-128`, `127` di host ini; angka pertama berubah
   mengikuti target, dua lainnya tidak pernah berubah.
2. Atur `var edge: int8 = 127` lalu tambahkan `1'i8`. Harapan: ter-compile dan mencetak `-128`. Lalu tulis penjumlahan
   yang sama sebagai `const`. Harapan: `expression overflow at compile time: 127'i8 + 1'i8`.
3. Cetak `7 div 2`, `7 mod 2` dan `7 / 2`. Harapan: `3`, `1`, `3.5`. Ubah angka pertama menjadi `-7`. Harapan:
   `-3`, `-1`, `-3.5`.
4. Deklarasikan `var i = 3` lalu `var f: float = i`. Harapan: `type mismatch: got: int64 but wanted: float64`. Ganti
   `i` dengan literal `3`. Harapan: ter-compile dan mencetak `3.0`.
5. Deklarasikan `type Digit = range[0..9]` dan beri nilai literal `10`. Harapan: `value out of range: 10 notin 0..9`.
   Berikan `var` yang berisi `10` lewat `Digit(...)`. Harapan: `cannot prove 'step' is in range 0..9`. Bungkus konversi
   dengan `if step >= 0 and step <= 9:` lalu build lagi — harapan, ia ter-compile.
6. Konversi `200` ke `int8` lalu cetak. Harapan: `-56`. Konversi `-3.9` ke `int`. Harapan: `-3`, karena konversi
   memotong ke arah nol, bukan membulatkan.
7. Tulis `echo 1 div 0`. Harapan: compile error, `division by zero: '0' is 0`. Lalu tulis `const Z = 1 div 0`.
   Harapan: `expression overflow at compile time: 1 / 0`.
