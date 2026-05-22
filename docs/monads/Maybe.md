## Maybe — Failure / Optionality

**Category:** Monad  
**Source:** `src/Monads/Maybe.hs`  
**Tests:** `test/Monads/MaybeSpec.hs`

### What it is

The Maybe monad models computations that may fail to produce a value.
`Nothing` represents failure; `Just a` represents success with value `a`.
Bind (`>>=`) short-circuits on `Nothing`: the rest of the computation is skipped.

### The type

```haskell
data Maybe a = Nothing | Just a

instance Monad Maybe where
  return = Just
  Nothing >>= _ = Nothing
  Just x  >>= f = f x
```

### Why it matters

Maybe is the simplest useful monad and the standard gateway into the concept.
Categorically it is the monad arising from the adjunction between **Set**
and the category of *pointed sets* (sets with a chosen base point).
The unit η : A → Maybe A = `Just`, multiplication μ : Maybe (Maybe A) → Maybe A = `join`.

### Examples

- `safeDiv :: Int -> Int -> Maybe Int` — division that fails on zero
- `safeHead :: [a] -> Maybe a` — partial head
- `lookupChain` — chaining two Map lookups with do-notation
- `parsePositiveInt` — string-to-positive-int with failure

### Citations

- Wadler, P. (1992). *Monads for Functional Programming*.
  https://homepages.inf.ed.ac.uk/wadler/papers/marktoberdorf/baastad.pdf
- HaskellWiki: All About Monads — Maybe
  https://wiki.haskell.org/All_About_Monads#The_Maybe_monad

### Related

- `Monads.Either` — extends Maybe with a typed error value
- `Comonads.Env` — the categorical dual structure (environment pair)
