# Regex · phase 7

Reserved package. Supply a bounded compiled matcher in pure Oberon. See the ecosystem proposal `0005-blessed-types.md` for the future compiler integration. Dynamic compilation and a compile-time matcher literal have different failure paths.

## First matching contract

- [ ] Define `Regex.Program` as an opaque record holding a maximum of 256 instructions and 128 class ranges inline. Limit source to 1,024 scalars and grouping depth to 32. Begin with literal Unicode scalars, dot except LF, ASCII ranges, concatenation, alternation, grouping, anchors, `?`, `*` and `+`. Reject unknown escapes and unsupported syntax with an exact position.
- [ ] Use Thompson-style instructions and two bounded state lists. Deduplicate epsilon closures by instruction index. Charge one step per attempted transition and closure visit. Bound scratch by instruction count independent of input length. Exhausting the work budget returns `WorkLimit` and preserves the caller’s match result. Default to one million steps in a convenience wrapper.

```oberon
PROCEDURE Compile*(pattern: STRING; VAR program: Program;
                   VAR errorAt: INTEGER): INTEGER;
PROCEDURE Full*(program: Program; candidate: STRING; budget: INTEGER;
                VAR matched: BOOLEAN): INTEGER;
```

```oberon
status := R.Compile("^[a-z]+$", identifier, at);
IF status = R.Ok THEN
  status := R.Full(identifier, name, 1000000, valid)
END
```

Use STRING scalar positions throughout, with −1 for absent diagnostics. Build into a temporary bounded program and publish only after validation and patching all instructions. Preserve the previous value on `Syntax`, `Unsupported` or `TooLarge`. Programs own compiled data. Copies are independent, reads share no mutable state. Refuse an uninitialized program or negative budget without changing matched. Repeating Full with more budget restarts matching. Separate Match versus Search by procedure name. Full always consumes the entire candidate.

## Integration and evidence

- [ ] Check empty alternatives explicitly in the grammar. Reject malformed `[z-a]`, unmatched parentheses and a dangling escape. Exercise `(a|aa)*b` on long a-only input with growing lengths and a fixed low work cap. Verify no recursive backtracking, stable memory, no publication on exhaustion and that nested nullable repeats terminate.
- [ ] Verify both compiler builds with an independent matcher restricted to the same grammar. Measure matching cost separately from compilation. Avoid a mandatory Unicode package by deferring property escapes and case folding.
- [ ] Propose `"^[a-z]+$"::regex` only after defining build-time diagnostics and version binding. Its result is a callable matcher, potentially a generated procedure over immutable code. Resolve resource errors before promising a BOOLEAN-only callable. No runtime `::`, generic values, stored closures, backreferences or unbounded captures.

## 023 · regex · olog

Filter lines under caller-selected compile and match limits.

Start with Regex.Full on "error" and "error2" against error[0-9]+. Only the second matches. Give Compile a caller-selected instruction, class, depth and source budget in place of the suggested inline ceilings. Accept the measured exact fit, reject one less with position and keep the previous program. Check that WorkLimit never becomes mismatch. No compiler extension is required.

**Oberon Patterns.** Assess preflight and commit with this consumer. Use caller-selected limits for growth and separate portable fixture checks from provider and platform checks.
