# «كاسيت» — design rules

Rules every screen obeys. If a screen needs to break one, the rule changes here
first, so the next screen inherits the change instead of drifting.

## 1. Direction (RTL)

The app is Arabic-first and RTL. In Arabic:

- **Mirror**: direction, forward, back, next, previous, reveal, expand — anything
  whose meaning is "onward" or "backward".
- **Never mirror**: real-world objects and non-directional symbols — cassette,
  note, heart, download arrow, search, mic, equaliser, wifi, battery, moon.
- **Play / pause** keep their media meaning: a play triangle pointing left reads
  as "back" to anyone who has used a music app.
- **Timelines run right to left**: waveforms, progress bars, scrubbers and
  calendars start at the right edge. The numbers and the picture agree — the
  playhead sits on the real elapsed fraction, always.

Implemented once in `Glyph.mirror`: unset follows the rule; `mirror: false` only
for a glyph that means the opposite of forward.

## 2. Numerals

One system per job, on every screen:

- **Latin digits** for times, durations, ranges and pixel sizes: `1:12`,
  `1:12 – 1:29`, `1080 × 1920`, `3:17`.
- **Latin digits** also for sizes and amounts as figures: `48 من 200 ميجا`,
  `3.9 ميجا`.
- **Arabic-Indic digits** for counts written in prose: `٤٢ أغنية`, `٣ أشكال`,
  `١٧ ثانية`, `٦ من ٣٠`.
- The mono face has **no Arabic letters and no Arabic-Indic digits**. Anything
  Arabic, or any Arabic-Indic number, uses the body face (`Identity.label`).

## 3. Latin inside Arabic (bidi)

A Latin run inside an Arabic line is re-ordered by the text engine: `1:12 – 1:29`
comes out as `1:29 – 1:12`, and `1080 × 1920` comes out backwards. Any range,
ratio, resolution or time span sitting in Arabic text gets its own
`Directionality(textDirection: TextDirection.ltr)` island. This bit the mini
player and the reel maker; it will bite every screen that prints a time.

## 4. Colour means something

- **Fuchsia (`accent`)** — what is happening or what to press: primary buttons,
  the active row, the highlighted word.
- **Acid (`accentAlt`)** — "played / already yours": the played part of every
  waveform, downloaded state, the current lyric line.
- **One highlight per frame.** Two treatments in one line have to mean two
  different things, or there is one.

## 5. Marks

- **A** (flat vector mark) is the launcher icon and every small in-app mark.
- **B** (the sticker) appears only at full size, on the splash. Never shrunk.
- On a reel frame or artwork the mark is small and in a corner. It never
  competes with the lyric.

## 6. Type

- Display **Lalezar**, body **IBM Plex Sans Arabic**, mono **JetBrains Mono**.
- A lyric in a frame is the strongest thing in the frame, or it is not there.

## Numbers

- One system, everywhere: Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩). Timecodes, sizes, percentages and counts all use them.
- Latin digits appear only in the Latin wordmark and file extensions.
- JetBrains Mono has no Arabic-Indic glyphs, so numbers never use `mono()`; they are set in the Arabic family.
- Inside an Arabic line the digits still run left to right, so `٠:٤٢ لحد ١:٠٤` reads in order. Never join two numbers with a dash or an arrow; use a word.
- `tools-arabic-digits.py` converts ASCII digits inside Arabic string literals; it skips `$`, `/`, `assets/`.
