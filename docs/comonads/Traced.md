## Traced — Function from Monoid (Dual to Reader)

**Category:** Comonad  
**Source:** `src/Comonads/Traced.hs`  
**Tests:** `test/Comonads/TracedSpec.hs`

### What it is

`Traced m a ≅ m → a` (for a Monoid `m`).
`extract` applies to `mempty`; `extend` composes traces via `mappend`.

```haskell
instance Monoid m => Comonad (Traced m) where
  extract   f = f mempty
  duplicate f = \m -> \m' -> f (m <> m')
  extend g  f = \m -> g (\m' -> f (m <> m'))
```

### Why it matters

Traced is the dual of Reader: where Reader takes a fixed environment and
produces a value, Traced accumulates a trace and produces a value.
It implements the **Builder** and **Iterator** design patterns.

### Citations

- Kmett, E. *comonad* package.  
  https://hackage.haskell.org/package/comonad
- Shersh blog: *Comonadic builders*.
  https://chshersh.com/blog/2019-03-25-comonadic-builders.html

### Related

- `Monads.Reader` — the categorical dual
- `Comonads.Env` — Env + Traced = the full reader-writer duality
