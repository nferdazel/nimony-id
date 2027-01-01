---
chapter: 1
title: What Nimony Is
job: Give the reader a working mental model — Nimony is the Nim 3 line, built on a NIF pipeline, with plugins instead of macros — so later rules read as design choices rather than surprises.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: []
glossary_added: [NIF, plugin, passive proc, polymorphic accessor, ErrorCode]
---

# Apa Itu Nimony

Nimony adalah implementasi baru Nim, ditulis untuk menjajaki seperti apa seharusnya Nim 3. Ini bukan Nim 2
yang ditambal, dan ini belum selesai. Kedua fakta itu membentuk cara kamu membaca semua yang menyusul: bahasa
yang akan kamu pelajari sengaja dibuat berbeda dari Nim yang mungkin kamu temui di buku, tulisan blog, dan
jawaban Stack Overflow, dan bahasa itu masih bergerak.

Bab ini tidak punya kode. Bab ini memberi kamu model yang diasumsikan sisa buku, dan memberi tahu apa yang
harus dilakukan ketika dunia di luar tidak sependapat dengan kami.

## Satu garis bahasa, dua nama

Dokumen perbedaan milik proyek itu sendiri terbelah dua. Paruh pertamanya berjudul "The Future: Nim 3
(the good)", dan dibuka dengan menyebut hubungannya: *Nimony* adalah implementasi yang sedang dikerjakan untuk
**Nim 3** (`doc/differences.md:1-3`, tag `v6.0.0`).

Kalimat itu bekerja keras, jadi baca dua kali. Nimony adalah **implementasi**, bukan dialek: ia adalah
compiler yang kamu jalankan, dengan standard library sendiri, model build sendiri, dan bug sendiri. Targetnya
adalah **Nim 3**, yang belum ada sebagai bahasa rilis. Nim 2 yang bisa kamu pasang hari ini adalah garis bahasa
yang berbeda. Situs proyek menyebut Nimony sebagai rumah bagi bahasa Nim 3. Nim 3 adalah niat desain:
pekerjaan kompatibilitas yang dibutuhkannya tidak punya jadwal dalam buku ini.

Paruh kedua dokumen yang sama berjudul "The present: Nimony (the bad)", dan isinya daftar hal yang belum bisa
dilakukan compiler. Daftar itu akan kita bahas sebentar lagi. Pemisahan ini layak diperhatikan karena jujur
dengan cara yang jarang ditemui dalam dokumentasi bahasa: rancangan dan kekurangannya dicetak berdampingan,
oleh orang yang memegang keduanya.

## Apa yang dirancang untuk dikerjakan compiler dengan baik

README menyebut sorotannya tanpa banyak basa-basi (`README.md:11-16`, tag `v6.0.0`):

- rekompilasi inkremental
- build yang sepenuhnya paralel
- tanpa forward declaration untuk proc dan type
- generic yang diperiksa tipenya
- satu model konkurensi untuk event loop dan untuk thread
- dukungan editor

Itu bukan kata sifat pemasaran; masing-masing menghapus pekerjaan yang mungkin biasa kamu lakukan. Di Nim 2
kamu menyusun deklarasi supaya compiler bertemu definisi sebelum penggunaannya. Di sini kamu tidak perlu.
Di Nim 2, rebuild proyek besar sebagian besar memang rebuild. Di sini pipeline-nya disusun sehingga sebagian
besar tidak begitu.

Di bawahnya ada **NIF**, format pertukaran yang dibaca dan ditulis setiap tahap pipeline. `doc/design.md:21,23`
menyebutnya format yang dipakai untuk berkomunikasi antar fase compiler, dan setiap pass bekerja pada aliran
token NIF. Halaman filosofi desain menjelaskan keuntungannya: dengan NIF, banyak transformasi menjadi lebih
sederhana dan bisa ditulis tanpa rekursi, dan plugin berjalan secara inkremental dan paralel seperti bagian
lain pipeline (nim-lang.org/araq/nimony.html, dibaca 2026-12-31). Baca itu sebagai argumen desain, bukan
sebagai sifat terukur dari rilis ini. Halaman itu bertanggal 2025-05-03, dengan suntingan kecil pada
2025-05-10, dan ditulis dalam bentuk masa depan. Bab 19 membahas artinya ketika kamu menulis plugin. Untuk
sekarang, akibatnya lebih kecil dan lebih berguna: tahap-tahap compiler bisa dipisahkan, dan itulah sebabnya
build berperilaku seperti yang dikatakan README.

## Bahasa yang akan benar-benar kamu tulis

Tujuh perbedaan menentukan sebagian besar isi buku ini. Masing-masing punya bab sendiri; tidak ada yang menjadi
catatan kaki. Sebagian besar diargumentasikan di bagian desain dokumen perbedaan, bukan di daftar yang dikirim
hari ini, jadi sebuah bab hanya mengajarkan satu perbedaan setelah perbedaan itu dibuktikan ulang di pin.
Itulah fungsi baris `tech_review`.

**Nil-ability tinggal di dalam type.** Reference yang boleh nil ditulis `nil ref T`, dan reference yang tidak
boleh nil adalah type yang berbeda. `ref T` biasa tidak boleh nil (`doc/differences.md:5`), dan `ref T` di level
modul tidak punya nilai default (`src/nimony/contracts_fir.nim:6857-6859`). Men-dereference tanpa pemeriksaan adalah error waktu compile, bukan crash
waktu jalan (`src/nimony/contracts_fir.nim:3713`; Bab 13).

**Alternatif adalah data.** `case` di dalam `object` mendapat sintaks baru, dan itu yang memungkinkan pattern
matching bawaan. Kamu memodelkan "salah satu dari bentuk ini" sebagai type, bukan sebagai flag plus komentar
(`doc/differences.md:7`; Bab 12).

**Generic diperiksa, dan concept adalah cara membatasinya.** Kamu menulis `proc f[T: Concept](x: T)`, dan
batasannya diperiksa saat body generic dideklarasikan, bukan saat diinstansiasi (`doc/differences.md:6`;
Bab 17).

**Konkurensi kehilangan warnanya.** Tempat Nim 2 menulis `async`, Nimony menulis `passive`; tempat Nim 2
menulis `await`, kamu tidak menulis apa pun. Event loop dan multi-threading memakai satu model yang sama
(`doc/differences.md:8-11`; `doc/passive_procs.md:226`; Bab 24).

**Side effect dideklarasikan, bukan disimpulkan.** `func`, `iterator`, dan `converter` bebas side effect secara
default; `proc` tidak; tidak ada inferensi (`doc/differences.md:31-35`). `func` yang memanggil `echo` ditolak
(`src/nimony/derefs.nim:801`; Bab 8 dan 15).

**Accessor bersifat polimorfik.** Nim 2 membutuhkan satu accessor untuk container yang mutable dan satu lagi untuk
yang immutable. Nimony mendeklarasikan satu, ``func `[]`(x: Container, i: int): var int``, di atas container yang berisi `seq`, dan
type system memutuskan apakah penulisan diizinkan. Pada container `var`, `(c[1]) = 5` menulis. Pada `let d`, pembacaan `d[0]`
berjalan dan penulisan `(d[0]) = 5` ditolak dengan `cannot mutate expression d[0]`. Penulisan `c[1] = 5` tanpa kurung tetap
membutuhkan `[]=` (`doc/differences.md:36-51`; Bab 9). Edisi ini memeriksa bentuk-bentuk
itu di 6.0.0 untuk kedua backend.

**Aturan kecilnya juga berubah**, dan inilah yang diam-diam merusak kode yang kamu salin dari internet:
`string` kehilangan terminating zero, dan `string` yang dipegang dalam `var` atau `let` tidak lagi terkonversi
ke `cstring` tanpa salinan (`doc/differences.md:16-19`; `doc/language.md:367`). Identifier bersifat
case-sensitive secara default (`doc/language.md:7`). `break` tanpa label keluar dari loop dan tidak pernah keluar
dari block (`src/nimony/sem.nim:1629`). Overflow integer bertanda membungkus alih-alih memunculkan
`OverflowDefect` (`doc/language.md:79-84`).

Dua di antaranya punya saklar pemulihan per modul: `{.feature: "ignoreStyle".}` dan
`{.feature: "anonBlockBreaks".}` mengembalikan perilaku Nim 2 untuk modul yang memakainya
(`src/nimony/identstyle.nim:9`, `src/nimony/sem.nim:1584`). `{.feature: "v2".}` mengaktifkan semua saklar Nim 2
sekaligus (`src/nimony/features.nim:121`). Perubahan `string` tidak punya saklar, dan `{.keepOverflowFlag.}`
bukan mode kompatibilitas. Itu adalah blok yang membuat `overflowFlag()` melaporkan `+`, `-`, atau `*` bertanda
terakhir yang membungkus, sehingga kamu bisa mendeteksi pembungkusan yang baru saja terjadi. Deteksi bukan
pemulihan (`doc/differences.md:26`). Buku ini mengajarkan perilaku default di keempat kasus tersebut (Bab 3, 4,
5, dan 6).

> **Nim 2 delta — ini bukan pengganti langsung**
>
> *Apa yang dilakukan Nim 2* → satu toolchain, `nim c`, dan sekumpulan kebiasaan yang berlaku lintas versi.
> *Apa yang dilakukan Nimony* → implementasi terpisah, dipaku pada satu rilis, tempat `string`, overflow integer,
> effect system, dan sistem macro semuanya berperilaku berbeda dari Nim 2 yang mungkin kamu kenal.
> *Apa yang rusak jika kebiasaan dipertahankan* → menempelkan potongan kode Nim 2 dan berharap itu compile tanpa
> diubah, membangun dengan Nim dari package manager, atau membaca dokumentasi hari ini seolah-olah itu
> menggambarkan rilis ini.

## Apa yang belum ada di pin ini, dan kenapa itu menjadi batas

Pada rilis yang dipakai buku ini, Nimony belum punya (`doc/differences.md:62-69`):

- sistem exception yang kompatibel dengan milik Nim. Ia memunculkan nilai `ErrorCode` atau satu type `ref`.
  `IOError` adalah nilai `ErrorCode`, bukan type (`doc/differences.md:64-66`)
- effect system yang berfungsi. `tags` dan `gcsafe` diabaikan, `raises: []` diterima, dan daftar `raises` seperti
  `raises: [ValueError]` ditolak dengan `not a type` (`doc/differences.md:13, 65-68`)
- generic implisit, tempat sebuah routine menghilangkan `[T]` dan menjadi generic lewat type class seperti
  `SomeInt`, kecuali modul mengaktifkan `{.feature: "implicitGenerics".}` (`doc/differences.md:69`;
  `src/nimony/features.nim:120`)

Closure iterator tidak lagi ada dalam daftar ini. Compiler menerima iterator `{.closure.}` pada rilis ini
(`src/nimony/sem.nim:2095`).

Dua fitur Nim 2 sedang dalam perjalanan keluar, bukan sudah hilang. Desainnya mengganti macro dengan plugin dan
mengarah ke single dispatch method (`doc/differences.md:20-21`). Tetapi `macro` dan `method` masih compile dan
jalan demi kompatibilitas Nim 2. Setiap macro dikompilasi menjadi executable terpisah (`doc/differences.md:20`).
Buku ini mengajarkan plugin dan proc, dan memperlakukan `macro` yang masih berfungsi sebagai permukaan
kompatibilitas, bukan sebagai bukti bahwa desainnya tidak berubah. Plugin dengan parameter `typed` menerima seluruh block
sebagai NIF yang sudah diperiksa secara semantik (`doc/plugins.md:217-227`). Bagian guide itu tidak menjelaskan bentuk
`untyped`; Bab 19 menjalankan kedua bentuk di 6.0.0.

Baca itu sebagai tepi peta, bukan sebagai daftar tugas untukmu. Jika sebuah teknik yang kamu kenal bergantung
pada salah satu fitur di atas, jawabannya dalam buku ini adalah penggantinya, bukan jalan pintas yang berpura-pura
fitur itu ada. Satu tempat di mana penggantinya benar-benar keterampilan berbeda, bukan sekadar ganti nama,
adalah Bab 19: plugin bukan macro dengan nama baru, dan semakin cepat kamu berhenti meraih `macro`, semakin tidak
menyakitkan bab itu.

## Kenapa setiap klaim di sini membawa commit

Tag rilis terbaru adalah `v6.0.0`. Commit-nya adalah `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff`. Compiler
melaporkan versi dari `doc/version.md` (`src/lib/nimversion.nim:29`), sehingga `nimony --version` mencetak
`6.0.0 [macosx; arm64]`. Commit adalah identitasnya, dan versi adalah pengecekannya.

Jadi buku ini memaku satu rilis dan satu commit. Jalur pemasangannya adalah arsip resmi macOS arm64 (Bab 2).
Build dari source adalah jalur terpisah; Bab 2 mencatat satu kali jalannya di pin ini, di macOS arm64. Setiap sample compile dan
jalan lewat `nimony c`. Sample yang sama juga jalan lewat `nimony n`, backend native, dengan satu pengecualian
(Bab 4).

Dua aturan mengikuti dari situ, dan kamu sebaiknya mengharapkan keduanya saat membaca:

1. Klaim tentang bahasa hanya sebaik sumbernya di pin: berkas di repositori Nimony, sample yang dikompilasi dan
   dijalankan, atau review dari Engineering yang menyebut salah satunya. Jika buku ini belum bisa menyelesaikan
   sebuah pertanyaan, bab itu tetap terbuka dan mengatakannya.
2. Ketika pin bergerak dan bab yang sudah beku rusak, kerusakannya dicatat di errata, bukan diperbaiki diam-diam.
   Kamu bisa mencocokkan errata dengan bab yang sedang kamu baca dan tahu persis mana yang lebih tua.

## Cara membaca sisa buku ini

Bab-bab berjalan dalam satu urutan, karena masing-masing bersandar pada bab sebelumnya. Ada tiga konvensi yang
layak kamu ketahui sekarang.

**Kotak delta.** Di tempat kebiasaan Nim 2 benar-benar menyesatkan, bab memuat kotak bernama "Nim 2 delta":
*apa yang dilakukan Nim 2 → apa yang dilakukan Nimony → apa yang rusak jika kamu mempertahankan kebiasaan itu*.
Kotak itu hanya muncul di tempat ia layak, dan tidak pernah menjadi jalur utama. Jika kamu belum pernah menulis
Nim, lewati saja; bab itu mengajarkan Nimony tanpanya. Jika sudah, baca kotaknya dulu, lalu kembali dan baca
bab itu seolah-olah kamu belum pernah membacanya.

**Sample adalah bukti.** Setiap blok kode yang mengklaim bisa dijalankan sudah dikompilasi dan dijalankan di pin.
Jika sebuah sample bersifat ilustrasi dan belum diverifikasi, teksnya mengatakan begitu.

**Istilah dibekukan.** Kata yang punya makna khusus ada di glosarium buku, dan bab yang membutuhkan istilah baru
menambahkannya pada saat itu juga. Jika sebuah istilah terasa licin, itu bug, bukan pilihan gaya.

Bab 2 memasang toolchain dan membuat satu program berjalan. Semua yang setelahnya mengasumsikan itu sudah beres,
karena buku tentang compiler yang tidak bisa mengompilasi hanyalah opini yang sangat panjang.
