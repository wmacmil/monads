## GameOfLife — Conway's Game of Life via Store

**Category:** Comonad  
**Source:** `src/Comonads/GameOfLife.hs`  
**Tests:** `test/Comonads/GameOfLifeSpec.hs`

### What it is

Conway's Game of Life implemented with the **Store comonad** over `(Int,Int)`.
This is the canonical demonstration that comonads elegantly capture
context-dependent computation.

```haskell
type Grid = Store (Int,Int) Bool

step :: Grid -> Bool   -- one cell's next state
nextGen :: Grid -> Grid
nextGen = extend step  -- coherently apply step at every focus
```

The key insight: `extend step` applies `step` to the store focused at every
possible coordinate simultaneously, producing the next generation.

### Why it matters

Cellular automata are the motivating example in Uustalu & Vene (2005, 2008).
The `extend` combinator perfectly captures the pattern:
"compute a new value at every point, using the local neighbourhood."

This also demonstrates that **comonads are objects**: each cell is an
object with a local `step` method that reads its neighbours via `peek`.

### Patterns

- `blinker` — period-2 oscillator
- `glider` — travelling pattern (period 4, net displacement 1)

### Citations

- Uustalu, T. & Vene, V. (2008). *Comonadic Notions of Computation*.
  https://cs.ioc.ee/~tarmo/papers/icalp08.pdf
- Overton, D. (2014). *Comonads in Haskell*.
  https://speakerdeck.com/dmoverton/comonads-in-haskell

### Related

- `Comonads.Store` — the underlying comonad
- `Comonads.Rule110` — same pattern, 1D automaton
