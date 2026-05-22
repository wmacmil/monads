## Store — Cursor in State Space (Dual to State)

**Category:** Comonad  
**Source:** `src/Comonads/Store.hs`  
**Tests:** `test/Comonads/StoreSpec.hs`

### What it is

Store models a focused position in an infinite space of values:

```haskell
data Store s a = Store (s -> a) s   -- (lookup function, current position)

instance Comonad (Store s) where
  extract   (Store f s)   = f s
  duplicate (Store f s)   = Store (\s' -> Store f s') s
  extend g  w@(Store _ s) = Store (\s' -> g (seek s' w)) s
```

Key operations: `pos` (current position), `peek` (value at another position),
`seek`/`seeks` (move the focus).

### Lens connection

Store is the **costate comonad**.  Every van Laarhoven lens `Lens s a` is
a coalgebra for the Store comonad:

```haskell
type Lens s a = s -> Store a s
```

This makes Store central to the theory of optics and profunctor lenses.
Connection: `/experiments/github/topos/institutions` uses this lens/costate relationship.

### Why it matters

Store is the categorical dual of the State monad.  Where State threads
a state value through a computation, Store represents a space of values
indexed by states, with a distinguished focus.

### Examples

- 1D integer grid with neighbourhood sum and smoothing
- Lens coalgebra demonstration

### Citations

- Kmett, E. *comonad* package. https://hackage.haskell.org/package/comonad

### Related

- `Monads.State` — the categorical dual
- `Comonads.GameOfLife` — 2D Store for Conway's Game of Life
