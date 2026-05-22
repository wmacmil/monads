## Cont — Continuations

**Category:** Monad  
**Source:** `src/Monads/Cont.hs`  
**Tests:** `test/Monads/ContSpec.hs`

### What it is

The Cont monad is the "mother of all monads": every monad can be embedded in Cont.
`Cont r a ≅ (a → r) → r`: a value is a function that takes the rest of the
computation and runs it.

### The type

```haskell
newtype Cont r a = Cont { runCont :: (a -> r) -> r }

instance Monad (Cont r) where
  return x = Cont (\k -> k x)
  Cont m >>= f = Cont (\k -> m (\a -> runCont (f a) k))
```

Key operation: `callCC` (call with current continuation) — captures the
current continuation as a first-class value.

### Why it matters

Categorically, `Cont r` is the monad arising from the double-negation
adjunction `(- → r) ⊣ (- → r)^op`.  In logic this is the **double-negation
monad** (¬¬A), corresponding to a shift from intuitionistic to classical logic.
This means `callCC` corresponds to the law of excluded middle!

### Examples

- `addWithCallCC` — cap a sum at 100 using early return
- `earlyExit` — find the first element matching a predicate
- `chainCPS` — CPS composition as monadic bind

### Citations

- Wadler, P. (1994). *Monads and Composable Continuations*.
  https://homepages.inf.ed.ac.uk/wadler/papers/cont-monad/cont-monad.ps

### Related

- All other monads — Cont generalises them all
- `Monads.Free` — the Free monad also generalises; they are orthogonal
