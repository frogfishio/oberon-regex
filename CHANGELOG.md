# Changelog

## 1.0.0

- The first version.
- Compile a pattern into a value that can be assigned and shared.
- Ignore the case of ASCII letters with `CompileAnyCase`.
- Name groups with `(?<name>x)`; read them with `GroupNamed` and `GroupIndex`, and write `${name}` in a replacement.
- Let `^` and `$` match at every line with the option `lines` of `CompileWith`.
- Match, find, iterate, replace and split in time in proportion to the text, without backtracking.
- Report the status, position and a plain explanation for a pattern that is refused.
