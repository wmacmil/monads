## ListZipper — Focused List / Cellular Automata

**Category:** Comonad  
**Source:** `src/Comonads/ListZipper.hs`  
**Tests:** `test/Comonads/ListZipperSpec.hs`

### What it is

A list zipper is a list with a distinguished focus, and context on both sides:

```haskell
data Zipper a = Zipper [a] a [a]  -- (left reversed, focus, right)

instance Comonad Zipper where
  extract   (Zipper _ x _) = x
  duplicate z = Zipper (tail (iterate left z)) z (tail (iterate right z))
```

`duplicate` gives a zipper of zippers: each position as its own focus.

### McBride's theorem

The zipper for a regular type T is its *derivative* ∂T (McBride 2001).
For lists: ∂([a]) = ([a], [a]) — a pair of lists — exactly the zipper.
Every zipper is a comonad; this is a theorem, not a coincidence.

### Examples used

- `neighbourhood` — the 3-element window around the focus
- `Rule110` — `extend rule110Step` implements the automaton

### Citations

- McBride, C. (2001). *The Derivative of a Regular Type is its Type of One-Hole Contexts*.
  https://strictlypositive.org/diff.pdf

### Related

- `Comonads.Rule110` — uses ListZipper for 1D automaton
- `Comonads.Stream` — unidirectional version
