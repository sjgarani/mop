# Variants

All variants share one knowledge base: `openspec/specs/` for behavior and the
rest of `knowledge/` for everything else. Variants differ little, so this file
records **only what is particular** to each one.

The **primary variant** is the reference: knowledge describes it unless a note
says otherwise (`scripts/mop variant primary` shows or changes it). URL and
tracked branch of each variant: `scripts/mop variant list`.

| Variant | Purpose | Status |
|---|---|---|
<!-- mop:variants-end (scripts/mop adds rows above this line) -->

## Particularities

Add a section only for a variant that differs from the primary, and only with
the differences: build or toolchain changes, features present or absent,
behavior that differs (also marked in the specs), how fixes reach it.

<!--
### `v1-lts`

- Build: uses GCC 7; `make legacy` instead of `make`.
- No support for feature X (spec `x-import`, marked `Variants:`).
- Porting: fixes are cherry-picked from the primary; never forward-ported.
-->
