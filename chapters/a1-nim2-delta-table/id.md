---
appendix: A
title: Nim 2 to Nimony: the delta table
job: One consolidated table of everything at the pin that a Nim 2 habit gets wrong, each row traceable to the chapter that proved it.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: []
glossary_added: []
---

# Nim 2 ke Nimony: tabel delta

## Untuk apa lampiran ini

Setiap bab yang mengubah kebiasaan Nim 2 ditutup dengan kotak *Nim 2 delta*. Dibaca satu per satu, kotak itu
urutan mengajar yang benar dan urutan mencari yang salah: orang yang mem-port satu berkas ingin satu halaman yang
mengatakan apa saja yang berpindah. Halaman ini halaman itu.

Tidak ada yang baru di sini. Setiap baris adalah kotak delta satu bab yang dipadatkan jadi dua klausa
pertentangan, dan kolom terakhir menyebut bab yang tech review-nya memutuskan baris itu, plus baris sumber yang
dikutip review tersebut kalau ada. Bab adalah sumber kebenaran untuk kalimatnya; berkas sumber adalah sumber
kebenaran untuk perilakunya. Kalau kolom sumber hanya menyebut bab tanpa baris, perilakunya sudah dibuktikan
dengan run di pin. Nama probe di kolom Nimony (`m02`, `o03b`, dan sejenisnya) adalah probe scratch dari run 2026-12-31
dan tidak disimpan di repositori.

## Cara membaca baris

*Nim 2.4.4* adalah yang terjadi pada sumber yang sama di Nim 2.4.4, build Homebrew di host verifier. *Nimony di `6.0.0`* adalah yang
terjadi di toolchain yang disematkan, `nimony 6.0.0`. Setiap hasil Nim 2 di tabel ini diukur ulang di Nim 2.4.4 untuk edisi ini, kecuali satu nilai yang ditandai dibawa dari 0.6.3; edisi 0.6.3 tetap memakai hasil Nim 2.4.0 di teks yang dibekukan. Dua kolom itu bukan rekomendasi; jalan keluarnya ada di bab,
bukan di tabel ini.

Ada dua jenis baris di tabel ini, dan keduanya terbaca sama tapi gagal berbeda. Baris **dihapus** berarti baris
Nim 2-nya tidak lagi bisa dikompilasi. Baris **berubah** berarti baris itu masih bisa dikompilasi dan sekarang
melakukan hal lain, dan yang ini yang mahal. Jenis ketiga, bertanda **pesan berubah**, ditolak di kedua sisi: baris Nim 2-nya memang tidak pernah bisa dikompilasi, jadi tidak ada yang rusak, dan yang berbeda hanya diagnosisnya.

## Ejaan dan konstanta

| Area | Nim 2.4.4 | Nimony di `6.0.0` | Ditetapkan oleh |
| --- | --- | --- | --- |
| Ejaan identifier (berubah) | Tidak peka gaya: `myValue`, `my_value` dan `myvalue` satu nama. | Ejaan persis; `{.feature: "ignoreStyle".}` mengembalikan bacaan lama per modul. | Bab 3; `doc/language.md:7` |
| Isi `const` (berubah) | Dievaluasi evaluator compile time yang terbatas. | Panggilan rutin diterima selama semua argumennya bisa dievaluasi saat kompilasi, jadi `const Twice = double(4)` bisa dibangun. | Bab 3; `doc/language.md:24-31` |
| `const` yang menyebut `var` (dihapus) | Error kompilasi, dilaporkan di baris `const`. | Tetap error, sekarang dilaporkan sebagai `undeclared identifier` terhadap `var` itu. | Bab 3; watch list ERRATA |

## Angka

| Area | Nim 2.4.4 | Nimony di `6.0.0` | Ditetapkan oleh |
| --- | --- | --- | --- |
| Overflow bertanda (berubah) | Memunculkan `OverflowDefect` saat pemeriksaan hidup, yang berarti build debug dan build `-d:release` sama-sama crash; hanya `-d:danger` (atau `overflowChecks: off`) yang wrap. | Selalu wrap; backend C dibangun dengan `-fwrapv`. | Bab 4; `doc/differences.md:26`, `doc/language.md:76-90` |
| Menyadari overflow (dihapus) | `try`/`except OverflowDefect`, atau `overflowChecks: off`. | Ditolak di 6.0.0: `OverflowDefect` adalah `undeclared identifier` (probe `n03`), jadi `try`-nya tidak bisa dibangun; jalan eksplisitnya `{.keepOverflowFlag.}` plus `overflowFlag()`. | Bab 4; `doc/language.md:76-90` |
| Konstanta yang overflow (pesan berubah) | Ditolak saat kompilasi: `127'i8 + 1'i8` memberi `value out of range`, dan overflow `int` seperti `high(int) + 1` memberi `over- or underflow`. | `expression overflow at compile time`. | Bab 4, Bab 18 |

## String dan C string

| Area | Nim 2.4.4 | Nimony di `6.0.0` | Ditetapkan oleh |
| --- | --- | --- | --- |
| Terminator (dihapus) | Ada `'\0'` di belakang karakter terakhir, yang diteruskan `cstring(s)` ke C; `s[s.len]` memunculkan `IndexDefect` (`index 5 not in 0 .. 4`) di build debug atau rilis dan baru membaca `'\0'` itu di bawah `-d:danger`. | Tanpa terminator. `s[s.len]` ditolak saat kompilasi sebagai `contract violated: i < len(s) and 0 <= i`, dan indeks literal yang melewati ujung (`"hello"[5]`) juga. Indeks yang tidak bisa dikaitkan compiler dengan `len`, seperti `let s = "hello"; s[5]`, menghentikan program dengan `AssertionDefect` (probe `st01b`, `y04`). | Bab 5; `doc/differences.md:16-19` |
| `cstring(s)` pada `var string` (dihapus) | Cast. | Ditolak: hanya literal string atau string `const` yang bisa dikonversi (probe `st02`; `src/nimony/sem.nim:1017` di 6.0.0); `toCString(s)` menulis nolnya saat diminta dan menolak `let` (probe `st03`). | Bab 5, Bab 22; `lib/std/system/stringimpl.nim:1095-1109` di `4ba90a7` |
| Menulis terminator kembali (berubah) | Otomatis di dalam konversi. | `toCString(var string)` bisa membuat buffer unik dulu; `fromCString` menyalin balik. | Bab 5; `lib/std/system/stringimpl.nim:1095-1109` |

## Alur kendali

| Area | Nim 2.4.4 | Nimony di `6.0.0` | Ditetapkan oleh |
| --- | --- | --- | --- |
| `break` tanpa label (berubah) | Bisa keluar dari `block` yang berada di dalam loop. | Selalu loop terdalam; `block` bernama plus `break <nama>` mengatakan apa yang ditinggalkan, dan `{.feature: "anonBlockBreaks".}` mengembalikan bacaan lama per modul. | Bab 6; `doc/differences.md:25` |
| `elif` setelah cabang `of` (dihapus) | Diterima. | Ditolak: cabang `elif` di `case` tidak didukung, dan petunjuknya menyuruh menaruh `if` di dalam `else` (probe `f03`; `src/nimony/sem.nim:3935` di 6.0.0). | Bab 6; `src/nimony/sem.nim:3305` di `4ba90a7` |
| Nilai `range` (berubah) | Dijaga saat runtime, jadi nilai yang benar diterima sejauh apa pun perjalanannya. | Dibuktikan contracts engine saat kompilasi; nilai yang tidak terbukti jadi error walaupun saat jalan ia ada di rentang. | Bab 7; `doc/differences.md:28` |
| Cara menulis buktinya (berubah) | Guard apa pun yang jalan lebih dulu. | Terlihat di tempat nilainya dipakai, dan pada parameter berupa dua perbandingan: `n in 0..9` tidak dihitung. | Bab 7; watch list ERRATA |

## Prosedur dan tipe

| Area | Nim 2.4.4 | Nimony di `6.0.0` | Ditetapkan oleh |
| --- | --- | --- | --- |
| Overload `var T` (dihapus) | Dua accessor `[]`, satu pada `var Container` yang mengembalikan `var Element`, satu pada `Container` yang mengembalikan `lent Element`. | Satu accessor, polimorfik pada lokasi; pasangan `var`/non-`var` jadi satu ambiguitas. | Bab 9; `doc/differences.md:31-43` |
| Hasil `var` (pesan berubah) | Juga ditolak, dengan `expression has no address` di definisinya, bahkan lewat field `seq`; hanya parameter `var` yang bisa mengembalikan field `var`. | Ditolak dengan ``a `var` result must be derived from the first parameter, but 'Box' is a plain value that cannot be borrowed from`` (probe `p05`; `src/nimony/typeallowed.nim:231` di 6.0.0) kecuali hasilnya punya jalur pinjam: parameter `var`, `out` atau `lent`, atau indireksi seperti field `seq`. | Bab 9; `src/nimony/derefs.nim:571-583`, `:279` |
| Tulis lewat indeks (dihapus) | Otomatis lewat overload `var`. | Butuh `[]=` yang kamu deklarasikan sendiri; tanpanya assignment gagal dengan daftar kandidat bawaan. | Bab 9; `src/nimony/semcall.nim:1487` |
| `echo` pada tipe buatan sendiri (berubah) | Menemukan dan memakai `$` milikmu, mencetak `P1`. | Ditolak dengan type mismatch (probe `p01`). `$` milikmu adalah rutin yang kamu panggil, jadi tulis `echo $p`, yang mencetak `P1` (probe `p01b`). | Bab 11; probe `p01`, `p01b` di `6.0.0` |
| Membaca field varian (berubah) | `FieldDefect: field 'width' is not accessible …` kalau cabangnya tidak aktif. | Tidak diperiksa: bacaannya mengembalikan isi union. | Bab 12; watch list |
| Meng-assign discriminator (berubah) | `FieldDefect: assignment to discriminant changes object branch`. | Penulisan field biasa; byte lamanya tetap. | Bab 12; watch list |

## Pointer, kepemilikan dan error

| Area | Nim 2.4.4 | Nimony di `6.0.0` | Ditetapkan oleh |
| --- | --- | --- | --- |
| Kemungkinan nil (dihapus) | Semua `ref`, `ptr`, `pointer` dan `cstring` boleh nil, dan deklarasinya dinolkan, jadi `var x: ref int` di level modul legal dan diam-diam nil. | Ada di tipe: `ref T` biasa tidak bisa nil, pointer bukan-nil tidak punya nilai bawaan, dan dereference tanpa penjagaan tidak kompil. Bentuk nullable-nya `nil T`. | Bab 13; `doc/lenientnils.md:141-155` |
| Nil sebagai "tidak ada" (berubah) | Argumen nil. | Parameternya harus ditulis `nil T`. | Bab 13 |
| Aliasing dalam satu panggilan (dihapus) | `take(s, s)` kompil dan mencetak `1` (dibawa dari 0.6.3; tidak diukur ulang). | `mutable argument aliases with immutable parameter`. | Bab 14; `src/nimony/contracts_fir.nim:4825` |
| Mutasi saat iterasi (berubah) | Kompil, lalu mati dengan `the length of the seq changed while iterating over it`. | `'s' is borrowed and cannot be mutated`, di baris itu. | Bab 14 |
| `move` dan `sink` (berubah) | Perilaku sama, termasuk nilai kosong yang ditinggal. | Nilai yang ditinggal adalah nilai bawaan tipenya: `""` untuk `string`, `0` untuk `int`, `nil` untuk `nil ref`; `ref` biasa tidak bisa di-move (`expected non-nil value`). Probe `o01`, `o02`, `o03b`. Penolakan `ensureMove` diberi kalimat berbeda (`not the last usage of: a`, probe `o05`). | Bab 14; `src/hexer/duplifier.nim:1611`, `lib/std/system.nim:154` di 6.0.0 |
| Exception (berubah) | `raise newException(IOError, "msg")`, `.msg`, stack trace, `except IOError as e`. | Nilai `ErrorCode`, atau satu tipe exception `ref object of Exception` yang dinamai di `{.raises: T.}` (probe `e05b`). `.msg` pada `ErrorCode` jadi error kompilasi (probe `e03`), dan `newException(IOError, …)` ditolak (probe `e02`). | Bab 15; `doc/porting.md:106` (ERRATA); `doc/differences.md:12` di 6.0.0 |
| Menyatakan apa yang raise (berubah) | `{.raises: [].}` opsional. | Bawaannya non-raising; rutin yang raise mengatakan `{.raises.}` dan pemanggilnya duduk di `try`/`except`. | Bab 15 |

## Modul, global dan visibilitas

| Area | Nim 2.4.4 | Nimony di `6.0.0` | Ditetapkan oleh |
| --- | --- | --- | --- |
| `echo` tanpa import (dihapus) | `system` disuntik ke mana-mana. | Import `std/syncio` sebelum `echo` pertama. | Bab 16 |
| Global yang bisa diubah dari rutin (dihapus) | Diizinkan. | Ditolak: kirim sebagai parameter `var` atau `ptr`, pakai blok `{.cast(assumeSync).}:`, atau modul `{.feature: "assumeSync".}`. Menandai rutinnya `{.sync.}` tidak cukup. | Bab 16, Bab 23 |
| Import di dalam rutin (berubah) | Ditolak: import duduk di level teratas. | Diterima, dan import berlaku untuk sisa module: rutin atau panggilan level teratas setelah rutin pemegang import melihatnya. Rutin yang dideklarasikan sebelum rutin pemegang import tetap melaporkan `undeclared identifier` (probe `m02`). Manual menulis `The import statement is only allowed at the top level.` (`doc/language.md:5096` di 6.0.0). | Bab 16; `doc/language.md:4646` (ERRATA), `src/nimony/sem.nim:5947-5953` di `4ba90a7` |

## Generic, template dan macro

| Area | Nim 2.4.4 | Nimony di `6.0.0` | Ditetapkan oleh |
| --- | --- | --- | --- |
| Type class di posisi parameter (berubah) | Generic implisit, disubstitusi per panggilan. | Ditolak: `type class 'SomeInteger' cannot be used as a parameter type` (probe `g01`; `src/nimony/semdecls.nim:541` di 6.0.0). Hanya diterima di bawah `{.feature: "implicitGenerics".}` (probe `g02b`). Tulis `[T: Addable]`. | Bab 17; `doc/differences.md:69` di 6.0.0; `src/nimony/sigmatch.nim:1825-1827` di `4ba90a7` |
| Parameter `typed` pada template (berubah) | Jalan; Nim 2.4.4 mencetak `41` dan `42` untuk `typedSlot(41)` dan `typedSlot(42)`. | Ditolak kalau body meneruskannya ke tempat yang butuh tipe konkret, seperti `echo x`; hasil `untyped` yang mengembalikan `x` bisa dibangun. Tulis `untyped` atau tipe sungguhan. | Bab 18 |
| Pembangkitan kode (berubah) | `macro` yang mengembalikan `NimNode` dari `std/macros`. | Plugin: program terpisah, NIF masuk dan NIF keluar, tanpa pohon di dalam proses. `macro` dengan parameter `untyped` masih kompil di 6.0.0 (probe `x01`) — surface kompatibilitas, bukan jalan yang diajarkan. | Bab 18, Bab 19; `doc/differences.md:20` |
| `{.dirty.}` (berubah) | Jalan keluar untuk body yang butuh nama pemanggil. | Inert tanpa `{.feature: "untyped".}`, dan setelah itu menyuntik dua arah. Probe `d1`-`d3` di `6.0.0`: inert tanpa fitur (`undeclared identifier: tmp`), dan dengan fitur body membaca identifier pemanggil. | Bab 18; `doc/porting.md:283-293` di 6.0.0; `src/nimony/semuntyped.nim:217` |

## Standard library, berkas dan proses

| Area | Nim 2.4.4 | Nimony di `6.0.0` | Ditetapkan oleh |
| --- | --- | --- | --- |
| `std/strformat` dan `std/re` (dihapus) | Import biasa. | Tidak ada di 6.0.0 (`cannot open file`, probe `l01`, `l02`); `%` dari `std/strutils` menutup yang pertama, dan `std/rex` adalah modul regex (bisa di-import di 6.0.0, probe `l03`). | Bab 20 |
| Penyambungan sekuens (berubah) | `xs & ys`. | `&` di 6.0.0 juga menyambung dua `seq`, selain string (`lib/std/system/seqimpl.nim:413`, probe `l04`); `concat` dari `std/sequtils` juga jalan (probe `l05`). | Bab 20 |
| Atomic (berubah) | Tipe pembungkus, `Atomic[int]`, dengan anggota `load()` dan `store()`. | Operasi pada `var` biasa; turun ke builtin `__atomic_*`. | Bab 20 |
| `removeFile` (berubah) | `std/os.removeFile(file: string)`, diam kalau berkasnya tidak ada. | `std/files.removeFile(file: Path)`, `{.raises.}`, `tryRemoveFile` untuk alasannya (`lib/std/files.nim:81`, `:101` di 6.0.0; probe `l08`, `l08b`) — dan masih diam kalau berkasnya tidak ada, jadi deltanya modul dan tipenya, bukan toleransinya. | Bab 21; `lib/std/files.nim:65`, `:68-70` di `4ba90a7` |
| `quit(msg)` (sama di 6.0.0) | Menulis pesan ke stderr. | Di 6.0.0 juga ke stderr (probe `l09b`; `lib/std/syncio.nim:595`, `doc/stdlib.md:274`). Pin 0.6.3 (`4ba90a7`) menulisnya ke stdout (ERRATA). | Bab 21 |

## Batas C

| Area | Nim 2.4.4 | Nimony di `6.0.0` | Ditetapkan oleh |
| --- | --- | --- | --- |
| `cstring(var string)` (dihapus) | Konversi langsung. | Hanya literal string atau string `const` yang bisa dikonversi (probe `st02`); `toCString` untuk `var`, dan tidak ada jalan untuk `let` (probe `st03`). | Bab 22 |
| Kemungkinan nil tipe C (berubah) | `ptr`, `pointer` dan `cstring` nullable kecuali dinyatakan lain. | Tipe telanjangnya non-null; tipe nullable ditulis `nil cstring`. | Bab 22 |
| `$` untuk `cstring` (sama di 6.0.0) | Terjangkau dari `system`. | Di 6.0.0 masih terjangkau dari `system`: `$` pada `cstring` jalan hanya dengan `std/syncio` di-import (probe `st05`, `st05b`; `lib/std/system/dollars.nim:8`). | Bab 22 |
| Array argumen (dihapus) | `allocCStringArray`. | `alloc0` plus `cast` ke `ptr UncheckedArray[nil cstring]`, dan `dealloc` di akhir. | Bab 22 |

## Pengujian dan konkurensi

| Area | Nim 2.4.4 | Nimony di `6.0.0` | Ditetapkan oleh |
| --- | --- | --- | --- |
| `assert` dan `doAssert` (berubah) | Template di `system`. | `assert` dan `doAssert` sama-sama ada di `std/assertions` dan wajib di-import (probe `l10`, `l11`; `lib/std/assertions.nim:26`, `:41` di 6.0.0). | Bab 23; `lib/std/assertions.nim:3` di `4ba90a7` |
| Blok `static:` (dihapus) | Jalan saat kompilasi. | `unsupported statement: staticstmt`; pakai `when` dengan `{.error.}`. | Bab 23 |
| `std/unittest` (dihapus) | `suite`, `test`, `check`. | Tidak ada: `lib/std/` tidak membawa `unittest.nim`. Harness-nya proc dan exit code. | Bab 23; watch list ERRATA |
| `async` dan `await` (dihapus) | `std/asyncdispatch`, future, `await`. | Proc `.passive`, `Continuation`, `delay` dan `complete`; `await` jadi identifier yang tidak dikenal. | Bab 24; `doc/differences.md:8-9` |
| `thread` dan `spawn` (berubah) | Prosedur thread untuk kerja paralel. | Mekanisme `.passive` yang sama. `spawn` adalah template di atas `submit(delay(call))` (`lib/std/threadpool.nim:224` di 6.0.0). `let h = spawn f(1)` tidak bisa dibangun untuk rutin `void`, dan rutin passive yang mengembalikan `int` ditolak karena tidak ada yang bisa menerima nilainya (probe `i39`, `i39b`). `complete` menjalankan rantai sampai habis, jadi panggilan dari kode biasa menunggu. | Bab 24 |

## Yang sengaja tidak masuk tabel ini

Empat golongan sengaja ditinggalkan, dan alasan meninggalkannya adalah bagian dari isinya.

**Niat desain.** Halaman desain menggambarkan bahasa yang lebih jauh dari pin. `doc/differences.md` menaruh
"macro diganti plugin" di bagian masa depan, jadi `macro` yang masih jalan adalah surface kompatibilitas; baris
tentang apa yang akan dihapus desain adalah janji yang pin tidak bisa tepati. Semua baris di atas adalah perilaku
yang diamati atau dinyatakan di `6.0.0`, kecuali kalau kolom sumber sebuah baris menyebut `4ba90a7`.

**Diagnostik yang tidak ada.** Pemeriksaan yang tidak eksis adalah kandidat cacat di `ERRATA.md`, bukan delta:
sumber Nim 2-nya kompil di kedua compiler, dan perbaikan untuk pembaca sama di keduanya. `delay()` tanpa titik
suspensi adalah contoh yang berpindah. Di `4ba90a7` ia assertion dari code generator; di `6.0.0` ia diagnostik (probe `k05b`; `src/hexer/coro_transform.nim:659`). Ia di-file ke upstream sebagai `nim-lang/nimony#2985` (ditutup 2026-11-13), dengan perbaikannya di `nim-lang/nimony#2988` (di-merge 2026-11-13).

**Perilaku yang identik di kedua compiler.** `cstring"a\nb"` juga empat byte di Nim 2.4.4, jadi literal `cstring`
yang mentah adalah celah dokumentasi yang diwarisi pin, bukan delta. Ia ada di `ERRATA.md` dan di teks Bab 22, dan
tidak punya baris di sini.

**Perilaku per platform.** Beberapa baris hanya diukur di macOS arm64 — pemisahan `const` pada callback C, nama
library `dynlib`, nilai `errno` setelah panggilan yang gagal. Bab yang mengukurnya menyebutkannya; tabel ini tidak
menggeneralisasi.
