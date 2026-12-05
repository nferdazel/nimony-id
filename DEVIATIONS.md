# Deviations from the nim-id baseline

The book inherits nim-id's `docs/writing-guide.md`, `docs/publishing-standards.md` and `docs/glossary.md`.
This file records every place where the book departs from them, with a reason and the date of the decision.

| # | Deviation | Reason | Decided |
| --- | --- | --- | --- |
| 1 | Retired Nimony terms stay in `GLOSSARY.md` under "Retired in Nimony", with the term that replaced them. The file does not delete them or fold them into the banned-variant list. | Readers arriving from Nim 2 search first for `macro`, `exception` and `closure iterator`. A deleted row hides the term they are looking for. | 2026-11-12 (editor, on Wulan's finding) |
| 2 | Chapter frontmatter carries `nimony_commit` next to `nimony_version`. | The newest tag (`v0.6.2`) trails `master`, and `master` reports `0.6.3`. A version string alone does not identify the compiler. | 2026-11-12 (editor) |
| 3 | Sample verification is a script (`tools/verify-samples.sh`), not an ad-hoc run pasted into the chapter. | A pin that moves must fail loudly in one place. It must not fail in a reviewer's memory. | 2026-11-12 (editor, on Raka's proposal) |
| 4 | Chapter files live at `chapters/NN-slug/en.md` and `.../id.md`, not in the nim-id `books/id`, `books/en` split. | The skeleton needs one folder per chapter for a per-chapter checklist. The id/en pair is a policy here, not a site build. | 2026-11-12 (editor) |
| 5 | Each chapter carries a "Nim 2 delta" box. | Nim 2 material is the default on the internet and is actively wrong for Nimony. The book names the delta once, in a fixed place, instead of scattering warnings. | 2026-11-12 (editor) |
| 6 | The Indonesian text addresses the reader as "kamu" and keeps code, sample names and field names in English. The heading rule is not repeated here, because it is the language policy in [`OUTLINE.md`](OUTLINE.md). The `id.md` heading is the Indonesian title of that chapter, and only the `title:` frontmatter stays English in both editions. | The nim-id guide does not fix an address form, and Indonesian technical prose drifts between "Anda", "kalian" and "kita". Mixing them is the visible failure. Code stays English because identifiers and error text must match what the reader types and sees. | 2026-11-12 (editor) |
