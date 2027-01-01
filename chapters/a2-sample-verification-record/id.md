---
appendix: B
title: The sample verification record
job: Record the exact command, pin and output format behind every code sample in this book, so a reader can reproduce a chapter's evidence instead of trusting the page.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: []
glossary_added: []
---

# Catatan verifikasi sample

## Untuk apa lampiran ini

Buku pemrograman adalah klaim tentang sebuah compiler. Buku ini membuat klaim itu dalam satu bentuk saja: setiap
sample di `samples/` dikompilasi dan dijalankan oleh satu skrip terhadap satu toolchain, dan sebuah bab tidak beku
sebelum run itu hijau. Lampiran ini adalah catatan arti "hijau", perintahnya, dan bentuk output-nya di pin — hal
yang sama yang dibutuhkan pembaca untuk memeriksa buku alih-alih memercayainya.

## Pin

| Item | Nilai |
| --- | --- |
| Compiler | `nimony` 6.0.0 |
| Commit | `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff` (2026-12-29) |
| Path toolchain | `~/.local/opt/nimony/6.0.0`, tetap; `$NIMONY_HOME` menimpanya dan diperiksa terhadap pin yang sama |
| Compiler host | Tidak ada untuk verifier, yang menjalankan arsip dan tidak butuh Nim di host. Pemeriksaan Nim 2 di edisi ini dijalankan di Nim 2.4.4 (Homebrew) |
| Backend yang dipakai | `nimony c` dan `nimony n`. Verifier menjalankan keduanya; `numbers.nim` ada di daftar `NATIVE_EXEMPT` dan dilewati di `n` |

Path-nya tetap dengan sengaja. Toolchain di direktori sementara, Nim dari Homebrew, atau checkout kedua dari commit
yang sama bukan pin: skrip menolak compiler yang versi atau commit-nya tidak cocok, dan menolaknya sebelum
mengompilasi apa pun.

## Perintahnya

Dari akar repositori buku:

```
./task verify            # atau: bash tools/verify-samples.sh
```

`./task check` menjalankan verifier yang sama lalu merender kedua edisi; itulah gerbang sebelum commit. Kedua
perintah mencari toolchain lewat `$NIMONY_HOME` dan jatuh ke `~/.local/opt/nimony/6.0.0`.

## Arti output-nya

Verifier membaca setiap `samples/*/*.nim`, mengompilasi masing-masing dengan `nimony c -r` lalu `nimony n -r` (di Linux, run `n` menambahkan `-d:useLibc`, karena backend native tidak bisa mengikat simbol libc tanpanya; lihat Bab 22), dan mencetak satu baris per sample dan backend, lalu
satu baris ringkasan untuk tiap backend. Sample di daftar `NATIVE_EXEMPT` mencetak baris `SKIP n` beserta alasannya, dan skip bukan kegagalan:

```
toolchain ~/.local/opt/nimony/6.0.0/bin/nimony 6.0.0 pin a02d1c5 (tag v6.0.0)
PASS c samples/02-pinned-toolchain/hello.nim exit=0
PASS n samples/02-pinned-toolchain/hello.nim exit=0
...
SUMMARY c 24/24 passed, 0 failed
SUMMARY n 23/23 passed, 0 failed, 1 exempt
```

Tiga exit code, dan ketiganya tidak bisa ditukar:

- **0** — semua sample kompil dan jalan.
- **1** — ada sample yang gagal; baris yang gagal menyebut sample-nya dan exit code-nya.
- **2** — toolchain tidak ada atau bukan pin. Ini bukan putusan tentang sample, dan ringkasan yang tampak hijau
  mustahil: skrip berhenti sebelum mengompilasi.

**Exit code sample adalah seluruh putusannya.** Output yang diharapkan sebuah bab dicocokkan dengan blok yang
tercetak di bab itu, byte per byte, oleh editor dan independen oleh reviewer; verifier sendiri hanya menilai status
exit, karena nilai tercetak yang sekadar masuk akal justru hal yang tidak boleh diterima buku.

Cakupan gate ini perlu disebut di tarikan napas yang sama: ia menjalankan satu program per berkas sample — 24 berkas untuk
23 bab yang punya kode — bukan setiap listing yang tercetak di halaman, jadi run hijau
berarti program-program itu kompil dan keluar 0, bukan bahwa setiap blok di buku ini akan begitu.

Satu akibat `nimony c -r` penting saat membaca exit code mana pun di buku ini: driver mengubah exit non-nol anak
jadi `1` dan mencetak `FAILURE: <path biner>`, sementara biner hasil kompilasi menyimpan kode yang sebenarnya. Bab
yang mengajarkan status exit tertentu mengatakan bahwa status itu datang dari biner di `nimcache/c/<hash>/main`,
bukan dari driver. Temuan itu ada di Bab 23.

## Run di 6.0.0

Verifier dijalankan dua kali berturut-turut pada 2026-12-31, di macOS arm64, dengan toolchain di
`~/.local/opt/nimony/6.0.0`. Kedua run mencetak baris yang sama dan dua ringkasan yang sama. Output di bawah adalah
run kedua, dengan direktori home disingkat jadi `~`.

```
toolchain ~/.local/opt/nimony/6.0.0/bin/nimony 6.0.0 pin a02d1c5 (tag v6.0.0)
PASS c samples/02-pinned-toolchain/hello.nim exit=0
PASS n samples/02-pinned-toolchain/hello.nim exit=0
PASS c samples/03-values-names-mutability/values.nim exit=0
PASS n samples/03-values-names-mutability/values.nim exit=0
PASS c samples/04-numbers-types-conversion/numbers.nim exit=0
SKIP n samples/04-numbers-types-conversion/numbers.nim (exempt, see NATIVE_EXEMPT)
PASS c samples/05-strings/strings.nim exit=0
PASS n samples/05-strings/strings.nim exit=0
PASS c samples/06-branching/branching.nim exit=0
PASS n samples/06-branching/branching.nim exit=0
PASS c samples/07-loops-ranges/loops.nim exit=0
PASS n samples/07-loops-ranges/loops.nim exit=0
PASS c samples/08-procedures/procedures.nim exit=0
PASS n samples/08-procedures/procedures.nim exit=0
PASS c samples/09-overloading/overloading.nim exit=0
PASS n samples/09-overloading/overloading.nim exit=0
PASS c samples/10-arrays-sequences-tuples/collections.nim exit=0
PASS n samples/10-arrays-sequences-tuples/collections.nim exit=0
PASS c samples/11-objects-enums-distinct/objects.nim exit=0
PASS n samples/11-objects-enums-distinct/objects.nim exit=0
PASS c samples/12-sum-types-case/sumtypes.nim exit=0
PASS n samples/12-sum-types-case/sumtypes.nim exit=0
PASS c samples/13-references-pointers-nil/refs.nim exit=0
PASS n samples/13-references-pointers-nil/refs.nim exit=0
PASS c samples/14-ownership-borrow/ownership.nim exit=0
PASS n samples/14-ownership-borrow/ownership.nim exit=0
PASS c samples/15-errors-as-values/errors.nim exit=0
PASS n samples/15-errors-as-values/errors.nim exit=0
PASS c samples/15-errors-as-values/result.nim exit=0
PASS n samples/15-errors-as-values/result.nim exit=0
PASS c samples/16-modules-visibility/modules.nim exit=0
PASS n samples/16-modules-visibility/modules.nim exit=0
PASS c samples/17-generics-concepts/generics.nim exit=0
PASS n samples/17-generics-concepts/generics.nim exit=0
PASS c samples/18-templates-compiletime/templates.nim exit=0
PASS n samples/18-templates-compiletime/templates.nim exit=0
PASS c samples/19-plugins-nif/plugins.nim exit=0
PASS n samples/19-plugins-nif/plugins.nim exit=0
PASS c samples/20-stdlib/stdlib.nim exit=0
PASS n samples/20-stdlib/stdlib.nim exit=0
PASS c samples/21-files-processes/files.nim exit=0
PASS n samples/21-files-processes/files.nim exit=0
PASS c samples/22-cinterop/cinterop.nim exit=0
PASS n samples/22-cinterop/cinterop.nim exit=0
PASS c samples/23-testing/testing.nim exit=0
PASS n samples/23-testing/testing.nim exit=0
PASS c samples/24-passive-procs/passive.nim exit=0
PASS n samples/24-passive-procs/passive.nim exit=0
SUMMARY c 24/24 passed, 0 failed
SUMMARY n 23/23 passed, 0 failed, 1 exempt
```

Dua puluh empat berkas sample untuk dua puluh tiga bab. Bab 1 tidak punya sample. Bab itu yang mengatakan apa itu
Nimony, dan sample di sana berarti harus jalan sebelum pembaca punya toolchain. Bab 15 punya dua berkas, karena
operator `?` dari `std/result` punya sample sendiri.

## Bab mana di belakang sample mana

| Bab | Sample | Catatan |
| --- | --- | --- |
| 2 | `samples/02-pinned-toolchain/hello.nim` | Membuktikan build dan run, bukan apa pun tentang bahasanya. |
| 3 | `samples/03-values-names-mutability/values.nim` | |
| 4 | `samples/04-numbers-types-conversion/numbers.nim` | Wrap adalah poin ajarnya, jadi sample-nya menjalankan wrap. |
| 5 | `samples/05-strings/strings.nim` | |
| 6 | `samples/06-branching/branching.nim` | |
| 7 | `samples/07-loops-ranges/loops.nim` | |
| 8 | `samples/08-procedures/procedures.nim` | |
| 9 | `samples/09-overloading/overloading.nim` | |
| 10 | `samples/10-arrays-sequences-tuples/collections.nim` | |
| 11 | `samples/11-objects-enums-distinct/objects.nim` | |
| 12 | `samples/12-sum-types-case/sumtypes.nim` | |
| 13 | `samples/13-references-pointers-nil/refs.nim` | |
| 14 | `samples/14-ownership-borrow/ownership.nim` | |
| 15 | `samples/15-errors-as-values/errors.nim` | |
| 15 | `samples/15-errors-as-values/result.nim` | Berkas kedua Bab 15: operator `?` dari `std/result`. |
| 16 | `samples/16-modules-visibility/modules.nim` | Salah satu dari dua sample multi-berkas (Bab 16 dan 19): modul pendukungnya ada di `support/`. |
| 17 | `samples/17-generics-concepts/generics.nim` | |
| 18 | `samples/18-templates-compiletime/templates.nim` | |
| 19 | `samples/19-plugins-nif/plugins.nim` | Plugin-nya ada di `deps/shape` dan dibangun selama run. |
| 20 | `samples/20-stdlib/stdlib.nim` | |
| 21 | `samples/21-files-processes/files.nim` | Membuat direktori sementara, membaca dan menulis berkas, dan menjalankan subproses. |
| 22 | `samples/22-cinterop/cinterop.nim` | Sengaja satu berkas, tanpa `{.compile.}` dan tanpa callback: bentuk callback jadi prosa di Bab 22 karena hanya diukur dengan clang. |
| 23 | `samples/23-testing/testing.nim` | |
| 24 | `samples/24-passive-procs/passive.nim` | Satu berkas. Thread utama mencetak, dan rendezvous dua worker di `std/threadpool` berjalan di antaranya (`initPool(2)`, `spawn`). |

`review.md` di samping teks setiap bab menyimpan tabel probe per klaim yang berdiri di belakang sample-sample ini:
apa yang dijalankan, output mentahnya, dan baris sumber Nimony untuk hal yang output mentahnya saja tidak bisa
jelaskan.

## Menambah sample

Sample baru adalah satu berkas, `samples/NN-slug/nama.nim`, dengan output yang diharapkan tercetak di bagian
**Samples** bab itu dan diulang di catatan review. Ia dibuktikan oleh perintah yang sama, dan barisnya bergabung ke
blok output di atas. Satu sample dikecualikan dari backend `n`, yaitu `numbers.nim`, dan alasannya ada di daftar
`NATIVE_EXEMPT` milik verifier serta di `ERRATA.md`. Pengecualian itu bukan lulus: run `c`-nya tetap dihitung.
Tidak ada bab yang beku di atas sample yang dijalankan dengan tangan.
