---
chapter: 22
title: The C Boundary
job: Bind a C function, map its types, and cross the `cstring` boundary deliberately.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: [samples/22-cinterop/cinterop.nim]
glossary_added: [importc, exportc, cdecl, header, dynlib, cstring array]
---

# Batas C

## Untuk apa bab ini

Setiap routine di buku ini sampai titik ini ditulis dalam Nimony dan diperiksa Nimony. Fungsi C berbeda: compiler
hanya melihat signature yang kamu tulis dan tidak melihat body sama sekali, jadi tidak ada apa pun di dalamnya yang
diverifikasi. Bab ini soal mendeklarasikan signature itu dengan jujur, memetakan tipe supaya sisi C membaca
apa yang kamu maksud, dan menyeberangi batas string tanpa berpura-pura dua model string itu sama.

Aturan yang menata bab ini lugas: di deklarasi `importc`, tipe itu janji, bukan pemeriksaan. Semua yang salah
di batas ini salah karena janjinya salah — `long` yang dideklarasikan `int`, pointer yang dideklarasikan non-null
padahal C membiarkannya null, callback yang daftar parameternya beda satu `const`.

## Mendeklarasikan fungsi C

`{.importc.}` menamai simbol C dan `header` menamai berkas yang harus di-include oleh C yang dihasilkan
(`src/nimony/sempragmas.nim:361-378` menerima pasangan itu). Deklarasi lengkap terkecil adalah routine libc:

```nim
import std / [syncio]

proc strlen(s: cstring): int {.importc, header: "<string.h>".}
echo strlen(cstring"hello")
```

Itu mencetak `5`. Namanya diambil dari identifier Nimony kecuali pragma membawa string, dan header bukan yang
memunculkan simbolnya: Nimony menulis sendiri prototipe dari deklarasi kamu, dan tanpa header ia memancarkan
prototipe dengan nama yang di-mangle, `strlen_0_<hash>(...) __asm__(NIM_ASM_PREFIX "strlen")`, dan linker
menyelesaikan label itu ke simbol libc. Yang ditambahkan
`header` adalah deklarasi aslinya. `major` adalah buktinya — di bawah `nimony c` ia mencetak `0` dengan
`<sys/types.h>` di pragma. Tanpa header, `nimony c` gagal saat link dengan `_major` yang tidak terdefinisi, karena
`major` adalah macro di header tersebut dan simbol dengan nama itu tidak ada. Di bawah `nimony n`,
build berhasil dengan atau tanpa header, dan program mati saat mulai dengan `Symbol not found: _major`, jadi contoh ini bukti untuk backend `c`. Sebut header kapan
pun sisi C punya header.

`dynlib` memuat library alih-alih menautkannya di bawah `nimony c`, dan string-nya adalah nama platform, bukan nama portabel. Di bawah
`nimony c`, `dynlib: "libm.so.6"` gagal di mesin ini dengan `could not load: libm.so.6`; di bawah `nimony n` string itu tidak dipakai di mesin ini: nama library yang tidak ada, `libdoesnotexist_zz.so`, juga
mencetak `1.0`, karena backend native menautkan `cos` dari library sistem alih-alih memuat yang disebut. `dynlib: "libm.dylib"` mencetak `1.0` di kedua backend.
Kalau kodenya harus jalan di lebih dari satu sistem, string itu pilihan build, bukan konstanta untuk disalin.

Routine C variadik memakai `{.varargs.}`, dan argumen setelah yang tetap dikirim apa adanya:

```nim
proc printf(fmt: cstring): cint {.importc, header: "<stdio.h>", varargs.}
discard printf(cstring"%s %d\n", cstring"hi", 42)
```

Satu detail di baris itu bukan trik `printf`: literal setelah `cstring` adalah *generalized string literal*, dan
lexer membacanya mentah (`src/nifler2/nimlexer.nim:1060-1064`), jadi `\n` tetap dua karakter. Output panggilan itu
adalah `hi 42\n` dalam satu baris, backslash ikut tercetak. Baris C ditulis lewat stdio C, bukan lewat `echo`, dan
kedua output itu tidak berurutan satu sama lain. Lewat pipe, baris C datang terakhir di `nimony c -r` (`before`, `after`, lalu `hi 42`), dan di `nimony n -r` ia tidak muncul sama sekali. Jangan mengandalkan urutannya di sebuah sample, dan jangan mengandalkan baris C di `nimony n`.

Probe itu berjalan di macOS arm64. Di sana `nimony n -r` kehilangan baris C bahkan saat program kembali dari `main`. Di Linux x86_64, `nimony n -r` tidak bisa mengikat `printf` tanpa `-d:useLibc`: build berhenti dengan `printf is an external symbol, which a static executable cannot bind`. Dengan `-d:useLibc`, baris C datang terakhir di kedua backend saat program kembali dari `main`. Program yang berakhir dengan `quit` kehilangan baris C di kedua backend, di kedua platform, dengan nimony 6.0.0. Issue nim-lang/nimony#3803 melacak ini.

Callable yang di C berupa macro bisa dideklarasikan sebagai routine, dan header-nya yang membuat itu jalan:
compiler C mengembangkan namanya sebelum sempat meminta simbol, itulah sebabnya `major` mengembalikan `0` (di bawah `nimony c`) ketika
pragma menyebut `<sys/types.h>`. Macro yang bukan panggilan fungsi — expression seperti `sizeof`, `offsetof`,
sebuah konstanta — perkara lain: `{.importc: "sizeof(struct stat)".}` dengan header ditolak compiler C sebagai
`called object type 'unsigned long' is not a function or function pointer`, dan tanpa header link gagal pada simbol
`sizeof(struct stat)`.

## Tipe yang dibutuhkan sebuah signature

Alias selebar C datang bersama `system` (`lib/std/system.nim` meng-include `system/ctypes`), jadi tidak perlu import:
`cint` adalah `int32` (`lib/std/system/ctypes.nim:40`), `cdouble` adalah `float64` (`:48`), `csize_t` adalah `uint`
(`:42`), dan `clong` mengikuti platform (`int` di mesin ini, `:28`; `int32` di Windows, `:22`). `sizeof` menjawab dalam byte
di pin, dan empat nilai yang penting di sini adalah `4` untuk `cint`, `8` untuk `cdouble`, `8` untuk `pointer`,
dan `8` untuk `csize_t`.

Alias-alias itulah inti aturan pertama bab ini. `cint` bukan `int`, dan nilai yang sudah bertipe harus
dikonversi: `csize_t(sizeof(cint))` ditulis eksplisit karena `sizeof` mengembalikan `int` (`int64` di sini), dan melewatkannya
telanjang adalah type mismatch (`expected: uint64 but got: int64`). Literal telanjang seperti `3` di bawah
berkonversi sendiri.

```nim
proc memset(p: pointer, c: cint, n: csize_t): pointer {.importc, header: "<string.h>".}
var buf: array[4, char]
discard memset(addr buf[0], cint(ord('x')), 3)
```

`buf` lalu berisi `xxx`, dan `buf[3]` masih `'\0'` — array `char` adalah buffer C, dan alamatnya yang diminta C.

Struct C dipetakan sebagai object `{.importc.}` yang field-nya kamu daftar berurutan, dan nama tipenya nama C-nya:

```nim
type
  DivT {.importc: "div_t", header: "<stdlib.h>", nodecl.} = object
    quot: cint
    rem: cint

proc cdiv(a, b: cint): DivT {.importc: "div", header: "<stdlib.h>".}
let d = cdiv(7, 2)
```

`d.quot` dan `d.rem` mencetak `3` dan `1`: struct kecil kembali by value dan dibaca field demi field. Pemetaan
yang sama berlaku untuk parameter output — `stat` POSIX yang dideklarasikan dengan `out Stat` mengisi object `Stat` dan mengembalikan `0` di bawah `nimony c`, dan C yang
dihasilkan memanggil `stat("<source>.nim", (&st_...))` yang asli. `out Stat` adalah pointer yang sama dengan aturan
inisialisasi dari Bab 8 menempel padanya: deklarasi yang manualnya sendiri tunjukkan (`doc/language.md:3004`) adalah
yang dipakai probe.

`sizeof` pada tipe seperti itu bertanya ke C, bukan ke Nimony: object `{.importc: "struct stat".}` yang hanya
mendeklarasikan satu field tetap melaporkan `144`, karena emitter C menulis `sizeof(struct stat)`
(`src/lengc/genexprs.nim:633-639`). Daftar field itu untuk membaca field, bukan untuk memberi tahu compiler
seberapa besar object C-nya.

Itu berlaku di bawah `nimony c` saja. Di bawah `nimony n` tidak ada compiler C untuk ditanya: `sizeof` melaporkan
field yang dideklarasikan (`8` di sini), dan object parsial yang diberikan ke `stat` atau `gettimeofday` ditulis
melewati ujungnya. Di probe `stat`, path yang salah memberi `-1`, dan path yang benar mati karena sinyal sebelum mencetak apa pun: exit `138` (SIGBUS) atau `139` (SIGSEGV), dan binary yang sama memberi salah
satunya tergantung direktori tempat ia dijalankan. Probe `gettimeofday` dengan object satu-field yang sama mati dengan exit `139`
di satu layout dan keluar `0` di layout lain, jadi hasilnya bergantung pada frame. Layout lengkap belum diuji sebagai
perbaikan; simpan struct C yang kamu berikan ke C di backend `c` kecuali sudah kamu periksa.

## String di batas

`string` Nimony membawa panjang dan boleh berisi byte apa pun; `char*` C berhenti di byte nol pertama. Pin
memberimu tiga jalan menyeberang, dan ketiganya tidak bisa saling menggantikan.

`cstring"..."` adalah literal, mentah seperti dijelaskan di atas. `toCString(s)` mengambil
`var string` dan mengembalikan pointer ke byte string itu sendiri, jadi pandangannya bisa ditulis dan string-nya
tidak disalin:

```nim
var greeting = "hello"
let asC = toCString(greeting)
echo $asC
asC[0] = 'H'
echo greeting
```

Itu mencetak `hello` lalu `Hello`. `let` tidak bisa dikirim: `toCString` pada `let` adalah
`cannot pass s to var/out T parameter`, dan `cstring(x)` pada apa pun selain literal ditolak dengan pesan
``Only string literals and const strings can be converted to cstring. Use `toCString` for safe conversion.``
(`src/nimony/sem.nim:1017`).

`fromCString(c)` menyalin arah sebaliknya. `$c` juga menyalin, dan di pin ia tidak butuh import: program tanpa baris
import sama sekali meng-compile `let s = $c`. `echo c` pada variabel `cstring` mencetak teksnya (probe `c22-cstring-echo-var`),
jadi `cstring` tidak butuh `$` untuk dicetak. `borrowCStringUnsafe` tidak dideklarasikan di pin (`undeclared
identifier`); pakai `fromCString` untuk menyalin.

Dua model itu berbeda pendapat di byte nol pertama, dan perselisihannya diam:

```nim
var withNul = "a\0b"
echo withNul.len, " ", strlen(toCString(withNul))
```

`3 1`. String Nimony punya tiga byte; C menghitung satu. Tidak ada yang memperingatkan, karena tidak ada di
kedua sisi yang boleh melihat melewati terminator.

## Pointer null punya tipenya sendiri

Di pin `ptr`, `pointer` dan `cstring` tidak bisa nil kecuali tipenya bilang begitu, dan fungsi C justru tempat
paling mungkin tipenya salah. `getenv` mengembalikan pointer null untuk nama yang tidak di-set, jadi tipe
kembaliannya harus `nil cstring`:

```nim
proc getenv(name: cstring): nil cstring {.importc, header: "<stdlib.h>".}
let missing = getenv(cstring"BOOK22_NOPE")
echo isNil(missing)
```

Itu mencetak `true`, dan `getenv(cstring"PATH")` memberi nilai yang `isNil`-nya `false`. Mendeklarasikan routine
yang sama dengan kembalian `cstring` biasa juga ter-compile, dan `isNil` atas jawabannya tetap mencetak `true` —
compiler percaya janjinya dan tidak menyisipkan pemeriksaan, karena kembalian C tidak bisa diperiksa. Tipe itu
satu-satunya penjaga yang ada.

Hal yang sama berlaku di arah masuk. Parameter yang boleh dibiarkan null oleh C mengambil `nil pointer` atau
`nil cstring`, dan `nil` yang diberikan ke `pointer` atau `cstring` adalah `expected non-nil value`
(`src/nimony/contracts.nim:280`; `var p: pointer = nil` dan `var c: cstring = nil` sama-sama memberikannya). Dengan `nil pointer` di signature, `gettimeofday(addr tv, nil)` jalan di bawah `nimony c` dan
mencetak `true` untuk timestamp yang wajar. Di bawah `nimony n`, object satu-field yang sama adalah struct parsial
dari catatan di atas, jadi jangan anggap contoh ini hasil backend native.

Array string C butuh elemen `nil cstring`, karena terminator null array itu adalah pointer null:

```nim
var slots: array[2, nil cstring]
slots[0] = cstring"one"
slots[1] = nil
let first: nil cstring = slots[0]
if first != nil:
  echo strlen(first)
```

Keributannya mulai dari deklarasi. `var slots: array[2, cstring]` ditolak sebelum apa pun di-assign:
`'slots' is of type 'array[0..1, cstring not nil]', which has no default value (it contains a not-nil pointer)`
(`src/nimony/contracts_fir.nim:6858`). Dengan elemen `nil cstring` array-nya ada, dan pemeriksaannya berperilaku
sesuai tipenya: `slots[0] != nil` di tempat adalah `true`, dan `isNil(slots[1])` pada slot `nil` adalah `true`
(probe `c22-slot-check`). Menyalin ke `first` tetap menamai nilainya sekali, tapi tidak lagi dibutuhkan agar pemeriksaan
ter-compile.

## Memanggil balik, dan satu hal yang C periksa

`{.exportc.}` memberi routine Nimony nama C, dan `{.compile.}` menambahkan berkas C ke build, diselesaikan relatif
terhadap berkas sumber:

```nim
{.compile: "helper2.c".}
proc book_cb(x: cint): cint {.exportc: "book_cb", cdecl.} = cint(x + 1)
proc helper_call(x: cint): cint {.importc, header: "helper2.h".}
```

Dengan `helper2.c` mendeklarasikan `book_cb` dan memanggilnya, `helper_call(41)` mencetak `42` di `nimony c -r`. Program yang sama di `nimony n -r` berhenti saat emisi object (`nifasm --emit-obj`) dengan `nifasm: --emit-obj does not yet support thread-local variables`, exit 1, jadi `{.compile.}` adalah jalur backend C di pin ini. Routine `exportc` biasa tanpa `{.compile.}` jalan di kedua backend. Simbolnya benar-
benar ada: `nm` pada binary menunjukkan `_book_add` untuk probe `exportc` biasa, dengan underscore yang
ditambahkan toolchain C platform ini. `{.cdecl.}` mendarat di C yang dihasilkan sebagai `N_CDECL(int, book_add)(...)`,
dan di platform ini macro-nya mengembang jadi `rettype name` biasa (`src/lengc/cprelude.nim:250`), karena konvensi
default-nya memang C.

Satu-satunya tempat compiler C benar-benar memeriksa kamu adalah prototipe callback, dan ia lebih ketat dari sisi
Nimony. `qsort` meminta `int (*)(const void *, const void *)`; pin memancarkan proc Nimony `{.cdecl.}` dengan
parameter `pointer` sebagai `int (void *, void *)` — tanpa `const` — dan clang menolak prototipe itu dengan `incompatible function pointer types` (probe `c22-qsort-direct`). Mendeklarasikan parameternya `pointer` lalu mengirim `cast[pointer](cmp)`
ter-compile dan mengurutkan `3 1 2` jadi `123`. Cast itu bukan kosmetik: itu sistem tipe C yang diberi tahu bahwa
dua signature cukup dekat, janji yang sama dengan yang dipakai seluruh batas ini.

## Yang tidak diperiksa batas ini

Tidak ada apa pun tentang routine `importc` yang dianalisis. Body-nya diperlakukan eksternal, jadi effect tag-nya
apa pun yang kamu tulis dan signature-nya tidak dibandingkan dengan header C:
`src/nimony/contracts_fir.nim:7040-7049` menandai proc extern (`isExternProc`), dan `:7107` melewati penelusuran body
untuk proc itu. `cint` yang salah di tempat C punya `long` ter-compile di kedua sisi dan membaca byte yang salah.
Pemanggilan dengan tiga argumen ke proc `importc` berparameter dua ditolak Nimony dengan error `too many arguments`,
jadi sisi C tidak pernah tercapai.

Global C adalah binding, bukan salinan: `var errno {.importc, header: "<errno.h>".}: cint` membaca `7` setelah
ditulis, dan setelah `open` pada berkas yang tidak ada mengembalikan `-1`, variabel yang sama membaca `2` — `errno`
yang asli (`src/nimony/contracts_fir.nim:6828-6832`). Itu di bawah `nimony c`. Di bawah `nimony n` program yang sama
membaca `7` setelah `open` gagal: penyebabnya belum ditelusuri di sumber. Mendeklarasikannya `cint` benar di sini; mendeklarasikan `long`
C sebagai `cint` akan ter-compile dan membaca separuh nilai.

Itulah metode seluruh bab: baca prototipe C, tulis tipe Nimony yang cocok persis, dan perlakukan setiap
penyimpangan sebagai bug yang kamu temukan saat jalan, bukan saat compile.

## Nim 2 delta

*Apa yang Nim 2 lakukan:* `cstring(x)` mengonversi `var string` langsung, `allocCStringArray` membangun array
argumen, dan `ptr`/`pointer`/`cstring` nullable kecuali dinyatakan lain.
*Apa yang Nimony lakukan:* hanya literal string atau const string yang berkonversi ke `cstring`; `var string` lewat
`toCString`, dan `let` tidak bisa sama sekali. `$` untuk `cstring` tidak butuh import di pin. Tidak ada
`allocCStringArray`: bangun array sendiri sebagai `array[N, nil cstring]`. Nullability terbalik — tipe telanjang
non-null dan tipe nullable ditulis `nil cstring`.
*Apa yang rusak kalau kamu bawa kebiasaannya:* `cstring(someVar)` adalah error konversi yang dikutip di atas,
`allocCStringArray` dan `borrowCStringUnsafe` adalah `undeclared identifier`, dan `getenv` yang dideklarasikan
mengembalikan `cstring` ter-compile sambil menjanjikan sesuatu yang tidak ditepati fungsi C-nya.

## Samples

`samples/22-cinterop/cinterop.nim`, dijalankan di pin 6.0.0. `nimony n -r` mencetak output yang sama:

```
nimony c -r samples/22-cinterop/cinterop.nim
```

Output yang diharapkan, yang dicetak verifier sample secara penuh:

```
5
hello
4 3
3 1
xxx true
4 8
true
Hello
3 1
3
true
```

Baris demi baris: panjang `hello` lewat `strlen` (`5`); byte yang sama sebagai string Nimony (`hello`); literal
`cstring` mentah dan literal Nimony yang di-escape berdampingan (`4 3`); struct C yang kembali by value (`3 1`);
buffer yang diisi C (`xxx`, dengan byte keempat masih nol, `true`); `sizeof` dari `cint` dan dari struct importc
(`4 8`); jawaban `getenv` yang null (`true`); pandangan yang bisa ditulis mengubah string (`Hello`); string
Nimony dengan nol di dalamnya melawan hitungan C (`3 1`); elemen array yang diperiksa (`3`); dan slot null
(`true`).

## Cek

1. Deklarasikan `strlen` dengan `header` dan panggil pada `cstring"abcdef"`. Harapan: `6`.
2. Panggil `strlen` pada `string` `let` Nimony tanpa konversi. Harapan: type mismatch yang menyebut `string` dan
   `cstring`.
3. Panggil `toCString` pada `let`. Harapan: `cannot pass … to var/out T parameter`.
4. Tulis `cstring"a\nb"` dan `"a\nb"` lalu cetak kedua panjangnya. Harapan: `4` dan `3`.
5. Deklarasikan `getenv` mengembalikan `cstring` biasa, lalu panggil dengan nama yang kamu tahu tidak di-set dan
   cetak `isNil`. Harapan: `true`, tanpa keluhan compiler — pelajarannya, deklarasi tidak bisa membuatnya
   non-null.
6. Deklarasikan `memset` dan isi tiga byte dari `array[4, char]` dengan `'x'`. Harapan: `xxx` dan byte keempat
   nol.
7. Taruh proc `{.exportc.}` di program kamu dan cari namanya dengan `nm`. Harapan: simbolnya ada.
