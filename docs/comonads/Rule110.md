## Rule110 — 1D Cellular Automaton via Stream/Zipper

**Category:** Comonad  
**Source:** `src/Comonads/Rule110.hs`  
**Tests:** `test/Comonads/Rule110Spec.hs`

### What it is

Rule 110 is a 1D elementary cellular automaton (Wolfram, 1983) that is
Turing-complete (Cook, 2004).  Each cell's next state is determined by
itself and its two immediate neighbours — a 3-cell neighbourhood.

```haskell
rule110Step :: Tape -> Int
rule110Step tape = table !! (4*l + 2*c + r)
  where (l, c, r) = neighbourhood tape
        table = [0,1,1,1,0,1,1,0]  -- Rule 110 in binary
```

One generation: `extend rule110Step`.

### Connection to coalgebra

Uustalu & Vene (2005) use cellular automata as the *motivating example*
for comonadic computation.  The automaton is a coalgebra for the stream
comonad: the step function `Tape → Tape` is a comonad homomorphism.

Connection: `/experiments/ontologies/biology` — `refinement-scheme.md`
uses coalgebraic unfold (ν-type) for biological refinement steps.

### Citations

- Uustalu, T. & Vene, V. (2005). *The Essence of Dataflow Programming*.
  https://cs.ioc.ee/~tarmo/papers/aplas05.pdf
- Cook, M. (2004). *Universality in Elementary Cellular Automata*.
  https://www.complex-systems.com/abstracts/v15_i01_a01/

### Related

- `Comonads.ListZipper` — provides the Zipper type used as Tape
- `Comonads.GameOfLife` — 2D version via Store
