---
chapter: 24
title: Passive Procs and Concurrency
job: Suspend and resume work with passive procs, the single mechanism standing in for both async and threaded procedures, and state the scheduling limit instead of implying parallelism.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: [samples/24-passive-procs/passive.nim]
glossary_added: [passive proc, continuation, park, scheduler, state function, trampoline]
---

# Passive Proc dan Concurrency

## Untuk apa bab ini

Nimony punya satu mekanisme untuk pekerjaan yang berhenti sejenak: pragma `.passive`. Passive proc dikompilasi
jadi state machine yang bisa berhenti di titik pilihan, menyerahkan nilai balik ke siapa pun yang menjalankannya,
dan melanjutkan nanti dari baris yang sama dengan local-nya utuh. Tidak ada `async` dan tidak ada `await`:
halaman differences mengatakannya lugas, "instead of `async` write `passive`" (`doc/differences.md:8-11`), dan
halaman design menaruh passive proc di tempat Nim 2 menaruh async sekaligus thread procedure
(`doc/design.md:93-101`).

Dua hal tidak boleh kamu anggap, karena dua-duanya tidak benar di pin. Passive proc tidak otomatis concurrent:
dengan scheduler default, panggilan dari kode biasa menjalankan satu rantai state sampai habis (`advance`
memindahkan satu state), jadi dua passive proc bergiliran hanya kalau kode yang menggerakkannya bergiliran. Dan
proc yang park tidak melanjutkan dirinya sendiri: harus ada yang memegang continuation-nya dan menjalankannya
lagi. Bab ini mengajarkan suspend, resume, dan batas scheduler, dan menyebut di mana batasnya alih-alih
mengisyaratkan pekerjaan jalan paralel.

## Procedure yang bisa berhenti sejenak

Pragma-nya dipasang di `proc` biasa. Tidak ada bagian lain dari body yang berubah:

```nim
import std/syncio

proc double(x: int): int {.passive.} =
  result = x * 2

echo double(21)
```

Itu mencetak `42`. Dipanggil dari kode biasa, passive proc yang tidak pernah suspend berperilaku seperti
panggilan biasa: pemanggilnya dapat nilainya lalu lanjut. Compiler mengubah panggilan dari routine non-passive jadi panggilan `complete` (`src/hexer/coro_transform.nim:487-491`), dan `complete` menjalankan coroutine itu di thread pemanggil sampai selesai — atau, kalau coroutine-nya park, sampai siapa pun yang memegang continuation-nya melanjutkannya (`lib/std/system.nim:388-398`).

Passive proc yang memanggil passive proc juga jalur normal, dan urutannya urutan yang kamu tulis:

```nim
proc inner(n: int): int {.passive.} =
  echo "inner ", n
  result = n + 1

proc outer() {.passive.} =
  echo "outer start"
  let a = inner(1)
  echo "outer got ", a
  echo "outer end"

outer()
```

```
outer start
inner 1
outer got 2
outer end
```

Tapi panggilannya juga titik suspend. Saat callee park, pemanggilnya ikut park, dan frame pemanggilnya menunggu di heap, bukan di hardware stack (`src/hexer/coro_transform.nim:392-401`). Itulah mekanisme di balik dua bagian berikutnya.

## delay membangun continuation, complete menjalankannya

`delay(call)` membangun coroutine tanpa menjalankannya, dan `complete(c)` menjalankannya:

```nim
let c = delay(solo("a"))
echo "built, not run"
complete(c)
```

`solo("a")` tidak mencetak apa pun sebelum `complete`; seluruh body-nya jalan di dalam `complete`. `delay`
signature-nya `func delay*(x: typed): Continuation` (`lib/std/system.nim:290`), dan doc-nya menyebut hasilnya "a
continuation representation of this call" (`:291`). Dua coroutine yang di-complete berurutan tidak
menginterleave apa pun:

```
start a
end a
start b
end b
```

Itu default-nya, dan layak dibaca sebagai aturan, bukan kebetulan. `complete` membuat `Join` miliknya sendiri
sebagai pemanggil coroutine-nya, lalu men-trampoline coroutine itu di thread ini sampai selesai *atau park*, dan
kalau park ia menunggu yang melanjutkannya (`lib/std/system.nim:388-398`). Coroutine yang park dan tidak pernah
dilanjutkan apa pun mengubah `complete` jadi tunggu tanpa akhir: program mencetak semuanya sampai park lalu diam.
Itu bukan deadlock yang bisa dilihat compiler, dan itu cara paling umum program passive pertama kamu hang.

Jadi: `complete` untuk coroutine yang tidak bisa park. Kalau callee-nya bisa park, kamu yang menggerakkannya, dan
itu bagian berikutnya.

## Park di titik yang kamu pilih

`delay()` tanpa argumen menangkap sisa proc yang sedang jalan, dari call site-nya sampai titik suspend
berikutnya, sebagai continuation (`lib/std/system.nim:285-288`). `suspend()` mem-park coroutine-nya (`lib/std/system.nim:294`).
Pasangan itu jabat tangan: tangkap mau balik ke mana, lalu park.

```nim
var resumeCont: Continuation

proc worker(name: string) {.passive.} =
  echo "start ", name
  resumeCont = delay()
  suspend()
  echo "resumed ", name
```

Compiler menurunkan `delay()` jadi continuation yang menunjuk state function berikutnya, dan `suspend()` jadi
return `Continuation(fn: nil, env: this)` (`src/hexer/coro_transform.nim:662-680`). `env` itulah yang membedakan
continuation yang park dari yang sudah selesai:

| Continuation | `parked` | `finished` | `stopping` |
| --- | --- | --- | --- |
| nil (`fn` nil, `env` nil) | `false` | `true` | `true` |
| parked (`fn` nil, `env` ada) | `true` | `false` | `true` |
| runnable (`fn` ada) | `false` | `false` | `false` |

Ketiga predikatnya didefinisikan di `lib/std/system.nim:488-500`.

Dua-duanya harus ada di body yang sama, dan pin menegakkan pasangannya secara asimetris. `suspend()` telanjang tanpa `delay()` sebelumnya sama sekali bukan park: compiler memperlakukannya sebagai transisi sinkron ke state berikutnya, jadi kode sesudahnya jalan di lintasan yang sama (`src/hexer/coro_transform.nim:662-680`; probe `c24-bare-suspend` mencetak `before`, `after`, `end` dan kembali normal). `delay()` tanpa titik suspend sesudahnya adalah compile error dengan pesan yang bersih, bukan crash:

```
[Error] `delay()` with no arguments must be followed by a suspension point in the same state; add `suspend()` or a call to a `.passive` routine after it: (delay0)
```

(`src/hexer/coro_transform.nim:659`; probe `c24-delay-nosuspend`). Posisi di depan pesan itu dihilangkan di sini, seperti di bagian lain buku ini. Tulis dua-duanya bersama: pesannya menyebut bagian yang hilang, dan `suspend()` telanjang saja bukan park.

## Menggerakkan coroutine yang park

Begitu `worker` park, continuation yang tersimpan di `resumeCont` adalah continuation yang runnable: `fn`
menunjuk state sesudah `suspend()`, `env` menunjuk frame coroutine-nya. Menjalankannya melanjutkan proc di baris
sesudah `suspend()`, dengan setiap local masih memegang nilainya. Driver adalah loop atas `advance`, yang meminta
scheduler tepat satu transisi state (`lib/std/system.nim:313-316`):

```nim
proc drive(c: Continuation) =
  var c = c
  while not stopping(c):
    c = advance(c)

drive(delay(worker("a")))
echo "parked"
drive(resumeCont)
echo "done"
```

```
start a
parked
resumed a
done
```

Local-nya selamat melewati park karena diangkat ke frame coroutine: counter yang `1` sebelum `suspend()` dan
mendapat tambahan `41` sesudahnya mencetak `42` (probe `c24-locals`), bukan `1` dan bukan crash. Itu bedanya continuation dengan callback yang
disimpan: stack frame, variabel, dan posisinya kembali bersama-sama.

## Dua coroutine, satu thread

Tidak ada apa pun di bahasa yang memilih interleaving. `advance` memanggil scheduler yang aktif, dan default-nya
`trivialTick`, yang menjalankan tepat continuation yang diberikan (`lib/std/system.nim:298-299`). Ganti dengan `setScheduler` (`lib/std/system.nim:309`) dan kamu bisa menghitung
atau membelokkan setiap langkah; scheduler penghitung di sekitar proc yang echo, suspend, lalu echo lagi melihat
satu tick saat park dan dua tick sesudah resume (probe `c24-counting`). Yang tidak bisa dilakukan scheduler sendirian
adalah membuat coroutine yang park jadi runnable lagi, karena titik resume-nya tinggal di coroutine, bukan di
scheduler.

Interleaving karena itu sifat driver, bukan sifat pragma. Park dua worker, lalu jalankan continuation
tersimpannya dalam urutan yang kamu pilih. Lima baris ini ada di tengah sample bab ini,
`samples/24-passive-procs/passive.nim` (baris 30 sampai 34), setelah baris `double` dan `solo` di atasnya: `worker` dan `drive`
dideklarasikan lebih awal di berkas itu, dan `resumeA` serta `resumeB` memegang kedua park-nya.

```nim
drive(delay(worker("b", 0)))
drive(delay(worker("c", 1)))
echo "both parked"
drive(resumeA)
drive(resumeB)
```

```
worker b start
worker c start
both parked
worker b end
worker c end
```

Dua-duanya dimulai, dua-duanya park, dan paruh kedua masing-masing jalan setelah paruh pertama keduanya. Tukar
dua `drive` terakhir itu dan `worker c end` muncul sebelum `worker b end`. Scheduler yang menentukan, dan di
sini scheduler-nya adalah kamu.

Pin juga membawa thread pool, `std/threadpool`, dengan `initPool` (`lib/std/threadpool.nim:442`), `submit` untuk
task dan untuk continuation (`:114`, `:198`), dan `shutdownPool` (`:484`). `spawn` menerima routine yang harus
`.passive`: `spawn plain()` untuk proc biasa ditolak dengan ``Error: `delay` requires a `.passive` routine, but `plain` is not `.passive` ``,
dilaporkan di `lib/std/threadpool.nim:227`. Itu pesan yang berbeda dari pesan `delay()` di atas, dan keluarannya sama di `c` dan `n`. Pool itu scheduler, bukan janji bahwa pekerjaan jalan
paralel.

## Tumpang tindih, ditunjukkan dengan verdict

Dua task `.passive` di pool dua worker bisa hidup bersamaan, dan sample menunjukkannya dengan satu baris yang
deterministik. Rendezvous di `samples/24-passive-procs/passive.nim` memulai kedua task dengan `spawn`. Setiap task
menandai flag-nya sendiri, lalu menunggu, paling banyak 2000 polling `sleep(1)`, sampai flag yang lain terpasang.
Thread utama mencetak `both tasks met: true` saat setiap task melihat yang lain. Task-nya sendiri tidak mencetak
apa pun, jadi thread utama adalah satu-satunya penulis.

Program yang sama dengan `initPool(1)` mencetak `both tasks met: false`. Task pertama menunggu sampai batasnya
habis sebelum task kedua mulai, jadi verdict itu menguji overlap, bukan waktu. Di bawah `nimony c -r` dan `nimony n
-r`, run dua worker mencetak `true` di run verifier dan di sepuluh run ulang binary, dan run satu worker mencetak
`false` (probe `c24-rendezvous` dan `c24-rendezvous-1`).

Verdict itu membuktikan overlap hanya untuk program ini. Buku ini tidak menjanjikan overlap dari `spawn` atau dari
pragma saja; ia mengajarkan di mana keputusannya tinggal.

## Rantai passive proc

Saat passive proc memanggil yang lain, park di dalamnya merambat ke luar. Continuation yang di dalam harus hidup
melewati pemanggilnya, jadi ia disimpan di `var` level modul — bentuk yang sama dengan sample-nya, dan alasan
`assumeSync`-nya ada di aturan level modul di bawah:

```nim
var innerCont: Continuation

proc inner() {.passive.} =
  echo "inner 1"
  innerCont = delay()
  suspend()
  echo "inner 2"

proc outer() {.passive.} =
  echo "outer 1"
  inner()
  echo "outer 2"

drive(delay(outer()))
echo "outer parked"
drive(innerCont)
```

```
outer 1
inner 1
outer parked
inner 2
outer 2
```

Melanjutkan continuation yang di dalam menyelesaikan proc yang di dalam *dan* melanjutkan yang di luar, karena
setiap state mengembalikan continuation pemanggilnya saat tidak punya langkah berikutnya
(`src/hexer/coro_transform.nim:1028`). Satu `drive` menyelesaikan seluruh rantai: rantainya bukan kumpulan
task independen, ia satu stack coroutine yang tinggal di heap.

## Apa yang compiler tulis

State machine-nya kelihatan di C hasil generate. Mengompilasi berkas dengan satu passive proc bernama `worker`
menghasilkan struct `workerX60Qcoro` yang memegang `CoroutineBase`, dan state function bernama `workerX60Qs0`
serta, saat proc-nya suspend, `workerX60Qs1`:

```
typedef struct workerX60Qcoro_0_mai3r4ykk{
CoroutineBase_0_sysvq0asl Q;
...
Continuation_0_sysvq0asl workerX60Qs0_0_mai3r4ykk(workerX60Qcoro_0_mai3r4ykk*...
Continuation_0_sysvq0asl workerX60Qs1_0_mai3r4ykk(workerX60Qcoro_0_mai3r4ykk*...
```

Frame-nya dialokasikan di heap saat passive proc memanggil yang lain (`emitAllocFrame`, `src/hexer/coro_transform.nim:392-401`),
dan di stack saat kode biasa memanggilnya, karena pemanggil itu menunggu hasilnya dan frame-nya sendiri hidup
sepanjang panggilan (`src/hexer/coro_transform.nim:455-462`). Pembungkus heap menandai frame-nya dengan menunjuk `callee` ke
frame itu sendiri; jalur stack membiarkan field itu nil. Penanda itulah seluruh tesnya: `deallocFrame`
membebaskan frame saat `callee` tidak nil dan tidak melakukan apa pun selain itu (`lib/std/system.nim:808-811`).
Bentuk stack aman justru karena pemanggilnya diam di tempat sepanjang panggilan, dan bentuk itu salah untuk
coroutine yang mau kamu park lalu lanjutkan nanti, di mana frame-nya akan hidup lebih lama dari pemanggilnya.

Trampoline itulah yang menjaga rantai panjang tidak menghabiskan stack: setiap state kembali ke loop alih-alih
memanggil state berikutnya (`doc/passive_procs.md:95-115`). Loop berisi seratus ribu panggilan passive biasa
selesai di probe, dan rantai panggilan rekursif sepanjang itu tidak akan selesai.

## Apa yang pin tolak, dan kenapa

Tiga penolakan menangkap kebiasaan Nim 2 sebelum jadi crash.

`delay` tidak boleh menerima callee yang parameternya mengalias frame pemanggil. Parameter `var`, `out`, dan
`lent` disimpan sebagai pointer telanjang di frame coroutine, dan frame itu bisa hidup lebih lama dari call
site-nya:

```
Error: `delay` hands `bump` to a scheduler, so its continuation can outlive this frame;
parameter `x: var int64` would alias a location that is already gone. Take it as `sink` instead
```

(`src/nimony/sem.nim:4606-4608`). Proc yang sama yang dipanggil biasa, bukan lewat `delay`, aman,
karena frame pemanggilnya tetap hidup sepanjang panggilan. Ambil parameternya sebagai `sink` kalau coroutine-nya
harus memiliki nilai itu.

`delay` tidak boleh menerima callee yang mengembalikan nilai atau raise, karena nilainya atau error-nya tidak
punya tempat tujuan setelah expression pembangunnya hilang:

```
Error: `delay` hands `calc` to a scheduler, which runs it after this expression is gone;
`calc` returns `int64`, but nothing can receive the value there. Handle it inside the task instead
```

(`src/nimony/sem.nim:4581`, `:4600`). Passive proc yang mengembalikan nilai aman kalau dipanggil dari kode biasa,
seperti contoh pertama tadi; `delay`-nya yang tidak bisa membawa hasil. Tulis hasilnya ke objek heap milik
driver, atau simpan di dalam task-nya: parameter `sink` tidak bisa menyerahkan nilai balik ke pemanggil. Atau
panggil proc-nya langsung dan biarkan `complete` menunggu.

Passive proc bukan proc value biasa. `let f = worker` tetap bertipe `proc ... {.passive.}`, dan menyerahkan tipe
itu ke tempat yang mengharapkan `proc (x: int): int {.nimcall.}` ditolak. Sebagai argumen, baris mismatch-nya
``[1] `.passive` mismatch`` (jenisnya ada di `src/nimony/sigmatch.nim:286`). Sebagai assignment ke variabel bertipe
itu, pesannya `type mismatch: got: proc (x: int64): int64 {.passive.} but wanted: proc (x: int64): int64`, yang
menyebut pragma di satu sisi saja. Calling convention-nya beda, dan compiler tidak mengonversi yang satu ke yang
lain. Rutenya pembungkus kecil non-passive yang memanggil passive proc-nya, dan di situ juga tunggu `complete`
jadi kelihatan.

Satu aturan lagi datang dari janji single-threaded Bab 16 dan berlaku tanpa perubahan: passive proc yang
menyentuh variabel mutable di level modul kena pemeriksaan global unsynchronized, karena coroutine-nya bisa jalan
di thread lain. Probe bab ini kena saat menyimpan `delay()` ke `Continuation` di level modul:

```
Error: unsynchronized access to global variable 'resumeCont'; pass it to a `.sync` routine or use
`{.cast(assumeSync).}`
```

(`src/nimony/contracts_fir.nim:4588`). Sample-nya memakai `{.feature: "assumeSync".}` di level modul, dan
itu janji yang dibuat pool milik compiler untuk dirinya sendiri (`lib/std/threadpool.nim:12`). Di kode nyata,
simpan continuation-nya di `ref object` milik driver — sel heap bukan milik siapa pun selain driver, jadi tidak
butuh janji — atau simpan di dalam driver-nya. `assumeSync` untuk global yang memang harus tetap global.

## Nim 2 delta

*Apa yang Nim 2 lakukan:* proc `async`, `await`, future dari `std/asyncdispatch`, dan `thread`/`spawn` untuk
kerja paralel. Callback atau future adalah pegangan ke pekerjaan yang belum selesai.

*Apa yang Nimony lakukan:* `.passive` menggantikan `async` (`doc/differences.md:8-9`); `Continuation`
menggantikan future; `delay` dan `complete` menggantikan spawn task; dan pragma yang sama menutup pekerjaan yang
dulu dilakukan thread procedure, karena continuation yang sama bisa diserahkan ke pool. `std/asyncdispatch` tidak
ada di pin, dan `await` adalah identifier yang tidak dideklarasikan.

*Apa yang rusak kalau kamu mempertahankan kebiasaan lama:* `import std / [asyncdispatch]` jadi `cannot open file`; `await` gagal di pemakaian pertama; `sleepAsync` tanpa
`import std / [ioring]` jadi `undeclared identifier` (`lib/std/ioring.nim:195`); dan korban sebenarnya adalah model mental, karena `complete`
memblokir. Kode Nim 2 menunggu lalu jalan terus, sementara panggilan passive dari kode biasa menunggu seluruh
rantai, termasuk park-nya. Kode yang ditulis seolah panggilannya kembali lebih awal akan hang, bukan lanjut.

## Samples

`samples/24-passive-procs/passive.nim`, dijalankan di pin 6.0.0. `nimony n -r` mencetak output yang sama:

```
nimony c -r samples/24-passive-procs/passive.nim
```

Output yang diharapkan, yang dicetak verifier sample secara penuh:

```
double 21 = 42
built, not run
solo a start
solo a end
worker b start
worker c start
both parked
worker b end
worker c end
done
both tasks met: true
```

Baris per baris: passive proc yang dipanggil dari kode biasa mengembalikan nilainya; `delay` membangun tanpa
menjalankan; `complete` menjalankan coroutine yang tidak pernah park; dua worker mulai lalu park; driver
melanjutkan mereka dalam urutan yang ia pilih; verdict rendezvous menunjukkan dua task pool saling melihat, jadi
mereka overlap; dan programnya keluar `0`, dan itu yang dibaca verifier.
Sample-nya memakai `{.feature: "assumeSync".}` karena continuation resume-nya adalah variabel di level modul,
seperti yang aturan di atas minta.

## Cek

1. Tulis proc `.passive` yang mengembalikan `x + 1` lalu panggil dari kode biasa. Harapan: nilainya, tanpa park.
2. Bangun panggilan yang sama dengan `delay`, cetak satu baris, lalu `complete`. Harapan: baris cetakannya lebih
   dulu.
3. Taruh `discard delay()` lalu `suspend()` di callee, dan `complete` callee-nya. Harapan: program mencetak sampai park
   lalu hang; sebabnya tidak ada yang melanjutkan (flush stdout sebelum park, atau tidak ada yang tampil saat run dihentikan). `suspend()` telanjang saja tidak hang (Cek 6).
4. Tambahkan `let c = delay()` sebelum park, simpan ke `var` di level modul, dan gerakkan dengan `advance`.
   Harapan: baris sesudah `suspend()` jalan.
5. Panggil `delay()` tanpa `suspend()` di mana pun sesudahnya. Harapan: compile error,
   `` `delay()` with no arguments must be followed by a suspension point``, dengan `(delay0)` di ujungnya.
6. Panggil `suspend()` tanpa `delay()` sebelumnya. Harapan: tidak park; baris berikutnya jalan.
7. Serahkan passive proc ke tempat yang mengharapkan `proc (x: int): int {.nimcall.}`. Harapan: sebagai argumen, ``[1] `.passive` mismatch``; sebagai assignment ke variabel bertipe itu, `type mismatch` yang menyebut `{.passive.}`.
8. Jalankan passive proc yang loop-nya membuat 100000 panggilan passive. Harapan: selesai; trampoline menjaga
   stack tetap datar.
9. Di rendezvous pada sample, ganti `initPool(2)` dengan `initPool(1)`. Harapan: `both tasks met: false`.
