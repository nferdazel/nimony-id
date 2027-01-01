---
chapter: 21
title: Files, Processes, and the Outside World
job: Read and write files, read arguments and environment, return exit codes, and run a subprocess.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: [samples/21-files-processes/files.nim]
glossary_added: [Path, process exit code, poEvalCommand, poUsePath, environment variable, temp directory]
---

# Berkas, Proses, dan Dunia di Luar

## Untuk apa bab ini

Setiap program sampai titik ini masih kotak tertutup: ia membaca literal-nya sendiri, menghitung, lalu mencetak.
Itu demonstrasi, bukan alat. Bab ini adalah tempat program mulai menyentuh hal-hal yang hidup lebih lama
daripadanya — berkas di disk, argumen yang dipakai saat ia dijalankan, environment yang ia warisi, exit code yang
ia kembalikan ke apa pun yang menjalankannya, dan program lain yang ia jalankan sendiri.

Dua aturan menata seluruh bab. Apa pun yang menjangkau ke luar proses bisa gagal, dan compiler memaksa kamu
mengatakannya: hampir semua routine di sini ditandai `{.raises.}`, jadi panggilan tanpa `try` adalah compile error,
bukan kejutan saat jalan. `execShellCmd` adalah pengecualian yang kamu temui nanti, dan ia melaporkan kegagalan
meluncurkan sebagai `-1`. Dan path punya tipenya sendiri di pin, bukan string berisi garis miring, dan di situlah
program Nim 2 yang ditulis terhadap `os` berhenti ter-compile.

## Satu berkas, dibaca dan ditulis utuh

Pasangan terkecil yang berguna adalah `writeFile` dan `readFile` (`lib/std/syncio.nim:629`, `:616`). Keduanya
`{.raises.}`, dan itu compiler yang memberitahumu kebenaran tentang disk:

```nim
import std / [syncio]

try:
  writeFile("note.txt", "first\n")
  echo readFile("note.txt").len
except ErrorCode as e:
  echo "failed: ", e
```

Itu mencetak `6`: lima karakter plus newline. Kegagalannya adalah nilai dari enum yang sama dengan yang diajarkan
Bab 15, bukan objek exception; berkas yang tidak ada masuk sebagai `IOError`, begitu juga pembacaan yang
diarahkan ke direktori alih-alih berkas. `readFile` tidak punya pemeriksaan "apakah ada" di dalamnya, dan tidak
butuh.

`writeFile` kedua ke nama yang sama menggantikan berkas itu. Ia tidak pernah menambahkan, dan tidak pernah
menggabungkan: setelah `writeFile("t.txt", "first version\n")` lalu `writeFile("t.txt", "second\n")`, `readFile`
mengembalikan `second`. Itu layak diketahui sebelum kamu memakai `writeFile` di dalam loop lalu bertanya-tanya ke
mana baris-baris sebelumnya pergi.

Menambahkan butuh handle berkas eksplisit dan mode buka (`lib/std/syncio.nim:456`):

```nim
var f: File
discard open(f, "note.txt", fmAppend)
f.writeLine("third")
close(f)
```

`open` dalam bentuk itu mengembalikan `bool` dan tidak raise. Sisi baca dari tipe yang sama punya dua bentuk:
`readLine(f, s: var string): bool` mengembalikan apakah satu baris terbaca (`lib/std/syncio.nim:546`), dan itulah
cara menghitung baris tanpa tahu ukuran berkas; `readAll(f)` mengembalikan semua yang tersisa
(`lib/std/syncio.nim:600`), dan ia `{.raises.}` sementara pasangan `readLine` tidak. `getFileSize`
(`lib/std/os.nim:540`) dan `fileExists` adalah dua ketukan di sisi berkas yang tidak membukanya.

Satu overload `open` adalah jebakan. `open(filename, mode)` — bentuk yang mengembalikan `File` alih-alih mengisi
`var` — tidak raise pada berkas yang tidak ada: ia mencetak `cannot open: missing.txt` lalu mengakhiri program
dengan exit code `1` (`lib/std/syncio.nim:489-499`). Docstring di atasnya masih bilang ia melempar `IOError`, dan
baris yang seharusnya melakukan itu dikomentari dengan `TODO` di sebelahnya. Baca body-nya, bukan docstring-nya:
bentuk yang quit itu bukan bentuk yang kamu mau di dalam `try`.

## Path bukan string

Di pin, path punya tipe, `Path`, dibangun dengan `path("...")` dan dikembalikan jadi string dengan `$`
(`lib/std/paths.nim:26`, `:30`). Gabungkan dua dengan `/`, bongkar satu dengan `extractFilename` atau `splitFile`,
dan selesaikan yang relatif terhadap working directory dengan `absolutePath` (`lib/std/paths.nim:54`, `:208`,
`:309`). Tipenya bukan hiasan. `echo somePath` ditolak, karena sebelas overload `write` dari Bab 20 tidak
punya `Path` di dalamnya, sementara `echo $somePath` mencetak; konversinya eksplisit dengan sengaja, sebab path
adalah data tentang filesystem, bukan teks yang ingin dibaca.

API-nya terbelah di dua modul, dan belahannya tidak simetris:

- mutator ada di `std/files` dan menerima `Path`: `removeFile`, `copyFile`, `moveFile`, `tryRemoveFile`
  (`lib/std/files.nim:101`, `:222`, `:297`, `:81`); `std/dirs` me-re-export kedua penghapus itu
  (`lib/std/dirs.nim:15`), jadi modul yang sudah mengimpor `dirs` mencapainya tanpa impor kedua;
- predikat ada di `std/os` dan menerima `string` atau `Path`: `fileExists`, `dirExists`.
  Bentuk `string`-nya ada di `lib/std/private/oscommons.nim:111`, `:141`; bentuk `Path`-nya ada di
  `lib/std/files.nim:48` dan `lib/std/dirs.nim:32`, dan `lib/std/os.nim:17` me-re-export keduanya;
- operasi direktori ada di `std/dirs` dan menerima `Path`: `createDir`, `removeDir`
  (`lib/std/dirs.nim:54`, `:331`).

Jadi `fileExists(somePath)` dan `fileExists($somePath)` sama-sama ter-compile di bawah `std/os`, karena predikatnya
menerima kedua tipe, sementara `removeDir(somePath)` menginginkan `Path` dan menolak string. Dua modul, dua konvensi,
dan compiler tetap tidak akan membiarkan kamu salah tebak diam-diam: operasi direktori yang diberi string adalah
type mismatch, dan predikat adalah satu-satunya tempat kedua penulisan diterima.

`tryRemoveFile` perlu paragraf sendiri. Ia mengembalikan `ErrorCode`, jadi panggilan telanjang adalah
``expression of type `ErrorCode` must be discarded``, dan nilai berhasilnya adalah anggota enum `Success`
(`lib/std/files.nim:81-99`). Discard saat kamu hanya ingin mencoba, atau bandingkan saat alasannya penting.
`removeFile` adalah operasi yang sama dengan kontrak `try` sebagai gantinya, dan ia memperlakukan berkas yang tidak
ada sebagai tidak ada urusan (`lib/std/files.nim:101-108`): langkah pembersihan tidak butuh pemeriksaan keberadaan,
juga tidak butuh `NameNotFound` yang ditangkap.

Kerja sementara tinggal di direktori sementara. `createTempDir(prefix, suffix)` mengembalikan `Path` di bawah
direktori temp sistem; `createTempFile` mengembalikan tuple `(File, Path)` yang handle-nya sudah terbuka dan
kontrak terdokumentasinya adalah kamu menutup handle dan menghapus path-nya (`lib/std/tempfiles.nim:121`; kontrak catatannya di `:133-134`); `genTempPath` memberi namanya tanpa membuat apa pun (`:90`). Sample yang menulis di sebelah
repository meninggalkan sampah; sample yang menulis ke direktori sementara menghapusnya di akhir dan aman
dijalankan dua kali.

Satu ambiguitas layak diketahui sebelum kamu menemuinya: mengimpor `dirs` dan `paths` bersama memberi dua
`getCurrentDir`, satu di tiap modul (`lib/std/dirs.nim:466`, `lib/std/paths.nim:275`), dan panggilannya lalu
`ambiguous call: 'getCurrentDir'`. Sebut modulnya, atau impor hanya yang kamu pakai. Keduanya mengembalikan tipe
yang sama; compiler sekadar tidak mau memilih untuk kamu.

## Argumen masuk sebagai daftar

`paramCount` dan `paramStr` adalah pasangan primitifnya (`lib/std/cmdline.nim:268`, `:261`), dan
`commandLineParams` mengembalikannya sebagai `seq[string]` (`lib/std/cmdline.nim:272`). Ketiganya ikut `std/os`,
yang me-re-export modulnya (`lib/std/os.nim:11`).

Daftar itu adalah argument vector, bukan string yang perlu dipecah: argumen yang berisi spasi masuk sebagai satu
elemen, dan argumen kosong masuk sebagai string kosong. Menjalankan probe dengan `one "two three" ""` mencetak
`[one]`, `[two three]`, `[]` dari `paramStr`, dan tiga yang sama dari `commandLineParams`. Tidak ada quoting yang
harus benar dan tidak ada shell yang terlibat, karena shell sudah menyelesaikan kerjanya sebelum program kamu mulai.

`commandLineParams` adalah `seq`, artinya ia tidak bisa dicetak `echo` dengan alasan yang Bab 20 berikan:
cetak elemennya di loop, bukan sequence-nya.

Nama lain di modul itu tidak seperti yang diharapkan pembaca. `getAppFilename` mengembalikan executable yang
sedang jalan (`lib/std/os.nim:158-163`), dan di pin itu berkas di dalam `nimcache` — `nimcache/c/<hash>/<program-name>` di `nimony c` dan `nimcache/n/<hash>/<program-name>` di `nimony n` (di probe, nama program-nya `main`), bukan path sumber yang kamu compile. Pakai ia untuk tahu prosesnya apa, jangan untuk menemukan berkas
yang bersebelahan dengan sumber kamu. `getAppDir` adalah direktori yang sama dengan nama lain
(`lib/std/os.nim:167`).

## Environment yang kamu warisi

`getEnv` total dan menerima default, `existsEnv` menjawab pertanyaan, dan `putEnv`/`delEnv` adalah penulisannya
(`lib/std/envvars.nim:142`, `:169`, `:185`, `:227`). Pembacaannya tidak pernah raise; kedua penulisan raise, jadi
keduanya tempatnya di `try` seperti semua yang mengubah state di luar proses. `envPairs` mengiterasi seluruh
environment (`lib/std/envvars.nim:254`), dan itu cara jujur menjawab "apa yang kamu warisi" alih-alih menebak nama
variabel.

Variabel yang kamu set dengan `putEnv` sampai ke proses anak yang dijalankan `std/osproc`. Probe yang men-set
`NIMONY_CHILD` lalu menjalankan `/usr/bin/env` lewat `execCmdEx` melihat nilainya, di `c` maupun `n`. `execShellCmd`
tidak: di program yang sama tempat `getEnv` mengembalikan `seen42`, shell anaknya mencetak `v=` kosong. `execShellCmd`
memberi anaknya `posix_environ` (`lib/std/os.nim:510-520`), yaitu `nimEnviron`, blok yang diterima `main` saat mulai
(`lib/std/posix/posix.nim:281-282`). `putEnv` tidak pernah menulis blok itu: ia memperbarui tabel `std/envvars`, dan di
`c` juga salinan libc lewat `setenv` (`lib/std/envvars.nim:200-205`, `:224`). `execCmdEx` membangun environment anak
dari tabel itu lewat `envPairs` (`lib/std/osproc.nim:168-173`, `:361`). Jadi kalau anak harus melihat sebuah nilai, jalankan lewat `execCmdEx` dan
cek apa yang dilihat anak itu dengan probe.

## Exit code bagian dari antarmuka

Sebuah program mengatakan dua hal saat berakhir: apa yang ia cetak, dan apa yang ia kembalikan. `quit(value: int)`
mengatur yang kedua (`lib/std/syncio.nim:577`); program yang berakhir dengan `quit(3)` keluar dengan status `3`.
Bentuk string-nya yang jadi jebakan: `quit(msg)` mencetak pesannya ke **stderr** lalu keluar `1`
(`lib/std/syncio.nim:595`; indeks stdlib, `doc/stdlib.md:274`, mengatakan hal yang sama), dan `quit(msg, errorcode)`
mencetak ke stderr lalu keluar dengan kode kamu (`lib/std/syncio.nim:586`). Edisi 0.6.3 buku ini mengatakan pesannya
pergi ke stdout. Di 6.0.0 ia pergi ke stderr, jadi skrip wrapper yang hanya membaca stdout tidak akan menemukan
pesannya.

Di belakang driver, exit nonzero dilaporkan sebagai langkah build yang gagal: `nimony c -r` mencetak
`FAILURE: nimcache/c/<hash>/<program-name>` dan melaporkan gagal, tanpa menyebut kode kamu. Baris itu milik driver, bukan
kodemu, dan itulah sebabnya probe yang sengaja gagal terlihat seperti build rusak sampai kamu membaca output di
atasnya.

Dari sisi lain, `execShellCmd` mengembalikan exit status perintah shell yang ia jalankan (`lib/std/os.nim:470`; statusnya dibaca di `:531`), jadi `execShellCmd("exit 5")` adalah `5`. Ia mewarisi stream kamu, jadi output anak muncul tanpa
ditangkap, dan itu pilihan yang tepat ketika anaknya adalah tujuannya — formatter, test runner — bukan data yang
ingin kamu periksa. Ia juga satu-satunya routine di bab ini yang tidak raise ketika peluncurannya sendiri gagal. Jika proses tidak bisa
dimulai (panggilan `fork` atau `posix_spawn` gagal), jawabannya `-1` (`lib/std/os.nim:522-525`). Shell yang sudah
mulai tetapi tidak menemukan perintahnya mengembalikan `127`: `execShellCmd("nosuchcmd")` adalah `127`, dan probe
mengonfirmasinya. Cabang `-1` hanya dibaca dari sumber, karena probe tidak bisa membuat `fork` gagal.

## Menjalankan program lain

`std/osproc` adalah modul untuk anak yang ingin kamu ajak bicara, dan default-nya hal pertama yang harus dipahami.
`execProcess(command, args = [...])` terlihat seperti panggilan langsung, tapi options default-nya termasuk
`poEvalCommand` (`lib/std/osproc.nim:870-874`; set-nya di `:873-874`), dan command line yang dievaluasi shell tidak
bisa sekaligus menerima daftar argumen. Kombinasi yang terlihat alami karena itu assert saat jalan, dengan pesan `` `args` has to be empty when using poEvalCommand. `` (`lib/std/osproc.nim:354`). Perbaikannya adalah memberi options eksplisit, dan dua bentuk yang
berguna:

```nim
try:
  let printed = execProcess("/usr/bin/printf", args = ["%s|", "a b", "c"],
                            options = {poUsePath})
  echo printed

  let (noise, code) = execCmdEx("/bin/sh -c 'echo err 1>&2; exit 7'")
  echo noise.len, " ", code
except ErrorCode as e:
  echo "failed: ", e
```

Yang pertama mengirim argument vector: tiap elemen adalah satu entri `argv`, jadi `a b` tetap satu argumen. Yang
kedua mengevaluasi baris shell, melipat stderr ke stdout — karena itulah `poStdErrToStdOut` ada di set default (`lib/std/osproc.nim:891`) —
dan mengembalikan exit code di samping output. Output-nya berakhir dengan newline, jadi `echo noise` mencetak baris
kosong setelahnya; cetak panjang, perbandingan, atau baris pertamanya saja.

Perintah yang tidak ada bukan error code dari program kamu: shell yang melaporkannya, `execCmdEx` mengembalikan
status `127` dan pesannya sebagai output. Anak yang gagal karena alasannya sendiri mengembalikan kodenya sendiri,
dan perbedaan antara "kamu tidak bisa menjalankannya" dan "ia jalan lalu gagal" adalah exit status dan tidak ada
yang lain.

Ketika output-nya besar atau datang perlahan, bongkar prosesnya: `startProcess` (`lib/std/osproc.nim:339`),
`inputStream` dan `outputStream`, lalu `readLine` selagi ia jalan dan `waitForExit` di akhir
(`lib/std/osproc.nim:446`). `peekExitCode` menjawab `-1` selama anak masih jalan (`:491`), dan begitulah loop yang
membaca output dan loop yang tidak boleh memblokir tetap terpisah. `readLines(p)` adalah kemudahan yang melakukan
keduanya dan mengembalikan `(seq[string], int)` (`lib/std/osproc.nim:863`). Dengan `poParentStreams` alih-alih
options penangkap, anak menulis langsung ke terminal kamu dan tidak ada yang perlu dibaca
(`lib/std/osproc.nim:53`; pemakaiannya di `:271` dan `:317`).

Semua di bagian ini `{.raises.}`, dan tag pada deklarasinya menjelaskan kenapa: memulai proses adalah efek, dan
`fork` yang gagal, executable yang tidak ada, atau pipe yang mati semuanya masuk sebagai `ErrorCode`. Bungkus
panggilannya, bukan loop-nya.

## Nim 2 delta

*Apa yang Nim 2 lakukan:* `import std/os` memberimu `removeFile(file: string)`, yang diam saja ketika berkas tidak
ada — ia jalan sampai selesai pada path yang tidak eksis. `std/files` yang menerima path sudah ada, tapi bentuk
string selalu dalam jangkauan.
*Apa yang Nimony lakukan:* `std/os` tidak lagi membawa `removeFile`; sekarang `std/files.removeFile(file: Path)`
dan ia `{.raises.}` (`lib/std/files.nim:101`), dengan `tryRemoveFile` mengembalikan alasannya sebagai `ErrorCode`.
Ia masih toleran pada berkas yang tidak ada (`lib/std/files.nim:104-108`), jadi yang berubah adalah modul dan tipenya,
bukan toleransinya. Predikatnya tetap di `std/os` dan menerima `string` atau `Path` (`lib/std/os.nim:17`), jadi
panggilan `fileExists` dari Nim 2 ter-compile tanpa perubahan. Kebiasaan exit code-nya sama di kedua sisi: `quit(msg)` menulis ke stderr di pin (`lib/std/syncio.nim:595`) dan di Nim 2.4.4 (`system.nim:2677`), jadi skrip yang membaca pesannya dari stdout tidak mendapat apa-apa.
*Apa yang rusak kalau kamu pertahankan kebiasaannya:* `removeFile("x.txt")` menjadi
`undeclared identifier: 'removeFile'` dengan hanya `std/os` yang diimpor, dan setelah impornya diperbaiki, string-nya
type mismatch sampai jadi `path("x.txt")`. Kebiasaan mengabaikan hasilnya juga jadi compile error, karena
`ErrorCode` tidak bisa di-discard diam-diam.

## Samples

`samples/21-files-processes/files.nim`, dijalankan di pin 6.0.0. Ia mencetak output yang sama di bawah `nimony c -r`
dan `nimony n -r`:

```
nimony c -r samples/21-files-processes/files.nim
```

Output yang diharapkan, yang dicetak verifier sample secara penuh:

```
6
second

13
2
13
true false
Success
false
fallback
visible
false
0
a b|c|

4 7
```

Baris demi baris: panjang `first\n` (`6`); seluruh berkas setelah `writeFile` kedua, yang menggantikannya (`second`,
lalu baris kosong yang ditambahkan `echo` setelah string yang sudah berakhir dengan newline); panjang setelah
menambahkan `third\n` (`13`); jumlah baris dari loop `readLine` (`2`); `getFileSize` (`13`); keberadaan sebelum dan
sesudah penghapusan (`true false` lalu `Success`, `false`); fallback dari variabel yang tidak di-set (`fallback`),
nilai yang di-set (`visible`), dan jawaban setelah dihapus (`false`); tidak ada argumen di bawah verifier (`0`);
argument vector yang dipertahankan anak (`a b|c|`, dengan newline yang `execProcess` tambahkan setelahnya); dan
stderr yang digabung plus exit code dari anak shell (`4 7`).

## Cek

1. Tulis `"alpha\n"` ke sebuah berkas, baca kembali, dan cetak `true` ketika panjangnya `6`. Harapan: `true`.
2. Panggil `readFile` pada nama yang kamu tahu tidak ada, tanpa `try`. Harapan: compile error yang menyebut
   `.raises`, sebelum apa pun jalan.
3. Sekarang panggil di dalam `try`. Harapan: `ErrorCode` yang tertangkap tercetak sebagai `IOError`.
4. Jalankan binary kamu dengan `one "two three"` dari shell dan cetak tiap `paramStr(i)` di dalam kurung. Harapan:
   `[one]` dan `[two three]`, dua baris.
5. Set `BOOK21_VALUE`, jalankan `/usr/bin/env` lewat `execCmdEx`, dan cari nilainya di output. Harapan: nilainya
   muncul di output anak.
6. Jalankan `quit(7)` di akhir program. Harapan: driver melaporkan `FAILURE` dan exit status binary-nya sendiri
   `7` ketika kamu jalankan langsung.
