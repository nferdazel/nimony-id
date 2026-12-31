---
appendix: D
title: Sources and references
job: Name the sources this book cites, in the form its own pages cite them, so a reader can check a claim at its source instead of trusting the page.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review:
editorial_pass:
samples: []
glossary_added: ["references", "daftar pustaka"]
---

# Sumber dan daftar pustaka

## Untuk apa lampiran ini

Sebuah kalimat di buku ini bersandar pada salah satu dari tiga hal: apa yang dilakukan compiler yang di-pin, apa
yang dulu dilakukan Nim 2, atau keputusan buku ini tentang bentuknya sendiri. Dua yang pertama bisa kamu periksa
sendiri dengan repositori dan satu unduhan. Yang ketiga tertulis di `OUTLINE.md` dan `ERRATA.md`. Lampiran ini
menyebut sumbernya sekali, supaya kamu yang meragukan satu halaman tidak perlu menebak dari mana halaman itu
datang.

## Cara buku ini mengutip

Klaim tentang bahasanya membawa path dan rentang baris, relatif terhadap akar repositori compiler di pin:
`doc/language.md:126-140`, `src/nimony/sem.nim:3935`, `lib/std/system.nim:118-154`. Alamat satu sitasi adalah
pohon berkas di commit itu, lalu path-nya, lalu rentangnya:

`https://github.com/nim-lang/nimony/blob/a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff/doc/language.md#L126-L140`

Compiler hanya mencetak bentuk pendeknya, `a02d1c5`. Hash lengkapnya ada di frontmatter setiap bab sebagai
`nimony_commit`, dan itulah yang dipakai di alamat-alamat ini.

Dua batasnya perlu disebut di halaman yang sama dengan konvensinya:

- Audit di edisi 0.6.3 memeriksa bahwa setiap path yang dikutip ada di `4ba90a7` dan setiap rentangnya jatuh di dalam
  berkasnya. Audit itu tidak memeriksa bahwa baris tersebut menopang kalimat yang mengutipnya. Itu tugas tabel
  probe `review.md` tiap bab, yang mencetak apa yang dijalankan dan apa yang keluar, satu baris per klaim.
- Audit ulang untuk edisi 6.0.0 (2026-12-31) memeriksa 506 sitasi `path:baris` yang unik di Bab 1 sampai 24 terhadap
  clone 6.0.0 (commit `a02d1c5`, bertanggal 2026-12-29). Tiga rentang jatuh di luar berkasnya: `src/hexer/cps.nim`
  (berkasnya 120 baris; logika delay kini ada di `src/hexer/coro_transform.nim`) dan `src/nimony/typeallowed.nim:218-235`
  (232 baris). Beberapa path bersifat ilustratif dan tidak ada di pohon compiler, dan `tools/verify-samples.sh` milik
  repositori buku ini, bukan compiler.
- Sitasi bukan kutipan. Buku ini memparafrase rujukannya dan mengutip compiler-nya. Jadi bukti sebuah bab adalah
  blok output dan sitasinya bersama-sama, tidak pernah sitasinya saja.

## Compiler yang di-pin

| Item | Nilai |
| --- | --- |
| Repositori | `https://github.com/nim-lang/nimony` |
| Commit | `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff`, bertanggal 2026-12-29 |
| Versi | `nimony 6.0.0`, seperti yang dilaporkan compiler-nya sendiri |
| Backend | `nimony c` dan `nimony n` sama-sama membangun dan menjalankan sample di commit ini; `numbers.nim` crash di `n` dan dikecualikan di verifier |
| Lisensi | MIT, berkas `license.txt` di commit itu |

Sumber di dalam pohon itu, diurutkan dari yang paling sering dipakai bab-bab. Hitungannya adalah sitasi
`path:baris` di edisi Inggris Bab 1 sampai 24, diambil 2026-12-31 dengan menghitung kemunculan `path:baris` di
`chapters/[0-2][0-9]-*/en.md`. Hitungannya bergerak selama bab-bab itu disunting, jadi hitung ulang sebelum rilis.

| Sumber | Apa itu | Di mana buku ini bersandar padanya |
| --- | --- | --- |
| `doc/language.md` | Referensi bahasa yang ikut dalam compiler; 159 sitasi | Deskripsi yang jadi titik awal hampir semua bab, sebelum sample atau probe membenarkan atau membetulkannya |
| `lib/std/system.nim` | `system`, termasuk hook yang jadi bahan `move` dan `=wasMoved`; 34 sitasi | Bab 3, 14 dan 20, dan keadaan setelah `move` yang diajarkan Bab 14 |
| `doc/differences.md` | Semua yang dihapus atau berubah dari Nim 2; 34 sitasi | Setiap kotak "Nim 2 delta", dan baris-baris Lampiran A |
| `src/nimony/contracts_fir.nim` | Analisis di balik definite assignment dan kontrak yang diperiksa; 30 sitasi | Bab 8, 15 dan 24 |
| `src/nimony/sem.nim` | Pass semantik; 25 sitasi | Saat sebuah bab menjelaskan penolakan yang tidak dijelaskan referensinya, seperti aturan `elif` di Bab 6 |
| `lib/std/syncio.nim` | Lapisan output yang dilewati `echo` dan `quit`; 21 sitasi | Baris `quit(msg)` di Bab 21, di mana pin menulis ke stdout dan 6.0.0 menulis ke stderr, seperti yang dikatakan `doc/stdlib.md` |
| `doc/plugins.md` | Antarmuka plugin; 11 sitasi | Bab 19 |
| `doc/porting.md` | Catatan porting untuk kode yang datang dari Nim 2; 7 sitasi | Bab 11, 15 dan 18 |

Path lain di sebuah bab muncul untuk satu pertanyaan dan disebut di tempat pertanyaan itu: `sizeof.nim` untuk
layout variant di Bab 12, `duplifier.nim` untuk pemeriksaan last usage di Bab 14, `tables.nim` untuk hash map di
Bab 20, `lib/std/unicode.nim` untuk rune di Bab 5. Kalau referensi dan compiler-nya tidak sependapat, babnya mengatakan
itu dan `ERRATA.md` menyimpan barisnya.

## Compiler host

| Item | Nilai |
| --- | --- |
| Compiler | Nim 2.4.4 (formula Homebrew `nim`, untuk probe); tarball sumber resmi `nim-2.4.4.tar.xz` menyediakan pohon `dist/` (Bab 2) |
| sha256 tarball sumber | `cbca6a1e440c2b76bd79ba0de4930c7095431609f916c99835a96eb9d67418f0` |
| Peran | Pembanding saja |

Nim 2.4.4 tidak pernah jadi sumber tentang apa yang dilakukan Nimony. Ia adalah compiler tempat pemeriksaan Nim 2 edisi ini dijalankan, dan yang pesannya dikutip bab-bab di sisi lain tiap baris. Tabel "Nim 2 delta" di Lampiran A masih memakai Nim 2.4.0 sebagai baseline, yaitu pembanding edisi 0.6.3; sebuah bab menyebutnya kalau edisi ini menjalankan ulang fakta di 2.4.4. Kalau keduanya berbeda, pin yang jadi jawaban dan compiler host hanya observasi.

## Issue di hulu

| Rujukan | Jenis | Yang dicatatnya |
| --- | --- | --- |
| `nim-lang/nimony#2985` | Issue, dibuka dan ditutup 2026-11-13 | `delay()` tanpa titik suspend setelahnya menabrak assert di `cps.nim`, bukan menghasilkan diagnostik |
| `nim-lang/nimony#2988` | Pull request, di-merge 2026-11-13 | Perbaikan `#2985`: assert-nya jadi diagnostik di call-site |

Bab 24 mengutip assert yang jadi soal issue itu, Lampiran A dan Lampiran C menyebut pasangannya, dan `review.md`
bab itu menyimpan reproduksinya. Di 6.0.0 input yang sama mendapat diagnostik (`src/hexer/coro_transform.nim:659`), jadi assert yang dikutip adalah yang dicetak pin 0.6.3, bukan yang dicetak compiler sekarang. Kedua tautannya hidup di `https://github.com/nim-lang/nimony/issues/2985` dan
`https://github.com/nim-lang/nimony/pull/2988`.

## Standar yang disebut di teks

IEEE 754 satu-satunya standar luar yang disebut namanya. Bab 4 mengatakan `float` dan `float64` mengikutinya dan
bahwa pengecualian IEEE tidak dilempar di pin; buku ini tidak mengutip satu pasal pun dari standar itu dan tidak
mematok revisinya. Di tempat yang sebenarnya bisa mengutip dokumen di luar repositori, babnya mengutip hal yang
benar-benar ditemui sample-nya: Bab 22 menyebut header C yang di-import — `<string.h>`, `<stdio.h>`,
`<sys/types.h>` — karena compiler-nya menulis deklarasi dari situ dan tanpa header sample-nya tidak akan link.

## Catatan buku ini sendiri

| Path di repositori ini | Isinya |
| --- | --- |
| `OUTLINE.md` | Kontrak buku ini: pembaca, pin, satu pekerjaan per bab, prasyarat, dan status tiap bab |
| `ERRATA.md` | Errata terbuka, watch list berisi batasan di pin, dan koreksi editorial pada bab yang sudah beku |
| `samples/` | Satu program per bab, dikompilasi dan dijalankan di pin; Lampiran B mencatat gate-nya |
| `chapters/NN-slug/review.md` | Tabel probe per klaim di belakang sebuah bab: apa yang dijalankan, output mentahnya, baris sumbernya |
| `reviews/2026-11-13-*.md` | Review seluruh buku di belakang `v0.1.21`: editorial, teknis, cakupan sample, cakupan listing, terminologi |
| `tools/verify-samples.sh` | Verifier yang dilewati setiap sample, dan satu-satunya hal yang buku ini sebut hijau |

## Lisensi

| Materi | Lisensi | Di mana dinyatakannya |
| --- | --- | --- |
| Teks buku ini, kedua edisi | CC BY-SA 4.0 | `LICENSE`, dan `https://creativecommons.org/licenses/by-sa/4.0/` |
| Kode di `samples/` dan di setiap listing | MIT | `LICENSE-CODE`, dan `https://opensource.org/license/mit` |
| Sumber dan output compiler yang dikutip | MIT, lisensi Nimony di 6.0.0 | Disebut dengan berkas dan barisnya di tiap kutipan; teks lengkapnya `license.txt` di commit itu |

Kutipan sumber ditulis dengan berkas dan baris supaya kamu bisa membandingkannya dengan commit-nya, dan output
compiler dikutip sebagai output. Keduanya tidak didistribusikan ulang di sini sebagai berkas.

## Cara halamannya dibangun

Kedua edisi dirender dari sumber yang sama lewat Quarto 1.10.19, versi yang ditolak diganti oleh build-nya, dengan
template Typst di `assets/typst/`. Toolchain untuk sample-nya adalah yang ada di Lampiran B. Halaman yang mencetak
nomor versi atau commit menyebutkannya di tempat yang penting, bukan di sini.
