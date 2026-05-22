## CofreeRose — Rose Tree / Dendroidal Connection

**Category:** Comonad  
**Source:** `src/Comonads/CofreeRose.hs`  
**Tests:** `test/Comonads/CofreeRoseSpec.hs`

### What it is

The Cofree comonad over the list functor `[]` is a rose tree:

```haskell
data Cofree [] a  =  a  :<  [Cofree [] a]

instance Comonad (Cofree []) where
  extract   (x :< _)  = x
  duplicate w          = w :< map duplicate (unwrap w)
  extend f  w          = f w :< map (extend f) (unwrap w)
```

`extract` returns the root label; `extend f` replaces every node's label
with `f` applied to the subtree rooted at that node.

### Dendroidal Connection

**This is the most theory-connected module in the playground.**

`Cofree [] a` is precisely the carrier of the **free operad** on a set of
generators: a rooted planar tree with `a`-labels at internal nodes.

In the **dendroidal category Ω** (Cisinski–Moerdijk 2011):
- Objects are rooted trees
- The corolla with n leaves corresponds to an n-ary operation
- `Cofree [] a` enumerates the structured trees

Connection to `/experiments/idea-developer/dendrotope`: the Dendrotope kernel
uses rose trees (as `Cofree []`) as its "shape" type for dendroidal cells.
The `Dendrotope.Core` module's `Tree` type is isomorphic to `Cofree [] ()`.

### Examples

- `depth`, `size`, `paths` — structural queries
- `labelDepths` — annotate every node with `(label, depth)` using `extend`
- Dendroidal note: the sample tree matches a 2-level corolla in Ω

### Citations

- Cisinski, D.-C. & Moerdijk, I. (2011). *Dendroidal Sets as Models for Homotopy Operads*.
  https://arxiv.org/abs/0902.1954
- Berger, C. & Moerdijk, I. (2007). *Resolution of Coloured Operads*.
  https://arxiv.org/abs/math/0512576
- Uustalu, T. & Vene, V. (2008). *Comonadic Notions of Computation*.
  https://cs.ioc.ee/~tarmo/papers/icalp08.pdf

### Related

- `Comonads.Coiter` — Cofree f generalises CofreeRose
- `/experiments/idea-developer/dendrotope` — dendroidal kernel uses this exact structure
- `/experiments/github/2-operads` — operad theory with dendroidal sets
