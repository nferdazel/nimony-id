---
chapter: 23
title: Testing and the Sample Verifier
job: Write checks that run under the pin and use the book's sample verifier so a chapter's claims stay reproducible.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: [samples/23-testing/testing.nim]
glossary_added: [assert, assertionsEnabled, assumeSync, sample verifier]
---

# Testing dan Verifier Sample

## Untuk apa bab ini

Klaim soal compiler nilainya sebesar reproducer-nya. Setiap bab di buku ini diperiksa dengan menjalankan
sesuatu, dan bab ini tempat kebiasaan itu jadi berkas yang bisa kamu jalankan ulang: test yang gagal berisik
kalau perilakunya berubah, dan verifier kecil yang mengompilasi serta menjalankan setiap sample di repo terhadap
satu commit yang di-pin.

Pin membuat ini lebih sederhana sekaligus lebih aneh daripada Nim 2. Lebih sederhana, karena toolchain-nya satu
dan perintahnya satu. Lebih aneh, karena perabot testing yang biasa diambil programmer Nim 2 hanya sebagian ada
di sini: `std/unittest` tidak ada, `static:` bukan statement yang diterima compiler, dan `assert` sendiri tidak ada
di `system`. `doAssert` ada, dan `-d:danger` tidak menghapusnya. Yang ada adalah modul assertion kecil yang bisa dibaca
utuh dan exit code proses, dan itu cukup untuk menulis pemeriksaan yang berarti.

## `assert` tidak ada di `system`

Kejutan pertama ada di import. Di Nim 2, `assert` sudah tersedia sebelum kamu menulis apa pun. Di pin ia template
di `std/assertions` (`lib/std/assertions.nim:26`), jadi program yang hanya mengimpor `syncio` dapat:

```
main.nim(2, 1) Error: undeclared identifier: 'assert'
```

Tambahkan modulnya dan baris yang sama terkompilasi. Modul itu cukup kecil untuk dibaca sekali duduk, dan
membacanya menjawab sebagian besar pertanyaan yang kalau tidak harus diuji bab ini:

```nim
import std / [assertions, syncio]

assert 1 + 1 == 2
assert true, "never printed"
echo "survived"
```

Itu mencetak `survived` dan tidak ada yang lain: assertion yang lolos itu diam. Tiga definisi di modul itu yang
bekerja. `assertionsEnabled` adalah konstanta compile-time, `not defined(danger) and not defined(noAssertions)`
(`:3`). `assert` adalah template yang mengembang jadi panggilan `failedAssertImpl` hanya kalau konstanta itu
benar (`:26-39`). `failedAssertImpl` (`:19-24`) meneruskan pesannya ke `raiseAssert`, yang mencetak `[Assertion Failure] `
plus pesannya dengan `echo` lalu keluar dengan status `1` (`:11-17`).

Detail terakhir itu layak diberhentikan, karena Bab 21 menunjukkan aturan yang berbeda: `quit(msg)` menulis
pesannya ke stderr di 6.0.0, sedangkan `raiseAssert` menulis dengan `echo`. Pesan assertion yang gagal karena itu
pergi ke stdout, dan prosesnya keluar `1`:

```
[Assertion Failure] got 2
```

Pesannya apa pun yang kamu kirim; tanpa pesan barisnya `[Assertion Failure] ` dengan spasi di ujung dan tidak ada
apa-apa sesudahnya. Test runner yang memungut stderr untuk mencari kegagalan tidak akan melihat apa pun.

`assert` juga boleh di dalam `func`, dan itu penting kalau pemeriksaan kamu tinggal di helper read-only.
`raiseAssert` (`lib/std/assertions.nim:11-17`) membuang efeknya di dalam blok `{.cast(noSideEffect).}`, dan
`failedAssertImpl` (`:19-24`) dideklarasikan `{.noinline, noreturn.}`, jadi panggilannya tidak membuat pemanggilnya
jadi tidak murni:

```nim
import std / [assertions, syncio]

func clampPositive(x: int): int =
  assert x >= 0, "negative"
  x
echo clampPositive(7)
```

Itu mencetak `7`.

## Harness yang kamu tulis sendiri

Tidak ada `std/unittest` di pin. `import std / [unittest]` gagal dengan `cannot open file: std/unittest`, yang
menyebut modul yang tidak ditemukan compiler, bukan fitur yang tidak ada. `doAssert` dideklarasikan di modul yang
sama dengan `assert` (`lib/std/assertions.nim:41`), dan itulah assertion yang tidak bisa dicabut yang dikenal
programmer Nim 2: `-d:danger` dan `-d:noAssertions` tidak menghapusnya (probe `c23-doassert`).

Yang kamu tulis sebagai gantinya adalah procedure dengan nama, kondisi, dan dua counter. Versi pertamanya yang
paling sering ditulis orang tidak terkompilasi, dan error-nya pelajaran bagus:

```nim
var checks = 0

proc bump() =
  inc checks
```

```
Error: unsynchronized access to global variable 'checks'; pass it to a `.sync` routine or use
`{.cast(assumeSync).}`
```

Di pin variabel level modul yang mutable tidak boleh disentuh lewat namanya dari dalam routine
(`src/nimony/contracts_fir.nim:4588`). Pemeriksaannya soal state bersama, dan ia berlaku bahkan di program
single-threaded yang tidak punya thread sama sekali. Pesannya menawarkan dua jalan keluar, dan bagian `.sync`
artinya lebih sedikit daripada kelihatannya: mendeklarasikan routine-nya `{.sync.}` tidak membuat akses langsung
itu sah, karena klausa itu soal global yang diserahkan ke routine sebagai parameter `var` atau `ptr`. Menyerahkan
counter lewat parameter begitu adalah bentuk pertama, dan itu menjaga routine-nya jujur soal apa yang ia ubah:

```nim
proc check(name: string; cond: bool; checks, failures: var int) =
  inc checks
  if cond:
    echo "ok - ", name
  else:
    inc failures
    echo "not ok - ", name
```

Atau bungkus mutasinya dalam blok pragma yang disebut pesan itu. Pesannya bilang "use `{.cast(assumeSync).}`",
dan menyimpan pragma itu di deklarasi variabelnya ditolak sebagai `too many arguments for pragma`; bentuk yang
berhasil adalah blok:

```nim
proc bump() =
  {.cast(assumeSync).}:
    inc checks
```

Bagian `.sync` dari pesan itu bukan izin untuk mendeklarasikan routine harness-nya `{.sync.}`. Ia menjelaskan
rute parameter `var` di atas; bloknya adalah cara menyatakan janji yang sama untuk baris yang menyebut global
secara langsung.

`{.feature: "assumeSync".}` di level modul adalah bentuk ketiga: ia menandai setiap global di modul itu sebagai
single-threaded, dan itu yang dilakukan source compiler sendiri untuk state internalnya
(`src/nimony/programs.nim:9`). Itu janji, dan compiler menerimanya.

Counter sebagai parameter adalah bentuk yang bab ini ajarkan, karena janjinya tetap lokal di routine yang
membuatnya. `check` tidak pernah menyebut global, jadi ia tidak butuh `{.sync.}` sendiri; driver-nya adalah
statement biasa di body modul, di mana global mutable diperbolehkan:

```nim
var checks = 0
var failures = 0

check("addition", 1 + 1 == 2, checks, failures)
check("length of hello", "hello".len == 5, checks, failures)
echo checks, " checks, ", failures, " failed"
quit(if failures == 0: 0 else: 1)
```

`quit` itulah yang membuat harness jadi test, bukan laporan. Exit code adalah satu-satunya yang dibaca shell,
job CI, atau verifier buku ini.

## Pemeriksaan yang jalan saat compile

Sebagian klaim lebih murah diperiksa sambil mengompilasi, dan pin punya satu cara yang andal, satu pragma yang
hanya jalan di satu posisi, dan satu bentuk statement yang ditolak.

`static:` bukan statement yang diterima compiler. `static: assert 1 + 1 == 3` berhenti di sem dengan
`unsupported statement: staticstmt` (`src/nimony/sem.nim:7092`), untuk body apa pun, bukan hanya assertion.

Yang berhasil adalah `when` plus pragma `{.error.}`, yang dinilai saat modul dianalisis dan mencetak pesan kamu
dengan posisi sumber:

```nim
when 1 + 1 != 3:
  {.error: "arithmetic broke".}
```

```
main.nim(2, 5) Error: arithmetic broke
```

Bentuk ketiga adalah `{.assert.}`, dan ada dua hal yang menentukan berhasil atau tidak: posisinya, dan apakah
prover bisa membuktikan klaimnya. Sebagai statement di dalam body ia diperiksa saat compile, dan klaimnya harus terbukti di situ dari apa yang sudah ditetapkan kode. Guard bisa memberi bukti itu, tapi hanya kalau guard-nya mengimplikasikan klaimnya: `if x > 0:` diikuti `{.assert: 0 < x.}` ter-compile dan mencetak `3` (probe `c23-guard-pos`), sementara `if x mod 2 == 0:` diikuti `{.assert: x mod 2 == 0.}` tetap berhenti dengan `cannot prove assertion` (probe `c23-guard-mod`). `{.assert: x mod 2 == 0.}` di awal body proc yang dipanggil dengan `4` menghentikan build dengan `cannot prove assertion: x mod 2 == 0 [pass --verbose for the Final IR]` (probe `c23-assert-stmt`). Ditaruh di posisi pragma routine, ia ditolak dengan `pragma not supported` (`src/nimony/sempragmas.nim:641`), exit `1`. Itu diagnostik yang bersih, bukan crash. Komentar modul assertion sendiri tetap menunjuk bentuk compile-time — "a claim the contract prover may rely on is `{.assert: cond.}`" (`lib/std/assertions.nim:36-38`) — jadi bentuk statement di dalam body yang dipakai.

Type error di dalam assertion dilaporkan lewat template, itu sebabnya diagnostiknya menyebut `assertions.nim`
alih-alih baris kamu. `assert 1` memberi `Type mismatch at [position]`, baris sumbernya, lalu
`[1] expected: bool but got: int64 (declared in …/lib/std/assertions.nim(26, 1))`. Baca `[1]` sebagai "argumen
pertama template itu".

## Flag yang menghapus assertion

`assertionsEnabled` adalah konstanta compile-time, jadi flag yang mengubahnya kelihatan di binernya. Di pin
`-d:danger` dan `-d:noAssertions` mengeluarkan setiap assertion dari hasil kompilasi, sementara `-d:release`
mempertahankannya. Program yang satu-satunya pemeriksaan adalah `assert 1 == 2` berperilaku begini:

| Flags | Output | Exit |
| --- | --- | --- |
| none | `[Assertion Failure] ` | `1` |
| `-d:release` | `[Assertion Failure] ` | `1` |
| `-d:danger` | `not reached`, program lanjut | `0` |
| `-d:noAssertions` | `not reached`, program lanjut | `0` |

Konstantanya sendiri adalah bukti termurah, dan satu-satunya yang tidak bergantung pada program yang gagal:

```nim
import std / [assertions, syncio]
echo assertionsEnabled
```

`true` tanpa flag, `true` di bawah `-d:release`, `false` di bawah `-d:danger`, `false` di bawah
`-d:noAssertions`.

Dua konsekuensi mengikuti. Gate yang jalan dengan `-d:danger` tidak membuktikan apa pun soal assertion, jadi
verifier buku ini menjalankan setiap sample tanpa flag, di bawah kedua backend. Dan pemeriksaan yang kamu tulis sendiri tidak terpengaruh: `check`, `quit`, dan
counter-nya adalah kode biasa, jadi harness yang dikompilasi dengan `-d:danger` tetap mencetak `ok - …` dan tetap
mengembalikan `1` saat gagal. Yang hilang hanya `assert`.

## Menjalankan program dan membaca exit code-nya

`nimony c -r` mengompilasi, menjalankan binernya, dan mencetak baris `FAILURE:` kalau programnya keluar
non-nol. Ia tidak meneruskan kodenya. Program yang berakhir dengan `quit 3` menghasilkan:

```
before
FAILURE: <build-dir>/nimcache/c/<hash>/<program-name>
```

dan `nimony c -r` itu sendiri keluar `1`. Biner yang disebutnya, dijalankan langsung, keluar `3`. Beda itu
penting saat test membedakan jenis kegagalan: driver-nya meratakan, binernya tidak.

Layout cache di pin itulah yang membuat path-nya bisa ditemukan. Binernya mendarat di `nimcache/c/<hash>/<program-name>` di direktori tempat build dijalankan, dengan program-name adalah nama berkas sumber tanpa `.nim`. Jangan mengunci hash-nya: compiler yang memilihnya. Skrip yang butuh exit code asli men-glob `nimcache/c/*/<program-name>` setelah compile biasa lalu menjalankan binary itu. Probe di Bab 21 memakai glob yang sama; di sini ia bedanya antara "ada yang gagal" dan "ini yang gagal".

## Verifier buku ini

`tools/verify-samples.sh` adalah gate yang dilalui sample setiap bab. Ia skrip bash sekitar seratus tiga puluh baris, dipin ke nimony 6.0.0, dan bentuknya adalah bentuk kontraknya:

- Ia menolak jalan di toolchain yang salah. `NIMONY_HOME` default-nya `~/.local/opt/nimony/6.0.0` (`tools/verify-samples.sh:27`), dan `nimony --version` harus dimulai dengan `PIN_VERSION`, yaitu `6.0.0` (`:26`, `:40-47`). Binary yang hilang, versi yang salah, atau `NIGHTLY.txt` yang hilang keluar `2` (`:33-38`, `:49-52`).
- Cek commit membaca `NIGHTLY.txt`, bukan checkout git. Archive tidak punya direktori `.git`, jadi baris `nimony-commit:` di `$NIMONY_HOME/NIGHTLY.txt` harus sama dengan `PIN`, `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff` (`:25`, `:54-58`). Ketidakcocokan keluar `2`. Header skrip (`:7-10`) menyebut tag `v6.0.0` dan berkas checksum archive, `tools/nimony-6.0.0.sha256`.
- Ia men-glob `samples/*/*.nim` (`:62`), jadi sample adalah berkas satu direktori di bawah `samples/`, dan direktori berisi berkas pendukung di sebelahnya adalah input, bukan sample, seperti plugin di Bab 19.
- Ia menjalankan setiap berkas dua kali dari root repo: `nimony c -r` (`run_one c`, `:97`) dan `nimony n -r` (`run_one n`, `:114`). Satu-satunya pengecualian adalah `samples/04-numbers-types-conversion/numbers.nim` di bawah `nimony n`, yang tercantum di `NATIVE_EXEMPT` (`:13-17`). Ia dicetak sebagai `SKIP n ... (exempt, see NATIVE_EXEMPT)` (`:108-111`). Backend native berhenti pada ekspresi overflow; backend C menjalankan berkas itu dan klaimnya berlaku di sana.
- Ia menulis setiap transkrip ke `tools/verify-samples.log`, satu blok per run, dengan header `===== <path> (<backend>, exit N) =====` (`:81-85`). Ia mencetak baris `PASS` atau `FAIL` per run, lalu dua baris `SUMMARY`, satu untuk `c` dan satu untuk `n` (`:127-128`). Skrip keluar `0` hanya kalau tidak ada kegagalan di kedua backend (`:129`), `1` kalau sample gagal, dan `2` untuk masalah toolchain (header, `:20`).

Itu seluruh kontraknya: satu berkas per bab di bawah `samples/`, tanpa argumen, tanpa flag, exit `0` kalau sukses, dan output yang bab cetak apa adanya di kedua backend. CI menjalankan skrip itu di job `book`, yang punya `timeout-minutes: 15` (`.github/workflows/ci.yml:63`). Job itu memanggil `./task check` (`.github/workflows/ci.yml:122`), dan `check` memverifikasi sample sebelum build (`task:67` menjalankan `bash tools/verify-samples.sh`), jadi sample yang hang adalah build yang gagal, bukan build macet.

Aturan yang mengikutinya membosankan dan mudah dilanggar: sample tidak boleh bergantung pada apa pun yang tidak
dibawa repo. Menulis berkas itu boleh asal ke direktori temp yang sample-nya bersihkan sendiri; sample Bab 21
melakukan tepat itu. Membaca path relatif ke direktori sample sendiri tidak boleh, karena working directory
verifier-nya adalah root.

## Nim 2 delta

*Apa yang Nim 2 lakukan:* `assert` dan `doAssert` ada di `system`, blok `static:` jalan saat compile-time,
`std/unittest` menyediakan `suite`/`test`/`check`, dan `var` di level modul bisa diubah dari routine mana pun.

*Apa yang Nimony lakukan:* `assert` adalah template di `std/assertions` dan harus diimpor; `doAssert` ada di modul
yang sama dan tidak dihapus `-d:danger` atau `-d:noAssertions`;
`static:` ditolak sebagai statement yang tidak didukung; tidak ada `unittest`, jadi harness-nya adalah proc dan
exit code; dan global mutable yang disentuh dari routine butuh parameter `var` atau `ptr`, blok
`{.cast(assumeSync).}:`, atau modul `{.feature: "assumeSync".}` — mendeklarasikan routine-nya `{.sync.}` tidak
cukup.

*Apa yang rusak kalau kamu mempertahankan kebiasaan lama:* `assert` tanpa import jadi `undeclared identifier`,
`static: assert` jadi `unsupported statement`, `import std / [unittest]` jadi `cannot open file`, dan `inc`
pertama pada global di dalam helper jadi error `unsynchronized access` yang tidak ada hubungannya dengan thread.

## Samples

`samples/23-testing/testing.nim`, dijalankan di pin 6.0.0. `nimony n -r` mencetak output yang sama:

```
nimony c -r samples/23-testing/testing.nim
```

Output yang diharapkan, yang dicetak verifier sample secara penuh:

```
ok - double of 4
ok - length of hello
ok - empty string
3 checks, 0 failed
```

Baris per baris: pemeriksaan pertama memanggil `func` yang meng-assert argumennya positif lalu menggandakannya;
yang kedua memeriksa panjang string; yang ketiga memeriksa panjang string kosong, kasus yang sering dilupakan test
suite; dan baris terakhir adalah hitungan yang dicetak driver sebelum `quit`. Programnya keluar `0`, dan itu yang
dibaca verifier.

## Cek

1. Impor hanya `std/syncio` lalu tulis `assert 1 == 1`. Harapan: `undeclared identifier: 'assert'`.
2. Tambahkan `std/assertions` dan buat assertion-nya gagal. Harapan: `[Assertion Failure] ` di stdout, exit `1`.
3. Jalankan program yang sama dengan `-d:danger`. Harapan: tidak ada output dari assertion, exit `0`.
4. Cetak `assertionsEnabled` tanpa flag dan dengan `-d:noAssertions`. Harapan: `true`, lalu `false`.
5. Taruh `inc counter` untuk `var` level modul di dalam proc. Harapan: error `unsynchronized access`.
6. Bungkus baris yang sama dengan `{.cast(assumeSync).}:`. Harapan: terkompilasi.
7. Tulis `static: assert 1 == 1`. Harapan: `unsupported statement: staticstmt`.
8. Tulis `when 1 + 1 != 3: {.error: "broke".}`. Harapan: build berhenti dengan pesan kamu dan nomor baris.
