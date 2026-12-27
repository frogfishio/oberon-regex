# @oberon/regex

Regular expressions for Oberon-07z. Compile a pattern once, then match, find, replace and split text.
**The time grows with the length of the text and no faster, for every pattern**, also when you find, replace or split at every match. So a
pattern or a text from a stranger cannot make your program hang. The price is that a few features are missing which cannot be had
that way, above all backreferences, and lookahead and lookbehind: see [Not supported](#not-supported).

```oberon
MODULE Main;
IMPORT Regex, Con := IO.Console;

(* Patterns are easiest to write as "..."::raw, where a backslash is just a backslash. *)
PROCEDURE main(): INTEGER;
CONST Dates = "(?<year>\d{4})-(?<month>\d\d)-(?<day>\d\d)"::raw;
VAR date, comma: Regex.Program; m: Regex.Match; pieces: Regex.Pieces;
    text, piece, result: STRING; at, status: INTEGER; found: BOOLEAN;
BEGIN
  status := Regex.Compile(Dates, date, at);
  IF status # Regex.Ok THEN status := Con.ErrorLine(Regex.Explain(Dates))
  ELSE
    ASSERT(Regex.Matches(date, "2026-12-26"));

    text := "Opened 2026-01-05, closed 2026-12-26.";
    found := Regex.Find(date, text, 0, m);
    WHILE found DO
      status := Con.PrintLine("year " + Regex.GroupNamed(m, "year") + " in " + Regex.Group(m, 0));
      found := Regex.FindNext(date, m)
    END;

    status := Regex.Replace(date, text, "${day}/${month}/${year}", result);
    ASSERT(result = "Opened 05/01/2026, closed 26/12/2026.");
    status := Con.PrintLine(result);

    status := Regex.Compile("\s*,\s*"::raw, comma, at);
    Regex.Split(comma, "red , green,blue", pieces);
    WHILE Regex.NextPiece(pieces, piece) DO status := Con.PrintLine(piece) END
  END;

  status := Regex.Compile("(open", date, at);
  ASSERT((status = Regex.Syntax) & (at = 0));
  status := Con.PrintLine(Regex.Explain("(open"));
  RETURN 0
END main;
END Main.
```

In an ordinary string literal each backslash must be doubled: `"\\d+"`. The compiler refuses `"\d+"`.

## Install

The commands below use a Unix shell. Gritpack shows you the [Oberon](https://oberonlang.org) compiler licence and asks you to accept it.

```sh
curl -fsSL https://get.gritpack.org/install/gritpack | sh
export PATH="$HOME/.frogfish/gritpack/bin:$PATH"
gritpack install oberon
oberon new demo
cd demo
gritpack add @oberon/regex 1.0.0
gritpack add @oberon/stdlib 1.0.0
```

Then put the program above in `src/main.ob` and run it with `oberon run`.

## Interface

```oberon
PROCEDURE Compile*(pattern: STRING; VAR program: Program; VAR at: INTEGER): INTEGER;
PROCEDURE CompileAnyCase*(pattern: STRING; VAR program: Program; VAR at: INTEGER): INTEGER;
PROCEDURE CompileWith*(pattern: STRING; options: Options; VAR program: Program; VAR at: INTEGER): INTEGER;
PROCEDURE Defaults*(VAR options: Options);   (* anyCase, lines, maxPattern, maxStates, maxResultBytes *)
PROCEDURE Explain*(pattern: STRING): STRING;
PROCEDURE Describe*(status: INTEGER): STRING;
PROCEDURE Escaped*(text: STRING): STRING;
PROCEDURE Groups*(program: Program): INTEGER;
PROCEDURE GroupIndex*(program: Program; name: STRING): INTEGER;

PROCEDURE Matches*(program: Program; text: STRING): BOOLEAN;
PROCEDURE MatchWhole*(program: Program; text: STRING; VAR m: Match): BOOLEAN;
PROCEDURE Contains*(program: Program; text: STRING): BOOLEAN;
PROCEDURE Find*(program: Program; text: STRING; from: INTEGER; VAR m: Match): BOOLEAN;
PROCEDURE FindNext*(program: Program; VAR m: Match): BOOLEAN;

PROCEDURE Group*(m: Match; n: INTEGER): STRING;
PROCEDURE GroupNamed*(m: Match; name: STRING): STRING;
PROCEDURE Span*(m: Match; n: INTEGER; VAR start, count: INTEGER): BOOLEAN;

PROCEDURE Replace*(program: Program; text, with: STRING; VAR result: STRING): INTEGER;
PROCEDURE Split*(program: Program; text: STRING; VAR pieces: Pieces);
PROCEDURE NextPiece*(VAR pieces: Pieces; VAR piece: STRING): BOOLEAN;
```

- `Compile` gives a `Program`. A program is a plain value: assign it, keep it in a record, use it from anywhere.
  Nothing needs closing. What a program holds inside may change in any version, so do not store its bytes. If `Compile` fails, the old program is unchanged and `at` is the position of the fault.
  On success `at` is -1.
- `CompileAnyCase` is the same, but `A` to `Z` and `a` to `z` match in either case, also in sets and ranges:
  `[^a]` refuses `A` too. No other letter folds, so `é` and `É` stay different.
- `CompileWith` takes options. Call `Defaults` first, then set the ones you want. `anyCase` does what
  `CompileAnyCase` does, and `lines` turns on [line mode](#line-mode). The three others are [limits](#limits).
  With the defaults it is the same as `Compile`.
- `Explain` says what is wrong with one pattern, such as `the group is never closed, at position 0`.
  `Describe` says what a status means.
- `Matches` and `MatchWhole` ask whether the pattern matches the *whole* text. `Contains` and `Find` look for it
  anywhere in the text.
- `Find` gives the first match that starts at `from` or later. `m.start` and `m.count` say where it is.
  `^` and `\b` still look at the text before `from`. If `from` is negative or past the end, there is no match.
- `FindNext` gives the match after `m`, in the same text. It continues at the end of `m`, or one character
  further if `m` was empty. So it always advances, and each empty match is given once.
  Go through all matches with `FindNext` and not with `Find` and a new `from`: only `FindNext` is
  [linear for every pattern](#time-and-memory). That holds for one program for each `Match`: if you give two programs in turn to the same one,
  what was learned for the first is forgotten each time.
- `Group(m, n)` is the text of group `n`. Group 0 is the whole match. A group that took no part in the match gives
  `""`; use `Span` to tell that apart from a group that matched the empty text.
- `GroupNamed(m, "year")` is the text of the group written `(?<year>...)`. `GroupIndex(program, "year")` is its number,
  for use with `Span`, or -1 if the pattern has no such group. Upper and lower case differ in names, always.
- `Replace` replaces every match. In the replacement `$0` to `$9`, `${10}` and `${year}` are groups, and `$$` is a dollar sign.
  To insert text that you do not control, double its dollar signs first.
- `Split` and `NextPiece` give the text between the matches. There is always at least one piece, and pieces can be
  empty: `","` splits `",a"` into `""` and `"a"`. An empty match splits only where it leaves text on both sides,
  so `x*` splits `"axxbc"` into `a`, `b`, `c`. Groups are not added to the pieces.
- `Escaped` gives a pattern that matches exactly the given text.

When a call returns FALSE or fails, its other outputs are unchanged, apart from `at`.
A program that was never compiled matches nothing, not even the empty text.
A programmer error traps in two calls only: `Group` with a number, or `GroupNamed` with a name, that the pattern does
not have, or either of them with an `m` that holds no match.

### Line mode

With the option `lines`, `^` also matches right after each line feed, and `$` also right before each one. `.`, `Matches`
and `MatchWhole` do not change.

```oberon
Regex.Defaults(options); options.lines := TRUE;
status := Regex.CompileWith("^(?<key>\w+)=(?<value>.*)$"::raw, options, setting, at);
```

Only the line feed counts. In a text with `\r\n` the carriage return is the last character of its line, so write `\r?$`.
A text that ends in a line feed has one more, empty line after it: `^$` matches there.

## Statuses

| Status | Meaning | From |
|---|---|---|
| Ok | Done | Every Compile call, Replace |
| Syntax | The pattern is malformed | Every Compile call |
| Unsupported | The pattern uses a feature listed under "Not supported" | Every Compile call |
| TooLarge | The pattern or the result is over a limit | Every Compile call, Replace |
| BadReplacement | A `$` is not `$0` to `$9`, `${n}`, `${name}` or `$$`, or there is no such group. `$10` is refused; write `${10}` or `${1}0` | Replace |

## Patterns

| Pattern | Matches |
|---|---|
| `abc` | itself |
| `.` | any character except a line feed |
| `\d` `\w` `\s` | an ASCII digit; an ASCII letter, digit or `_`; a space, tab, line feed, carriage return, vertical tab or form feed |
| `\D` `\W` `\S` | any other character, so `\W` matches `é` |
| `\n` `\r` `\t` | line feed, carriage return, tab |
| `\.` | an ASCII punctuation character or space, taken literally |
| `[a-z_]` `[^a-z]` | one character in the set, or not in it. `]` is literal when it comes first, `-` when first, last or right after a range, so `[a-b-c]` is `a`, `b`, `-` and `c` |
| `(x)` `(?:x)` | `x`, with or without a capture group |
| `(?<name>x)` | `x`, with a capture group that has a name and also a number, counted with the others. A name is an ASCII letter or `_`, then letters, digits or `_`. No two groups share one |
| `x\|y` | `x`, or else `y`. Either may be empty |
| `x?` `x*` `x+` `x{3}` `x{3,}` `x{3,5}` | a repeated `x`, as many times as possible |
| `x??` `x*?` `x+?` `x{3,5}?` | the same, as few times as possible |
| `^` `$` | the start and the end of the whole text; in line mode also of each line |
| `\b` `\B` | a place where a word (`\w`) starts or ends, or any other place |

A character is one Unicode scalar, and every position counts scalars, as `STRING` does.

The leftmost match wins. Among matches that start there, the one a backtracking matcher would try first wins, as
in Python: `a|ab` finds `a` in `ab`. A group inside a repeat keeps its last value. When the repeated pattern can
match the empty text, an optional turn that does so ends the repeat.

Four points differ from some other libraries:

- Outside line mode `$` matches only at the very end, never before a final line feed. `^\d+$` does not accept `"12\n"`.
- A named group is written `(?<name>x)`, as in Perl, .NET, Java and JavaScript, not `(?P<name>x)`. `Explain` says so.
- A `{` that does not start a repeat count is an error. Write `\{`.
- After an empty match, `FindNext` does not look for a longer one at the same position. Python's `finditer` does.

### Not supported

Left out for the sake of the time: backreferences such as `\1`, for which nobody knows a way that is fast for every pattern, and lookahead,
lookbehind, atomic groups and possessive repeats, which exist to steer a matcher that backtracks. This one does not.

Also left out: inline flags such as `(?i)` and `(?m)` (use `CompileWith`), `[:alpha:]`, `\A`, `\Z`, `\p{...}`, and hexadecimal or other numeric
escapes. Each is refused as `Unsupported` at its own position. To match a character by number, put it in the pattern with an ordinary literal,
such as `"\u{E9}"`.

## Limits

There is no limit on groups, on nesting, on a text or on a result, except memory. The others are in the `Options`:

| Option | Default | |
|---|---|---|
| `maxPattern` | 4096 | characters in a pattern, at most 65536 |
| `maxStates` | 4096 | matcher states after repeats are written out: `a{100}` needs 100, and one more ends the pattern. Also the largest repeat count. At most 65536 |
| `maxResultBytes` | `Unlimited` | UTF-8 bytes in the result of `Replace` |

The size is worked out before any repeat is expanded. Keep the first two for a pattern from a stranger, and raise them for a large one of
your own. Compiling such a large pattern can take time that grows with the square of its length: 4,000 named groups took 1.1 s.
Set `maxResultBytes` when the text comes from a stranger: many short matches with a long replacement make a result many times as long as the text.

```oberon
Regex.Defaults(options); options.maxResultBytes := 1048576;
status := Regex.CompileWith("\s+"::raw, options, spaces, at);
```

[LIMITS.md](LIMITS.md) gives the reason for each number.

## Time and memory

Every call takes time in proportion to the text, for every pattern, and so does going through all matches with `FindNext`, `Replace`
or `Split`. The factor is at most in proportion to the number of matcher states.

Finding every match is the hard part. With `a*b|a` in `aaaa...` each search has to read to the end of the text before it can settle for one
`a`. The library notices when such searches have read more than the text once again, and then marks from the end where a match can still be completed.
After that no search reads beyond its match.

All matches of a pattern, with `Find` and `FindNext`, on an Apple M1 in an optimized build, in seconds of processor time:

| Pattern | Text | 100,000 characters | 200,000 | 400,000 |
|---|---|---|---|---|
| `a*b\|a` | only `a` | 0.15 | 0.33 | 0.63 |
| `(a)*b\|(a)` | only `a` | 0.35 | 0.54 | 1.07 |
| 101 words, then `.*!`, then `w` | words | 1.56 | 3.09 | 6.47 |

| Pattern | Text | 1,000,000 characters | 2,000,000 | 4,000,000 |
|---|---|---|---|---|
| `(a*)*b` | only `a` | 0.26 | 0.51 | 1.00 |
| a date with three named groups | two dates in 38 characters | 0.38 | 0.68 | 1.43 |
| `\w+` | the same | 0.27 | 0.55 | 1.10 |
| an email address with three groups | one in 44 characters | 0.34 | 0.70 | 1.26 |

`(?:a?){200}a{200}` takes 0.03, 0.07 and 0.14 s for 5,000, 10,000 and 20,000 characters.

Long lists of words are not its strength: with 500 words as alternatives each character of the text costs about 40 µs. Find the words with `\w+` instead, and
look each one up in a sorted list of your own.

Working storage depends on the pattern: about 11 KiB for a small one, and about 0.7 MiB for 4096 states. The marks take a bit for each state at
about 2 √n places in a text of n characters.

The matcher indexes `STRING` directly. The language definition does not promise that this takes constant time, but
in Oberon 1.2.0 it does.

The library needs a heap and does not build with `--heap none`.

## Running the tests

```sh
git clone https://github.com/frogfishio/oberon-regex.git
cd oberon-regex
gritpack sync
oberon run --member tests
oberon run --member tests/oracle
oberon run --member tests/hostile
oberon run --member examples
```

Exit status 0 means that every test passed. A failure names the line that failed. To measure how the time grows with the text:

```sh
cp tests/hostile/Growth.ob tests/hostile/src/Main.ob
oberon build . --member tests/hostile -O -o growth
sh tests/hostile/growth.sh ./growth
```

Then `git checkout tests/hostile/src/Main.ob` brings the other test back.

## Checks

`tests` holds cases worked out by hand. `tests/hostile` holds exponential patterns, and patterns whose searches all read to the end of the text, also
with many names and in line mode. `tests/refusals` holds the calls that must trap. `tests/oracle` compares the
library with two independent sources, for the matches, groups, replacements and pieces:

- 2000 random cases, 500 of them ignoring case, with the recorded answers of Python 3.14.10's `re`. They have no
  names and no line mode.
- 4000 random cases with names, line mode and line feeds, against a second, simple matcher in `tests/oracle/src/Model.ob`
  that shares no code with the library. It has to agree with the recorded answers too.

The tests need neither Python nor a network.

All of this was checked on macOS arm64 and Linux x86-64 with Oberon 1.2.0, in debug and optimized builds.

## Licence

MIT, see [LICENSE](LICENSE).
