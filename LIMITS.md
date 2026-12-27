# Limits

There is no limit on the number of groups, on how deeply they are nested, or on the length of a text or a result, except memory. A program that
reads texts from strangers can set `maxResultBytes` for `Replace`.

## states
- Value: 4096, 65536, 64, 512
- Why: A pattern becomes matcher states, one for each character and a few for each repeat: `a{100}` has 100. The time for each character of a text
  is at most in proportion to them, so a pattern from a stranger needs a limit. 4096 is far more than a pattern written by hand has, and a
  character then takes about two tenths of a millisecond at worst on an Apple M1. The pattern itself has the same limit, 4096 characters. Working storage is an array, and arrays in Oberon have a
  fixed length, so there are four: for 64, 512, 4096 and 65536 states. A pattern pays for the smallest that holds it.
- At the limit: `TooLarge`, before any repeat is written out. Set `maxStates` and `maxPattern` for a large pattern of your own, up to 65536.

## parts-of-a-pattern
- Value: 136, 256, 8200, 12352, 131080, 196672
- Why: While a pattern is read, a character gives at most two nodes of its tree and three ranges of characters. So the arrays for
  patterns of 64, 4096 and 65536 characters have twice as many nodes and 8 more, and three times as many ranges and 64 more. The 8 are for the ends,
  and the 64 for the classes such as `\w`, which are kept once.
- At the limit: no pattern can need more.

## numbers-in-a-pattern
- Value: 1000000000
- Why: Reading a repeat count or the number of a group stops growing here, so that no number of digits can run over an `INTEGER`.
- At the limit: a count or a group this large is refused anyway.

## pages
- Value: 1024
- Why: Bytes are collected in an array of this size and then added to a `BYTES`.
- At the limit: the next page begins.

## fixed-by-the-standard
- Value: 1114111, 55296, 57344
- Why: Unicode ends at the first, 10FFFFH. The other two are the first surrogate, which is no character, and the first character behind them.
- At the limit: a class that is negated never contains a surrogate.

## two-for-each-state
- Value: 128, 1024, 8192, 131072
- Why: A state leads to at most two others, and a search keeps two lists of states: for this character and for the next one. So these arrays have two
  places for each state.
- At the limit: a pattern with more states takes the next size, or is `TooLarge`.

## widths
- Value: 12, 3, 4, 8, 7
- Why: An instruction of a compiled pattern has 12 bytes: 1 for its kind, 3 for its depth and 4 for each of its two numbers. A position in a match has 8
  bytes. A byte has 8 bits, 0 to 7.
- At the limit: 65536 states and all positions fit.

## classes
- Value: 6, 5
- Why: There are six of them, 0 to 5: `\d`, `\D`, `\w`, `\W`, `\s` and `\S`.
- At the limit: there is no seventh.

## letters
- Value: 65, 97
- Why: The codes of `A` and `a`. Only the letters from A to Z have another case here.
- At the limit: nothing else can stand there.

## groups-in-a-match
- Value: 2
- Why: A group has a start and an end. Group 0, the whole match, has the first two numbers.
- At the limit: nothing else can stand there.
