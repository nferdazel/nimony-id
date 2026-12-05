# Design direction — *Nimony: A Pinned Guide*

This book is the second volume in the series that *Learning Nim* opened. It keeps that volume's language and
not its jacket. The palette stays `#1a1c1f` for body text, `#4a4e55` for metadata, `#1f3a5f` for the accent
and `#d8d3c6` for hairlines. It uses one serif family and no second typeface. Type and hairlines carry the
identity, never an image or a field of colour. The ink is black on white paper, so every page survives a
one-colour press. The trim is 178 × 233 mm in both books.

This book's own device is the pin. The cover draws one hairline per character of the commit that the book is
written against, which is forty ticks. The tick on the last character of the short hash is drawn taller, in
the accent colour, with `4ba90a7` set beneath it. The jacket then states the book's premise: every example
runs at one fixed commit, and the toolchain does not move. The main title stays `Nimony: A Pinned Guide` in
both editions. The subtitle and the edition furniture use the edition's own language.

## Type

- One family, the serif the template already embeds. No new font, no image asset, no icon glyph.
- Cover: edition label, hairline, title, subtitle. Chapter opening: label, title, hairline.
- Part openings and appendices: title, hairline, the chapter list. No colour field, no numeral.
- Body ragged right, no first-line indent, 1.3 em between paragraphs.
- Headings 2–4 bold, with the number hanging in the margin in the accent colour.
- Tables: horizontal rules only. Never zebra striping or a filled header.

## Ink

- The accent is a dark blue that prints as a mid grey. Hairlines are `#d8d3c6`, never a block of colour.
- Code panels are a warm near-white sheet with a hairline border, never a grey slab.
- Nothing is set as an image: `pdfimages -list` stays empty for both editions.
- Nothing crosses the trim. The cover furniture is placed from the edges, not flowed, so wording can change
  without pushing a line off the paper.
