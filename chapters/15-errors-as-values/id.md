---
chapter: 15
title: Errors as Values
job: Report failure with `ErrorCode`, `{.raises.}` and `except ErrorCode`, and explain why there is no exception object to catch.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: [samples/15-errors-as-values/errors.nim, samples/15-errors-as-values/result.nim]
glossary_added: [ErrorCode, raises pragma, except arm, canraise, ref exception]
---

# Error sebagai Nilai

## Untuk apa bab ini

Bab 8 memberimu routine yang selalu mengembalikan apa yang signature-nya janjikan. Bab ini soal
routine yang tidak bisa begitu: yang pemanggilnya harus diberi tahu bahwa pekerjaannya tidak jadi. Nimony punya
tepat dua cara mengatakan itu, sebuah nilai enum dan sebuah objek `ref`, dan yang polos tidak membawa data sama
sekali. Mencari ke mana payload-nya pergi adalah sebagian besar isi bab ini.

Bentuk yang dibangun bahasa ini begini: sebuah routine **mengembalikan** `ErrorCode` ketika kegagalan itu biasa
dan pemanggil diharapkan memutuskan, dan **melempar** `ErrorCode` ketika kegagalan harus menginterupsi seluruh
rantai panggilan. Keduanya enum yang sama. Yang tidak dimiliki Nimony adalah objek exception Nim 2, jadi `except`
tidak punya `.msg` untuk dibaca dan tidak ada stack trace untuk dibongkar.

## Kegagalan yang dicek pemanggil

`ErrorCode` adalah enum biasa, dideklarasikan di `lib/std/errorcodes/errorcodes.nim:4` dalam berkas yang dibuat
oleh `tools/gen_errorcodes.nim`. Di pin ini ia punya 63 anggota (`ord(high(ErrorCode))` adalah 62), dari
`Success` di ordinal `0` sampai `OverflowError`, `Failure`, `BugError`, `IndexError`, `SyntaxError`, `IOError`,
`KeyError`, `ValueError` dan sisanya. `sizeof(ErrorCode)` adalah 1.

Karena ia enum dan tidak ada yang lain, routine bisa langsung mengembalikannya:

```nim
proc classify(ch: char): ErrorCode =
  if ch < '0' or ch > '9': return SyntaxError
  Success
```

Pemanggil membandingkan:

```nim
let code = classify('x')
if code == Success:
  echo "fine"
else:
  echo "rejected with ", code
```

Tiga detail layak kamu ketahui sebelum bagian melempar.

`Success` berordinal `0` tapi bukan `bool`. `if code:` ditolak dengan ``Error: expected `bool` but got: ErrorCode``,
jadi perbandingan adalah satu-satunya cara mengujinya — bagus, karena `== Success` mengatakan maksudnya.

`$` didefinisikan untuk enum, jadi `echo code` mencetak nama anggotanya (`SyntaxError`), dan `ord code` memberi
angkanya (`ord(SyntaxError)` adalah 7). Nama itu adalah seluruh diagnostiknya. Tidak ada string pesan yang
melekat pada sebuah code, tidak ada yang bisa ditambahi konteks, dan tidak ada tempat untuk posisi sumber.

Dan code yang dikembalikan tidak bisa terbuang secara tidak sengaja: pemanggilan biasa di posisi statement ditolak
dengan ``Error: expression of type `ErrorCode` must be discarded``. Kalau memang ingin mengabaikannya, tandai
routine-nya `{.discardable.}`; kalau tidak, compiler sudah memaksamu memutuskan, dan itulah gunanya mengembalikan
code.

## Kegagalan yang menginterupsi

Mengembalikan code hanya berhasil selama setiap pemanggil ingat mengeceknya. Begitu sebuah kegagalan harus naik
melewati routine yang tidak bisa berbuat apa-apa berguna terhadapnya, bahasa membutuhkan mekanisme lain, dan itu
adalah `raise`:

```nim
proc digitValue(ch: char): int {.raises.} =
  if ch < '0' or ch > '9': raise SyntaxError
  result = ord(ch) - ord('0')
```

Pragma-nya bukan hiasan. Default Nimony untuk sebuah routine adalah *non-raising*, kebalikan dari Nim 2
(`doc/porting.md:116`), dan compiler menegakkannya ke dua arah:

- `raise` di routine tanpa pragma ditolak, ``Error: `raise` only allowed within a routine with `raises` pragma``
  (`src/nimony/sem.nim:4390`). `raise` di luar routine mana pun ditolak dengan pesan yang lebih pendek,
  ``Error: `raise` only allowed within a routine`` (`src/nimony/sem.nim:4387`); tidak ada raise di level modul.
- Memanggil routine `{.raises.}` tanpa `try` ditolak, ``Error: cannot call a routine marked as `.raises` outside of a `try`..`except` block``
  (`src/nimony/derefs.nim:1130`).

Aturan kedua mengejutkan orang dalam satu kasus tertentu: ia soal signature, bukan body. Routine `{.raises.}` yang
mustahil gagal tetap harus dipanggil di dalam `try`, karena pemanggil dikompilasi terhadap deklarasinya.
`proc f() {.raises.} = echo "x"` yang dipanggil sebagai `f()` ditolak karena alasan itu.

`{.raises.}` adalah singkatan dari `{.raises: ErrorCode.}` (`doc/language.md:4584-4586`), dan menuliskannya
panjang tidak mengubah apa pun. `{.raises: [].}` diterima dan artinya sama dengan default.

## Menangkap

```nim
try:
  echo digitValue('4')
  echo digitValue('z')
except ErrorCode as e:
  echo "caught ", e
```

`e` adalah code, bukan objek. `e` mencetak `SyntaxError`, `ord e` adalah `7`, dan `e == SyntaxError` adalah `true`.
Yang tidak ada adalah `e.msg`: menulisnya ditolak dengan ``Error: undeclared field: 'msg' for type ErrorCode``.
Pembaca yang mem-port kode Nim 2 akan menjangkaunya karena kebiasaan; perbaikannya, informasi itu tidak pernah
disimpan, jadi ia harus dibangun di titik lemparan atau di titik tangkap.

Arm-nya adalah filter tipe, dicoba berurutan (`doc/language.md:4598-4601`). Dua bentuk mengikuti dari itu.

Pertama, `except` mencocokkan tipe, bukan nilai. `except IOError:` terlihat wajar dan ditolak dengan pesan yang
menyatakan aturannya lebih baik daripada manual (`src/nimony/sem.nim:2793`):

```
Error: `IOError` is an `ErrorCode` value, not a type; write `except ErrorCode as e:` and test `e == IOError`
```

Pengujiannya ditaruh di dalam arm, dan `case` atas `ErrorCode` butuh `else`, karena enum-nya punya 63 anggota dan
tidak semuanya menarik:

```nim
try:
  f()
except ErrorCode as e:
  case e
  of KeyError: echo "key"
  of Failure: echo "general failure"
  else: echo "other ", e
```

Tanpa `else`, `case`-nya ditolak: ``not all cases are covered; missing: {Success, OverflowError, ...}``.

Kedua, `except:` tanpa tipe menangkap segalanya, apa pun keluarga yang melempar, jadi ia berfungsi sebagai arm
terakhir dari rantai mana pun. Exception `ref` yang tidak cocok dengan arm `ErrorCode` jatuh ke situ: arm polos itu
mencetak `catch-all`. Arm dicoba dari atas, jadi catch-all yang ditaruh di depan menutupi semua yang di bawahnya.

Ikat sekali. Satu arm `except ErrorCode as e` dengan `case` di dalamnya adalah bentuk yang aman, dan alasannya
bukan gaya. Di pin ini dua arm `except ErrorCode as` dalam satu rantai tidak aman saat binding kedua dibaca:
program lolos pemeriksaan tipe, dan build berhenti di back end dengan `[Bug] could not find symbol: e2.0`, exit 1.
Rantai yang sama dengan arm `ref` ditambahkan (`except ParseError as p:`) bisa di-build, dan binding kedua bisa
dibaca. Itu punya sebab di lowering, bukan keberuntungan. Rantai yang memuat arm `ref` di-lower oleh
`emitDispatcher` (`src/nimony/derefs.nim:1739`, dipanggil dari `:1924`), yang melipat seluruh rantai menjadi satu
handler sintetis. Pembacaan itu berasal dari sumber, dan output build mengonfirmasinya: hanya rantai dengan arm `ref` yang membawa
temporary dispatcher `err.1`. Tetap saja, ini bukan bentuk untuk dirancang di sekitarnya. Dispatch-nya terjadi di dalam satu arm.

### `finally` dan `defer`

`finally` jalan di kedua jalur, dan ia jalan sebelum error keluar dari routine:

```nim
proc guarded(): int =
  try:
    result = digitValue('q')
  except ErrorCode as e:
    echo "handled ", e
    result = -1
  finally:
    echo "finally ran"
```

Outputnya `handled SyntaxError`, lalu `finally ran`, lalu `-1`. `defer: cleanup()` dikompilasi menjadi `finally`
luar yang sama. Ia juga jalan saat error tidak ditangkap di dalam routine: cleanup tercetak sebelum arm `except`
milik pemanggil (`doc/language.md:4671-4695`).

`try` yang hanya punya `finally` dan tanpa `except` **tidak** memenuhi aturan pemanggilan raising. Pengecekannya
butuh penangkap, dan `finally` bukan penangkap.

### `try` adalah expression

`try` bisa menghasilkan nilai, dan arm `except` harus sepakat soal tipenya:

```nim
let n = try:
    digitValue('5')
  except ErrorCode as e:
    echo "defaulted after ", e
    -1
```

Ini cara yang lazim untuk memberi fallback pada pemanggilan yang bisa gagal tanpa `result` yang bisa diubah di
antaranya.

## Inisialisasi `result` sebelum `try`

Ada satu jebakan dalam interaksinya dengan pemeriksaan definite-assignment Bab 8. Saat satu-satunya assignment ke
`result` ada di dalam body `try`, checker tidak bisa membuktikan assignment itu terjadi — body bisa melempar sebelum
sampai ke situ. Build berhenti dengan:

```
Error: cannot prove that result has been initialized
```

Perbaikannya satu baris di awal routine:

```nim
proc readIt(path: string): string =
  result = ""
  try:
    result = readFile(path)
  except ErrorCode as e:
    result = "error: " & $e
```

`doc/porting.md:175-181` memberi saran yang sama untuk kode hasil port. Probe untuk bentuk ini (`result` hanya
di-set di dalam `try`) gagal dengan pesan di atas, dan proc yang sama dengan `result = 0` di atas `try` bisa
di-build dan mencetak code yang tertangkap.

## Keluarga lain: exception `ref`

Sebuah `ErrorCode` tidak membawa payload. Saat sebuah kegagalan harus menyebut *key mana* yang hilang atau *di mana*
parsing berhenti, tipe yang bisa dilempar adalah objek `ref` yang mewarisi `Exception`:

```nim
type ParseError = ref object of Exception
  at: int

proc checkAt(s: string; i: int) {.raises: ParseError.} =
  if i >= s.len: raise ParseError(at: i)
```

`Exception` dideklarasikan di `lib/std/system.nim:814` dengan satu field, `msg: string` (`:815`), dan dari situlah
`.msg` berasal saat keluarga ini dipakai. Arm-nya filter tipe lagi, dan ia menerima tipe yang dilempar beserta
subtipenya:

```nim
try:
  checkAt("abc", 9)
except ParseError as e:
  echo "no character at ", e.at
```

Ancestor-nya wajib. Objek `ref` polos tanpa `Exception` di rantainya tidak punya runtime type information, dan
`{.raises: T.}` menolaknya: ``Error: `.raises` takes a `ref` object type with RTTI, not `ref Bare.Obj not nil`; inherit its object from `Exception` ``
(`src/nimony/sempragmas.nim:579`). `except T` menolaknya dengan cara yang sama, dengan pesan ``Error: `except` takes a `ref` object type with RTTI, not ...``
(`src/nimony/sem.nim:2802`). Objek `object of Exception` juga tidak cukup; pragma-nya menginginkan `ref`, dan
pesannya ``Error: `.raises` takes `ErrorCode` or a `ref` object type, not `E` `` (`src/nimony/sempragmas.nim:574`).

Kedua keluarga tidak pernah saling berkonversi, di kedua arah, dan pesannya menyatakan itu alih-alih diam-diam
menafsir ulang (`src/nimony/derefs.nim:1139-1140`):

```
Error: `ErrorCode` raised here cannot leave a routine that raises `ref ParseError.Obj not nil`,
and nothing converts one into the other
```

Pemanggilan yang meloloskan keluarga lain mendapat pesan ini. `raise` yang ditulis langsung di routine itu mendapat `type mismatch` biasa (`got: ErrorCode but wanted: ref ParseError.Obj not nil`, atau sebaliknya).

Jadi sebuah routine melempar code atau melempar exception ref, dan rantai yang harus berpindah dari satu ke yang
lain melakukannya secara eksplisit: tangkap code, lalu `raise` objek ref yang dibangun di arm `except`. Konversi itu
adalah statement di sumbermu, bukan perilaku compiler.

Tabel porting guide (`doc/porting.md:111-117`) memberi catch Nim 2 sebagai `except IOError as e: e.msg` dan catch
Nimony sebagai `except ErrorCode as e:` diikuti `e == IOError`. Bab ini sejalan dengan tabel itu. Baris konstruksi
soal kode Nim 2: `newException(IOError, "text")` adalah yang dibawa kode hasil port, dan panduan (`doc/porting.md:131`)
menyuruhmu menggantinya. Ditulis apa adanya ia tidak berfungsi, karena `IOError` adalah nilai, bukan tipe. Pemanggilan
itu ditolak dengan ``Type mismatch at [position]`` dan rincian
``expected: typedesc[T] but got: ErrorCode``. `newException` menerima tipe (`typedesc[T]`, `lib/std/system.nim:819`)
tanpa batasan pada `T` di sana, dan doc comment-nya menyebut ia untuk interop Nim 2; untuk sebuah code, raise *itu* nilainya.

## Cara ketiga: `std/result` dan `?`

Sebuah routine juga bisa mengembalikan nilai yang menyatakan apakah ia berhasil, tanpa melempar apa pun. `std/result`
(`lib/std/result.nim`) menyediakan `Result[T, E]`. Ia objek kasus dengan cabang `Ok` yang memegang `T` dan cabang
`Err` yang memegang `E` (`:35`). Bab ini memakai `ErrorCode` untuk `E`.

- `ok(v)` dan `err(e)` membangun kedua cabang (`lib/std/result.nim:42`, `:46`). Parameter tipenya datang dari tipe
  yang diharapkan, jadi hasilnya harus di-assign ke tipe return yang dideklarasikan.
- `isOk` dan `isErr` menguji cabangnya. `get(default)` mengembalikan nilainya, atau default pada `Err`. `error(default)`
  mengembalikan code-nya, atau default pada `Ok` (`:50-66`).
- `unsafeGet` mengembalikan nilainya dan melempar `BugError` pada `Err` (`:68`). Ia dideklarasikan `{.raises.}`, jadi
  pemanggilannya butuh `try` seperti pemanggilan raising lainnya.

Operator `?` adalah template (`lib/std/result.nim:75-80`). Pada `Ok` ia memindahkan nilai keluar. Pada `Err` ia
menjalankan `return err(e)` di proc yang memanggilnya. Karena itu tipe return proc pemanggil adalah bagian dari
kontraknya: ia harus mengembalikan `Result` dengan tipe error yang sama. Ketidakcocokan ditolak dengan
``could not infer type for T``, dilaporkan di baris template (`lib/std/result.nim:80`). Pesannya menunjuk tempat
yang salah; tipe error-nya penyebabnya.

```nim
proc parsePort(s: string): Result[int, ErrorCode] =
  if s == "": result = err(SyntaxError)
  else: result = ok(8080)

proc nextPort(s: string): Result[int, ErrorCode] =
  let p = ?parsePort(s)
  result = ok(p + 1)
```

`?` mengembalikan, ia tidak melempar, jadi tidak ada pragma `raises` dan tidak ada `try` yang terlibat. Pakai
pengembalian `ErrorCode` biasa saat pemanggil mengecek sekali. Pakai `Result` saat sebuah rantai panggilan harus
berhenti di kegagalan pertama dan membawa code kembali bersama sebuah nilai. Sample
`samples/15-errors-as-values/result.nim` menjalankan rantai ini. Ia mencetak `err SyntaxError` untuk string kosong
dan `8081` untuk `"80"`.

## Switch kompatibilitas yang menelan error

`doc/language.md:5444` mendaftar fitur `"canraise"`, "allows procs without a `raises` annotation to raise
exceptions". Ia bisa di-compile, dan ia jebakan, dan jebakannya berbeda menurut backend. Dengan
`{.feature: "canraise".}` di awal modul, program ini adalah sumber yang sama untuk kedua backend:

```nim
{.feature: "canraise".}
import std/syncio

proc f() =
  echo "in f"
  raise KeyError
  echo "after raise in f"

echo "before call"
f()
echo "after call"
```

Di backend native (`nimony n -r`) ia di-build dan mencetak `before call`, `in f`, dan `after call`, exit 0. Baris
setelah `raise` tidak pernah tercetak. Raise itu tidak sampai ke pemanggil. Routine kembali, pemanggil lanjut, dan
error-nya hilang. Tidak ada diagnostik, tidak ada exit code, tidak ada catch. Lowering tidak punya kanal error untuk
routine yang tidak mendeklarasikannya. Raise di-lower menjadi return ke pemanggil yang membawa code-nya (`trRaise`, `src/hexer/eraiser.nim:776`, lewat
`emitUnwind` di `:475-488`; return-nya dibangun di `:443-447`). Routine `void` tidak punya tempat untuk code itu, jadi
backend native membuangnya, dan statement setelah `raise` tidak pernah jalan. Routine berhenti lebih awal dan tetap melaporkan sukses.

Di backend C (`nimony c -r`) program yang sama gagal di-build. C yang dihasilkan punya `return` dengan nilai di dalam
fungsi `void`, dan clang berhenti dengan ``error: void function 'f_0_…' should not return a value``, exit 1. `raise` bersyarat gagal dengan cara yang sama. Routine yang mengembalikan nilai membuat compiler berhenti dengan assertion internal di kedua backend.
Untuk routine `void`, fitur ini karena itu memberi dua hasil dari satu sumber: return dini yang diam-diam di satu backend dan kegagalan
build di backend lain. Routine `{.raises.}` di modul yang sama tetap bekerja normal; yang tanpa anotasi itulah yang
kehilangan kegagalannya. Jangan pakai fitur ini untuk membungkam compiler.

## Keluar dari program

Saat sebuah kegagalan tidak bisa dipulihkan di tempat ia ditangkap, `quit` mengakhiri program dengan pesan dan exit
code 1. Pesannya pergi ke standard error, bukan standard output, jadi hasil program masih bisa di-pipe:

```nim
try:
  f()
except ErrorCode as e:
  quit "fatal: " & $e
```

`quit(msg)` memanggil `quit(msg, QuitFailure)`, dan overload itu menulis pesannya ke `stderr` setelah mem-flush
`stdout` (`lib/std/syncio.nim:586-596`). Terukur: stdout kosong dan proses keluar dengan exit 1.

`src/lib/compat2.nim:17-28` membungkus pola ini sebagai `onRaiseQuit(call)`, dan komentar di sana menjelaskan
alasannya: mencegah `raises` menyebar melalui setiap lapisan tanpa diam-diam menelan error. Bab 21 membahas exit
code dan argumen dengan benar; untuk bab ini, `quit` adalah cara `main` mengubah code yang tertangkap menjadi exit
code non-nol.

## Nim 2 delta

*Apa yang Nim 2 lakukan.* `raise newException(IOError, "msg")` membangun objek di heap, membawa pesan dan stack trace,
dan `except IOError as e: echo e.msg` membacanya kembali. Proc melempar dengan bebas kecuali dianotasi
`{.raises: [].}`. Nim 2.4.4 menerima `raise` di proc tanpa pragma dan mencetak pesannya lewat `e.msg` (terukur untuk
edisi ini).

*Apa yang Nimony lakukan.* Code adalah nilai: `raise IOError`, tanpa alokasi, tanpa pesan, tanpa trace. Default-nya
non-raising, dan routine yang melempar menyatakannya dengan `{.raises.}`. Exception `ref` tetap ada untuk pembaca yang
membutuhkan payload, tapi ia keluarga terpisah, harus mewarisi `Exception`, dan tidak berkonversi dari atau ke
`ErrorCode`.

*Apa yang rusak kalau kebiasaannya dibawa.* Tiga hal, dalam urutan yang ditemui saat port. `.msg` pada code yang
tertangkap adalah error compile. `newException(IOError, ...)` tidak bisa di-build. Dan setiap routine di sepanjang
jalur melempar harus dianotasi atau menangkap, jadi modul yang tidak pernah mendeklarasikan `{.raises.}` tidak akan
compile sama sekali — yang memberi tahu di mana keputusan itu seharusnya berada.

## Samples

`samples/15-errors-as-values/errors.nim`, dikompilasi dan dijalankan di commit yang di-pin di kedua backend:

```
$ nimony c -r samples/15-errors-as-values/errors.nim
digit 7
rejected x with SyntaxError
value 4
caught SyntaxError
number 12
second call failed with SyntaxError
no character at 9
inside guarded: SyntaxError
finally ran
guarded -1
```

Sepuluh baris, dalam urutan itu. `nimony n -r` mencetak sepuluh baris yang sama. `samples/15-errors-as-values/result.nim`
mencetak dua baris di kedua backend:

```
$ nimony c -r samples/15-errors-as-values/result.nim
err SyntaxError
8081
```

`tools/verify-samples.sh` meng-compile dan menjalankan setiap sample di buku ini di kedua backend, dan keluar 0 hanya
kalau semuanya jalan. Ia tidak membandingkan stdout, jadi baris-baris di atas adalah output yang diharapkan dan hal
yang dicek dengan mata.

## Cek

1. Tulis `proc half(n: int): ErrorCode` yang mengembalikan `RangeError` untuk input ganjil dan `Success` selain itu,
   lalu panggil tanpa memakai hasilnya. Baca error-nya, lalu buat pemanggilan itu legal dengan dua cara berbeda dan
   sebutkan apa yang dijanjikan masing-masing kepada pembaca.
2. Pindahkan `raise` di `digitValue` ke routine kedua tanpa `{.raises.}`. Catat pesannya, lalu tambahkan pragma-nya dan
   catat apa yang berubah di sisi *pemanggilan*.
3. Ambil `try` di "Menangkap" dan pisahkan `case`-nya menjadi tiga arm `except ErrorCode as`. Build, lalu tulis apa yang
   dilaporkan compiler dan di tahap mana. Kemudian baca binding arm kedua di body-nya, dan tulis tahap mana yang
   melaporkannya.
4. Ganti `except ParseError as e: echo e.at` dengan `except ErrorCode as e:` dan baca pesannya. Lalu konversi keluarga
   itu dengan benar: tangkap code dan lempar `ParseError` dengan key di dalamnya.
5. Compile program `{.feature: "canraise".}` apa adanya dengan `nimony c -r` dan dengan `nimony n -r`. Lalu ubah
   `proc f()` menjadi `proc f() {.raises.}` dan compile lagi. Tulis satu kalimat untuk tiap backend, dan satu untuk
   perubahannya.
