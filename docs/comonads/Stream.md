## Stream — Infinite Focused Sequence

**Category:** Comonad  
**Source:** `src/Comonads/Stream.hs`  
**Tests:** `test/Comonads/StreamSpec.hs`

### What it is

An infinite stream is a comonad where `extract` returns the head and
`extend` applies a neighbourhood function at every position:

```haskell
data Stream a = a :> Stream a

instance Comonad Stream where
  extract   (x :> _)  = x
  duplicate s = s :> duplicate (tail' s)
  extend f  s = f s :> extend f (tail' s)
```

This models **signal processing**: `extend avgWindow` computes a running
average filter.

### Citations

- Uustalu, T. & Vene, V. (2005). *The Essence of Dataflow Programming*.
  https://cs.ioc.ee/~tarmo/papers/aplas05.pdf

### Related

- `Comonads.ListZipper` — bidirectional; Stream is one-directional
- `Comonads.Rule110` — Stream drives 1D cellular automata
- `Comonads.Coiter` — `Cofree Identity` ≅ Stream
