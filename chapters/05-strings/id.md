---
chapter: 5
title: Strings
job: Treat `string` as an ordinary value with no null terminator: build, index, slice, and compare it, and know where `cstring` still appears.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/05-strings/strings.nim"]
glossary_added: ["string", "null terminator", "cstring", "slice", "escape sequence", "raw string", "concatenation"]
---

# String

## Untuk apa bab ini

`string` di Nimony adalah nilai biasa: punya panjang, menyalin dirinya saat kamu assign, dan berupa urutan byte
yang bisa kamu index. Yang **tidak** ia punya adalah byte nol tak terlihat di ujungnya, dan perubahan tunggal
itulah yang paling sering membongkar kebiasaan dari bahasa lain.

Bab ini mengajar nilai itu lebih dulu — bangun, index, slice, bandingkan — lalu batasnya, di mana `cstring`
masih muncul dan berapa harga konversinya.

## String adalah nilai

Setiap literal string bertipe `string` (`doc/language.md:295`), dan `len` bawaan mengembalikan panjangnya:

```
let title = "Nimony"
echo title.len        # 6
```

String adalah value type. Assignment menyalin atau memindahkan payload — tidak ada referensi, jadi dua nama tidak
pernah menunjuk karakter yang sama (`doc/language.md:299`):

```
var line = "abc"
var copy = line
copy.add "d"
echo line             # abc
echo copy             # abcd
```

Itu bukan catatan kaki. Ini yang menentukan apa yang dilakukan sebuah procedure terhadap string yang ia terima:
tanpa parameter `var`, ia bekerja di salinannya sendiri, dan string milik pemanggil tidak tersentuh. (Bab 8
membahas parameter selengkapnya.)

## Membangun string

Operator `&` menyambung (`doc/language.md:318`). `add` menambahkan di tempat dan butuh `var`, jadi ia bentuk
yang lebih murah ketika kamu menumbuhkan satu string di dalam loop:

```
var line = "strings"
line.add " and "
line.add "values"
echo line             # strings and values
```

`add` menerima `string` atau satu `char`. `&` juga menerima `char` di sisi mana pun
(`lib/std/system/stringimpl.nim:1075-1076`), dan itu cara paling sederhana mengubah satu karakter menjadi string:

```
echo "" & 'z'         # z
```

Tidak ada konversi implisit ke arah sebaliknya. `"n=" & 42` tidak compile — compiler mencoba memuat sisi kanan ke
dalam `char` lalu melaporkan `expected: char but got: int64` (`lib/std/system/stringimpl.nim:1075`). Ubah dulu
angkanya jadi string:

```
echo "n=" & $42       # n=42
```

## Panjang, index, slice

String di-index seperti array, batas bawah `0` (`doc/language.md:302`), dan `s[i]` menghasilkan `char` ke-i,
yaitu satu byte (`doc/language.md:314-315`). Karakter terakhir adalah `s[^1]`:

```
echo title[0]         # N
echo ord(title[0])    # 78
echo title[^1]        # y
```

Index **diperiksa**. Routine indexing-nya membawa kontrak `i < len(s) and i >= 0`
(`lib/std/system/stringimpl.nim:697`), jadi membaca satu melewati ujung bukan `'\0'` yang tenang. Programnya
berhenti:

```
let s = "hello"
echo s[5]   # stringimpl.nim(697, 37): i < len(s) [AssertionDefect]
```

Listing ini gagal dengan sengaja. Ia tidak termasuk dalam sample.

Runner-nya lalu mencetak `FAILURE: nimcache/c/.../probe` dan prosesnya keluar dengan kode non-nol.

Pemeriksaan untuk index variabel terjadi saat program jalan, bukan saat compile: compiler menerima `s[5]` pada string
lima karakter dan assertion-nya baru jalan belakangan. Index yang kamu hitung sendiri adalah tanggung jawabmu.

Index literal berbeda. Compiler mengetahui nilainya dan menolaknya saat compile:

```
echo "hello"[5]   # Error: contract violated: i < len(s) and 0 <= i
```

Pemeriksaan tetap hidup di bawah `-d:release`. Hanya `-d:danger` yang mematikannya (`nimony --help`). Lalu `s[5]`
membaca byte yang mengikuti payload, dan programnya lanjut. Pada 6.0.0, build default dan `-d:release` sama-sama
berhenti dengan `AssertionDefect` di atas. `-d:danger` mencetak satu byte nyasar. Hasil yang sama datang dari
`nimony c` dan `nimony n`.

**Slice** berperilaku beda. `s[a..b]` dan `s[a..<b]` mengembalikan string baru, dan batasnya dijepit bukan
diperiksa (`lib/std/system.nim:706-709` memanggil `substr`, `lib/std/system/stringimpl.nim:717-742`): `first`
dinaikkan ke `0`, `last` diturunkan ke `high(s)`, dan rentang kosong menghasilkan `""`.

```
echo "clamped"[0..20]   # clamped
echo "abc"[2..1]        # (baris kosong)
```

Setiap slice adalah salinan. Jadi slicing aman, tapi tidak gratis: loop yang mengiris string panjang per iterasi
menyalin per iterasi.

Slice juga bisa **di-assign**. `s[a..b] = text` mengganti rentang inklusif `a..b` dengan `text`
(`lib/std/system.nim:743-747`). Kalau `text` punya panjang lain, string-nya tumbuh atau menyusut. Satu karakter
ditulis dengan `s[i] = c` (`lib/std/system/stringimpl.nim:701`):

```
var buffer = "hello"
buffer[0] = 'H'
echo buffer             # Hello
buffer[0..1] = "HE"
echo buffer             # HEllo
buffer[1..2] = "a"
echo buffer             # Halo
```

Sample menjalankan kode ini (`samples/05-strings/strings.nim`).

## Membandingkan string

String dibandingkan menurut urutan leksikografis, dan semua operator pembanding tersedia
(`doc/language.md:301-302`):

```
echo "abc" == "abc"     # true
echo "abc" < "abd"      # true
echo "ABC" < "abc"      # true
```

Baris ketiga layak direnungkan: perbandingannya byte demi byte, dan di ASCII huruf besar urut sebelum huruf kecil
pasangannya. Jadi `"ABC" < "abc"` adalah `true`, dan kode "urutkan nama-nama ini" mewarisi urutan itu kecuali ia
menormalkan huruf dulu.

`case` juga boleh mencocokkan literal string langsung (`doc/language.md:303-310`), yang membuat dispatch
perintah enak dibaca:

```
let command = "start"
case command
of "start": echo "starting"
of "stop": echo "stopping"
else: echo "unknown command: " & command
```

## Escape, raw string, triple quote

Di dalam literal string biasa, backslash memulai escape sequence:

| Sequence | Arti |
| --- | --- |
| `\n` | baris baru |
| `\t` | tab |
| `\\` | backslash literal |
| `\"` | tanda kutip ganda literal |
| `\x41` | byte dengan nilai hex itu (`A`) |

String mentah `r"..."` mematikan escape sepenuhnya, dan itulah yang kamu mau untuk path Windows atau regular
expression:

```
echo "a\tb"   # a, lalu tab, lalu b
echo r"a\tb"  # a\tb
```

String triple-quoted melintasi baris dan mempertahankan baris barunya sendiri. Fragmen di bawah ini tidak termasuk
dalam sample. Ia menunjukkan aturannya:

```
let blk = """
  first
  second
  """
```

Baris baru yang mengikuti `"""` pembuka dibuang; sisa indentasinya dipertahankan apa adanya.

## Karakter adalah byte

Panduannya tegas: string adalah UTF-8 **berdasarkan konvensi**, bukan penegakan, dan `s[i]` adalah `char` ke-i —
satu byte — bukan karakter unicode ke-i (`doc/language.md:312-315`).

```
let utf = "héllo"
echo utf.len          # 6
echo ord(utf[1])      # 195
```

Lima huruf, enam byte, dan index `1` adalah byte pertama dari `é` dua byte, bukan `é` itu sendiri. Tidak ada yang
salah dengan string-nya; kontrak indexing-nya memang soal byte.

Kalau kamu butuh karakter dan bukan byte, itu pekerjaan decoding, dan itu bukan tugas `[]`: `std/unicode`
menyediakan `iterator runes*(s: string): Rune` (`lib/std/unicode.nim:1459`) dan `runeLen`.

## Terminator yang tidak ada

Nim 2 menyimpan `'\0'` setelah karakter terakhir setiap string. Nimony membuangnya (`doc/differences.md:16-18`):
payload adalah payload, dan panjangnya tinggal di header string itu sendiri.

Kamu bisa melihat desainnya dari source, bukan dari cerita. Mengubah string jadi pointer C adalah `toCString`,
dan langkah pertamanya adalah **menulis** nol itu:

```
func ensureTerminatingZero*(s: var string) =
  ## Appends '\0' at position s.len then shrinks back, so the null sits just
  ## past the data without changing the logical length — same as terminatingZero
  ## but in-place.
  let oldLen = s.len
  s.add '\0'
  s.shrink oldLen

func toCString*(s: var string): cstring not nil =
  ## Returns a null-terminated cstring pointer.
  ensureTerminatingZero(s)
  result = cast[cstring not nil](rawData(s))
```
(`lib/std/system/stringimpl.nim:1123-1134`)

Kalau string sudah membawa terminator, fungsi itu tidak ada kerjaan. Ini juga menjelaskan signature-nya:
`toCString` menerima `var string`, karena ia mengubah buffer. `let` tidak bisa dikonversi:

```
let s = "hello"
let c = toCString(s)   # Error: cannot pass s to var/out T parameter
```

Menambah lalu menyusutkan lewat `add`, yang membuat storage-nya unik dulu — jadi kalau buffer string dibagi,
konversinya menyalin. Itu alasan lain kenapa konversi ini tidak gratis dan bukan sesuatu yang dilakukan di dalam
loop.

Setengah lainnya adalah aturan yang sama: `cstring(s)`, konversi langsung yang ditulis program Nim 2, ditolak
kecuali `s` adalah literal:

```
var s = "hello"
let c = cstring(s)     # Error: Only string literals and const strings can be converted to cstring.
                       #        Use `toCString` for safe conversion.
```
(`src/nimony/sem.nim:1017`)

Literal dikonversi saat compile, jadi `cstring`-nya menunjuk ke memori hanya-baca yang hidup selama program
berjalan (`doc/language.md:356-358`). String runtime tidak punya byte nol sampai `toCString` menulisnya.

## Di mana `cstring` masih muncul

`cstring` adalah tipe pointer yang kompatibel dengan C (`doc/language.md:323-329`). Di buku ini ia muncul di
batas C dan hampir tidak di tempat lain: Bab 22 mengikat fungsi C, dan bab itulah yang bersandar padanya.

Aturan yang kamu butuh sebelum itu:

- **Panjang.** `len` pada `cstring` memindai sampai byte nol pertama dengan loop yang didefinisikan Nimony sendiri
  (`lib/std/system/stringimpl.nim:368-377`), jadi ia menghitung sampai byte itu. Beda dengan `len` pada `string`,
  biayanya bergantung pada isi.
- **Jadi string.** `fromCString` menyalin byte-nya ke `string` baru (`lib/std/system/stringimpl.nim:1119-1121`).
  Ada juga `$`. Ia didefinisikan di `system` (`lib/std/system/dollars.nim:8`), jadi `$c` bekerja tanpa
  `import std/strutils`.
- **Mencetak.** `echo` menerima `cstring`. Overload `write` untuk `cstring` ada di `lib/std/syncio.nim:419`, jadi
  `echo c` mencetak teksnya. `echo $c` mencetak teks yang sama.
- **`case`.** `cstring` bekerja di `case` seperti string (`doc/language.md:369`).
- **Indexing.** Panduannya menyatakan tidak ada pemeriksaan batas pada index `cstring` (`doc/language.md:327-329`).
  Perlakukan `c[3]` sebagai pembacaan tidak aman: tidak ada yang menghentikanmu berjalan melewati ujung. Nilai
  yang dikembalikan bergantung pada backend. Dalam run probe, `cstring"hi"` pada index 5 mengembalikan `72` di
  `nimony c` dan `123` di `nimony n`. Nilainya tidak terdefinisi, dan berubah menurut backend dan index.
- **Nil.** Tipenya muncul sebagai `cstring not nil` di pesan error. `let c: cstring = nil` gagal dengan
  `expected non-nil value` pada 6.0.0. Nilability adalah subjek Bab 13; untuk sekarang, catat saja bahwa `cstring`
  tidak nil secara default.

Arah yang paling penting praktis satu arah: kamu konversi di batas, panggil fungsi C, lalu kembali dengan
salinan. Jangan simpan `cstring` sebagai representasi kerja teksmu.

## Modul yang mengerjakan teks

`string` memberimu panjang, indexing, slicing, perbandingan, dan `&`. Sisanya — memecah, mencari, memangkas,
mengubah huruf — adalah `std/strutils`, dan semuanya jalan di pin:

```
import std/strutils

let parts = "alpha,beta,gamma".split(",")   # tiga string
echo parts[1]                               # beta
echo "alpha".find("pha")                    # 2
echo "alpha".find("zzz")                    # -1
echo "alpha".toUpperAscii()                 # ALPHA
echo "  pad  ".strip()                      # pad
echo "a-b-c".replace("-", "+")              # a+b+c
```

`find` mengembalikan `-1` ketika yang dicari tidak ada, bukan optional. `split` mengembalikan `seq[string]`, jadi
Bab 10 adalah tempat indexing dan pembongkarannya dibahas penuh.

Perhatikan apa yang **tidak** ada di sini: `insert` dan `delete` tidak ada untuk `string` di pin (`insert` adalah
identifier yang tidak dideklarasikan, dan `delete` hanya ketemu overload `seq` lalu gagal dengan type mismatch),
dan `setLen` menumbuhkan atau menyusutkan string alih-alih menyambung di tengah. Bangun string yang kamu mau
dengan `&`, `add`, dan slicing. Slice assignment (`s[a..b] = text`) mengganti rentang di tempat.

## Nim 2 delta: tanpa null terminator

> **Apa yang dilakukan Nim 2.** Setiap string membawa `'\0'` tepat setelah karakter terakhirnya. `cstring(s)`
> hanyalah cast, dan `s[s.len]` membaca nol itu saat pemeriksaan runtime dimatikan. Dengan pemeriksaan menyala,
> `s[s.len]` memunculkan `IndexDefect` (diverifikasi dengan Nim 2.4.4 pada tanggal review ini).
>
> **Apa yang dilakukan Nimony.** Payload-nya tidak punya terminator (`doc/differences.md:16-18`).
> `toCString(var string)` menulis satu saat dibutuhkan dan mungkin membuat buffer-nya unik dulu
> (`lib/std/system/stringimpl.nim:1123-1134`). `fromCString` menyalin balik (`lib/std/system/stringimpl.nim:1119-1121`).
>
> **Apa yang rusak kalau kebiasaannya dibawa.** `cstring(s)` pada variabel tidak lagi compile — `Only string
> literals and const strings can be converted to cstring. Use `toCString` for safe conversion.` — dan `toCString`
> menolak `let` dengan `cannot pass s to var/out T parameter`, karena menulis terminator di tempat butuh string
> yang mutable. `s[s.len]` yang dipakai sebagai sentinel menghentikan program dengan `i < len(s) [AssertionDefect]`
> alih-alih membaca nol (dengan pemeriksaan runtime hidup: `-d:danger` mematikan pemeriksaan itu dan kamu membaca
> byte nyasar). Dan kode yang menyimpan `cstring` melewati perubahan string sumbernya salah dua kali: pointer-nya
> mungkin berasal dari salinan, dan nolnya hanya ditulis pada saat konversi.

## Samples

`samples/05-strings/strings.nim`, di-compile dan dijalankan di commit yang dipatok lewat kedua backend:

```
nimony c -r samples/05-strings/strings.nim
nimony n -r samples/05-strings/strings.nim
```

Keluaran yang diharapkan, berurutan (sama untuk kedua perintah):

```
6
N
78
y
Nim
strings and values
true
true
true
strings and values
strings and values!
a	b
a\tb
AB
z
n=42
6
195
Hello
HEllo
Halo
clamped
3
beta
2
-1
7
cstring
cstring
hi
cstring case
```

Baris `a` lalu tab lalu `b` adalah satu baris yang berisi tab. Angka `195` adalah byte pertama dari `é`, dan `7`
adalah `strlen` yang berhenti di nol yang ditulis `toCString`.

## Cek

1. Cetak `len`, `[0]`, `[^1]`, dan `[0..2]` dari `"Nimony"`. Harapan: `6`, `N`, `y`, `Nim`.
2. Tulis `echo "n=" & 42`. Harapan: type mismatch yang menyebut `char` dan `int64`. Ganti ke `$42` dan harapkan
   `n=42`.
3. Deklarasikan `let s = "abc"` lalu panggil `s.add "d"`. Harapan: `cannot pass s to var/out T parameter`. Ganti
   `let` jadi `var` dan harapkan compile.
4. Deklarasikan `let s = "hello"` dan cetak `s[5]`. Harapan: compile, lalu berhenti saat runtime dengan
   `i < len(s) [AssertionDefect]`.
5. Cetak `"abc"[0..5]` dan `"abc"[2..1]`. Harapan: `abc`, lalu baris kosong. Slice menjepit; index tidak.
6. Cetak `len("héllo")` dan `ord("héllo"[1])`. Harapan: `6` dan `195`.
7. Tulis `echo cstring"hi"` hanya dengan `import std/syncio`. Harapan: `hi`. Tulis `echo $cstring"hi"` dengan import
   yang sama. Harapan: `hi`. Tidak perlu import `strutils`.
8. Deklarasikan `var s = "hello"`, konversi dengan `toCString`, lalu cetak `len` hasilnya. Harapan: `5`. Ganti
   `var` jadi `let` dan harapkan `cannot pass s to var/out T parameter`.
9. Deklarasikan `var buffer = "HEllo"`, lalu tulis `buffer[1..1] = "abc"` dan cetak `buffer`. Harapan: `Habcllo`.
10. Tulis `echo "hello"[5]`. Harapan: error saat compile, `contract violated: i < len(s) and 0 <= i`.
