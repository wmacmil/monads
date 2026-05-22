## State — Pure Stateful Computation

**Category:** Monad  
**Source:** `src/Monads/State.hs`  
**Tests:** `test/Monads/StateSpec.hs`

### What it is

The State monad threads a mutable state value through a pure computation.
`State s a ≅ s → (a, s)`: each action receives the current state and produces
a result and the new state.

### The type

```haskell
newtype State s a = State { runState :: s -> (a, s) }

instance Monad (State s) where
  return x = State (\s -> (x, s))
  State f >>= g = State (\s ->
    let (a, s') = f s
    in runState (g a) s')
```

Key operations: `get`, `put`, `modify`, `gets`.

### Why it matters

State s arises from the adjunction (- × s) ⊣ (s → -), exactly the same
adjunction that yields the **Store comonad** — they are categorical mates.
`State s a ≅ s → (a, s)`, `Store s a ≅ (s → a, s)` — note the symmetry.

### Examples

- `push`/`pop`/`peek` — a functional stack
- `numberTree` — in-order tree node numbering with a fresh-ID counter

### Citations

- Wadler, P. (1992). *Monads for Functional Programming*.
  https://homepages.inf.ed.ac.uk/wadler/papers/marktoberdorf/baastad.pdf

### Related

- `Comonads.Store` — the categorical dual
- `Monads.ST` — State with actual mutable references (stronger)
