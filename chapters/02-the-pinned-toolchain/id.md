---
chapter: 2
title: The Pinned Toolchain
job: Install the pinned release from its official archive, check the archive against the checksum in `tools/nimony-6.0.0.sha256`, compile and run a first program with `nimony c` and with `nimony n`, and say which backend each later sample uses.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/02-pinned-toolchain/hello.nim"]
glossary_added: ["pinned toolchain"]
---

# Toolchain yang Disematkan

Nimony sedang aktif dikembangkan, dan bahasa yang berubah tiap minggu akan diam-diam membatalkan buku mana pun
yang menyebut "Nimony" tanpa menyebut yang mana. Jadi buku ini menamai satu rilis dan satu commit — `6.0.0`,
commit `a02d1c5c4f8c`, dilaporkan compiler sebagai `6.0.0` — dan setiap pernyataan di dalamnya benar untuk rilis
itu, atau ditandai sebagai niat desain atau belum diverifikasi.

Bab ini memberimu compiler persis itu dari arsip resmi, lalu membuat satu program berjalan lewat kedua backend.
Bab ini juga menjelaskan satu jalan pintas yang terlihat masuk akal tetapi merusak build: mengompilasi Nimony dari
source dengan Nim dari package manager.

Lakukan bab ini sekali. Bab-bab berikutnya mengasumsikan path-nya sudah ada dan verifier melaporkan tidak ada
sample yang gagal.

## Pin adalah rilis dan commit

Arsip resmi untuk 6.0.0 ada di halaman rilis `nim-lang/nimony-website`. Rilisnya bernama
`nightly-6.0.0-a02d1c5c4`, dan daftar rilis menandainya sebagai yang terbaru. Repositori `nim-lang/nimony` punya
tag tetapi tidak punya rilis GitHub. Tag terbarunya adalah `v6.0.0`, tag beranotasi pada commit `a02d1c5c4f8c`.

Lima nilai mengidentifikasi pin, dan kamu sebaiknya memeriksanya setelah memasang:

| Apa | Nilai |
|---|---|
| rilis | `nightly-6.0.0-a02d1c5c4` di `nim-lang/nimony-website` |
| commit | `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff` (tag `v6.0.0`) |
| versi yang dilaporkan | `6.0.0 [macosx; arm64]` |
| arsip | `nimony-6.0.0-a02d1c5c4-macos_arm64.tar.xz` |
| sha256 arsip | `08e64da75fade440039fde60fe0bb4b3046e095478db871d307567ea5fed093f` |

Arsip dipublikasikan untuk macOS arm64, dan itulah satu-satunya build macOS yang diperiksa buku ini.

String versi adalah yang lebih lemah dari keduanya. Ia berasal dari source tree, jadi build tetangga bisa
melaporkan `6.0.0` sambil berperilaku berbeda. Arsip memberimu pengecekan yang lebih kuat: `NIGHTLY.txt`-nya
menyebut commit pada baris `nimony-commit:`. Anggap baris itu sebagai identitas, dan versi sebagai pemeriksaan
kewarasan.

## Pasang arsipnya

Unduh arsip ke folder baru yang kosong, lalu periksa checksum-nya:

```
mkdir -p ~/Downloads/nimony-6.0.0 && cd ~/Downloads/nimony-6.0.0
curl -LO https://github.com/nim-lang/nimony-website/releases/download/nightly-6.0.0-a02d1c5c4/nimony-6.0.0-a02d1c5c4-macos_arm64.tar.xz
shasum -a 256 nimony-6.0.0-a02d1c5c4-macos_arm64.tar.xz
# expect 08e64da75fade440039fde60fe0bb4b3046e095478db871d307567ea5fed093f
```

Berkas `tools/nimony-6.0.0.sha256` di repositori memuat nilai yang sama. Jika hash-nya berbeda, berhenti dan unduh
ulang.

Arsip itu membuka menjadi satu direktori `nimony/`. Buka ke folder baru, lalu pindahkan direktori itu ke path
pemasangan yang tetap. Path tujuan belum boleh ada:

```
mkdir unpacked && tar -xJf nimony-6.0.0-a02d1c5c4-macos_arm64.tar.xz -C unpacked
mkdir -p ~/.local/opt/nimony && mv unpacked/nimony ~/.local/opt/nimony/6.0.0
```

Pasang di tempat yang stabil. Toolchain di bawah direktori temp sistem tetap bekerja sampai macOS membersihkan
folder itu menurut jadwalnya sendiri, dan setelah itu verifikasimu ikut hilang. Path tetapnya adalah
`~/.local/opt/nimony/6.0.0`, dinamai sesuai rilis. Tambahkan direktori `bin`-nya ke `PATH`; contoh di buku ini
memanggil `nimony` dengan nama itu.

Periksa:

```
$ nimony --version
6.0.0 [macosx; arm64]
$ grep '^nimony-commit:' ~/.local/opt/nimony/6.0.0/NIGHTLY.txt
nimony-commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
```

## Build dari source (terverifikasi di 6.0.0, macOS arm64)

Arsip adalah jalur yang dipakai buku ini. Repositori source menjelaskan jalur lain. `doc/install.md:3` menyatakan
Nimony "must be built from source" dan meminta Nim 2.0 atau yang lebih baru, dan README membangun dengan `hastur`
(`README.md:23-28`). Edisi ini menjalankan jalur itu di pin ini, di macOS arm64, dengan Nim 2.4.4 sebagai host
seperti dijelaskan di bagian berikutnya:

```
git clone https://github.com/nim-lang/nimony.git
cd nimony
git checkout v6.0.0
nim c -r src/hastur/hastur build all
```

Build selesai dengan exit 0 setelah sekitar satu menit empat puluh detik. Ia menghasilkan empat belas tool di `bin/`,
di antaranya `nifler`, `nifler2` dan `nimony`. `nimony --version` mencetak `6.0.0 [macosx; arm64]`, dan program
hello-world berjalan di bawah `nimony c -r` maupun `nimony n -r`. Linux tidak di-build, jadi klaim untuk Linux tidak
dibuat di sini.

Jalur arsip tidak membutuhkan Nim di host dan tidak membutuhkan build. Hanya jalur source yang membutuhkannya.

## Jebakan: Nim dari package manager dalam build source

Pada pin sebelumnya, `4ba90a7`, `nim 2.4.0` dari Homebrew mengompilasi build tool Nimony lalu gagal di `nifler`:

```
compiler/ast2nif.nim(19, 42) Error: cannot open file: ../dist/checksums/src/checksums/sha1
FAILURE nim c ... -o:bin/nifler src/nifler/nifler.nim
```

Pada pin itu penyebabnya adalah packaging, bukan ketidakcocokan versi. `nifler` mengimpor `ast2nif.nim` dari
compiler host, dan modul itu membutuhkan pohon `dist/checksums` yang bersebelahan. Tarball Nim resmi menyertakan
pohon itu, sedangkan formula Homebrew tidak.

Jebakan ini masih berlaku di 6.0.0. `nim 2.4.4` dari Homebrew hanya memasang `bin`, `compiler`, `config`, `doc`,
`lib` dan `nim.nimble`, tanpa `dist/` di sebelah `compiler/`. Jalankan `build all` yang sama dengannya dan build gagal
di tool yang sama, dengan path sekarang berada di Cellar 2.4.4:

```
/opt/homebrew/Cellar/nim/2.4.4/nim/compiler/ast2nif.nim(19, 42) Error: cannot open file: ../dist/checksums/src/checksums/sha1
FAILURE nim c ... -o:bin/nifler src/nifler/nifler.nim
```

Menambahkan hanya `dist/checksums` memindahkan kegagalan ke `compiler/nifstreams.nim(30, 33)`, yang membutuhkan
`../dist/nimony/src/lib/nifpools`. Jadi di 6.0.0 dua pohon `dist/` yang hilang, bukan satu.

Build yang berhasil memakai binary Nim 2.4.4 yang sama, ditempatkan dalam tata letak direktori dari
`nim-2.4.4.tar.xz` resmi, yang menyertakan pohon `dist/`-nya. Binary-nya sama di kedua run (checksum sama); yang
berbeda hanya direktori di sekitarnya.

Mengapa ini penting: `build all` berhenti di tool pertama yang gagal (`src/hastur/builders.nim:259-262`), dan parser
`nifler2` dibangun setelah tool host, paling akhir (`src/hastur/builders.nim:263`). Build yang mati lebih awal tidak
punya parser yang bekerja. Perbaikannya tetap tarball resmi dengan tata letaknya, bukan sebuah flag.

## `nimony n` berfungsi di pin ini

`nimony --help` mencantumkan lima backend di 6.0.0 (`c`, `l`, `n`, `w`, `j`). Buku ini mengajarkan dua, `c` dan `n`,
dan backend native adalah yang dikira orang tidak ada. Di 6.0.0 pada
macOS arm64, backend itu ada. Arsip menyertakan `arkham` dan `nifasm` di `bin/`, dan backend native mengompilasi
serta menjalankan program hello di bawah ini:

```
$ nimony n -r hello.nim
hello, world
```

Buku ini menjalankan setiap sample lewat kedua backend. Satu-satunya pengecualian adalah
`samples/04-numbers-types-conversion/numbers.nim` di bawah `nimony n`, yang gagal dengan assertion arkham. Bab 4
menjelaskan kasus itu.

## Program pertamamu

```
import std/syncio

echo "hello, world"
```

```
$ nimony c -r hello.nim
hello, world
$ nimony n -r hello.nim
hello, world
```

Itulah seluruh alur yang dijalankan sisa buku: `c` mengompilasi, `-r` menjalankan hasilnya, dan perintah kedua
memberi jawaban yang sama lewat backend native. Dua detail patut diketahui sekarang, karena keduanya menjelaskan
kejutan di bab-bab berikutnya. `std/syncio` diimpor secara eksplisit, karena Nimony tidak memasukkan `echo` ke dalam
scope secara gratis. Dan `echo` menulis satu baris; Bab 5 membahas apa itu `string` pada pin ini, yang tidak seperti
yang diasumsikan kode Nim 2.

## Verifikasi seluruh buku, bukan hanya bab-mu

Buku menyimpan sample-nya di `samples/NN-slug/` dan membuktikannya dengan satu skrip, sehingga klaim di Bab 14 tidak
bergantung pada bab mana yang kebetulan kamu baca:

```
$ ./tools/verify-samples.sh
```

Skrip itu lebih dulu memeriksa toolchain. Ia membutuhkan binary di `~/.local/opt/nimony/6.0.0/bin/nimony`, versi
`6.0.0`, dan baris `nimony-commit:` di `NIGHTLY.txt` yang cocok dengan pin. Lalu ia mengompilasi dan menjalankan
setiap sample lewat `nimony c -r`, dan menjalankan setiap sample kecuali yang dikecualikan lewat `nimony n -r`. Ia
mencetak satu baris untuk setiap run:

```
PASS c samples/02-pinned-toolchain/hello.nim exit=0
PASS n samples/02-pinned-toolchain/hello.nim exit=0
```

Ia diakhiri dengan satu baris ringkasan untuk tiap backend:

```
SUMMARY c 24/24 passed, 0 failed
SUMMARY n 23/23 passed, 0 failed, 1 exempt
```

Jumlahnya dihitung untuk seluruh buku, jadi angkamu hanya cocok dengan ini jika checkout-mu memiliki sample yang
sama. Yang harus cocok adalah `0 failed`. Kode keluarnya `0` jika semua run lulus, `1` jika ada sample yang gagal,
dan `2` jika toolchain hilang atau bukan pin. Skrip menulis transkrip lengkap ke `tools/verify-samples.log`.

Satu batas yang jujur: verifier hanya membuktikan compile, run, dan exit code. Ia tidak membandingkan stdout. Jika
sebuah bab mengajarkan output yang bisa diamati, bab itu menyatakan output yang diharapkan dan pemeriksaan yang
membuktikannya.

## Sample

- `samples/02-pinned-toolchain/hello.nim` — dibuktikan oleh `tools/verify-samples.sh` di bawah `nimony c` dan
  `nimony n`.

## Cek

1. Jalankan `nimony --version`. Diharapkan: `6.0.0 [macosx; arm64]`. Lalu jalankan
   `grep '^nimony-commit:' ~/.local/opt/nimony/6.0.0/NIGHTLY.txt`. Diharapkan:
   `nimony-commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff`. Jika salah satu baris berbeda, arsipmu bukan yang benar.
   Unduh ulang dan bandingkan checksum-nya.
2. Jalankan `nimony c -r hello.nim`. Diharapkan: `hello, world`, exit `0`.
3. Jalankan `nimony n -r hello.nim`. Diharapkan: `hello, world`, exit `0`. Jika gagal dengan
   `arkham: command not found`, pemasanganmu belum lengkap; arsip memuat `bin/arkham`.
4. Jalankan `tools/verify-samples.sh` dari direktori selain folder buku, dengan path lengkapnya. Diharapkan: dua
   baris ringkasan yang sama seperti di atas.
