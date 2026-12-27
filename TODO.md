# What remains

- [ ] A matcher over UTF-8 in caller-owned byte arrays (`Bytes.Range`), for programs built with `--heap none`.
      The compiled program is already flat data, but the working storage and STRING text need a heap today.
- [ ] Check on Windows.
- [ ] `\p{L}` and the other Unicode classes, `\A`, `\z` and `[:alpha:]`. They are refused today, so they can
      come without changing what a pattern means.
- [ ] An option that ignores the case of all letters and not only of A to Z.
