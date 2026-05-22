## List — Non-Determinism

**Category:** Monad  
**Source:** `src/Monads/List.hs`  
**Tests:** `test/Monads/ListSpec.hs`

### What it is

The List monad models *non-deterministic* computation: a `[a]` value
represents a computation that may yield zero, one, or many results.
`>>=` maps over all branches and concatenates: it is `concatMap`.

### The type

```haskell
instance Monad [] where
  return x = [x]
  xs >>= f = concatMap f xs
```

### Why it matters

List is the monad arising from the adjunction between **Set** and **Mon**
(the category of monoids).  Its unit η : A → [A] = `(:[])` (the singleton
list), its multiplication μ : [[A]] → [A] = `concat`.
This is the *free monoid monad*, making it directly connected to operad theory:
the free operad on a signature is also a kind of list monad.

### Examples

- `pairs` — Cartesian product via do-notation
- `pythagoreanTriples` — elegant triple enumeration
- `powerset` — all subsets
- `knightMoves` — chess knight reachability

### Citations

- Wadler, P. (1992). *Monads for Functional Programming*.
  https://homepages.inf.ed.ac.uk/wadler/papers/marktoberdorf/baastad.pdf

### Related

- `Monads.Free` — the Free monad generalises this to any functor
- `Comonads.CofreeRose` — Cofree [] = rose tree, dual list structure
