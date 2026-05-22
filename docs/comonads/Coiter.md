## Coiter — Dual to Free Monad / Corecursion

**Category:** Comonad  
**Source:** `src/Comonads/Coiter.hs`  
**Tests:** `test/Comonads/CoiterSpec.hs`

### What it is

Coiter (= Cofree) is the categorical dual of the Free monad:

```
Free   f a  =  Pure a  |  Free (f (Free f a))    -- least fixed point
Cofree f a  =  a  :<  f (Cofree f a)              -- greatest fixed point
```

Where Free builds *finite* inductive trees, Cofree builds *coinductive*
(potentially infinite) structures.  Any functor `f` generates a Cofree comonad.

Special cases:
- `Cofree Identity` ≅ Stream
- `Cofree []`       ≅ Rose tree (see `CofreeRose`)
- `Cofree Maybe`    ≅ Non-empty list spine

### Duality table

| Monad / algebra      | Comonad / coalgebra         |
|---------------------|-----------------------------|
| `Free f a` (tree)   | `Cofree f a` (costream)     |
| `foldFree` (fold)   | `unfoldCofree` (unfold)     |
| initial algebra     | final coalgebra             |
| `liftF` (inject)    | `extract` (project)         |

### Citations

- Kmett, E. `free` package.  https://hackage.haskell.org/package/free
- Milewski, B. (2017). *Comonads*.
  https://bartoszmilewski.com/2017/01/02/comonads/

### Related

- `Monads.Free` — the categorical dual
- `Comonads.CofreeRose` — `Cofree []`
- `Comonads.Stream` — `Cofree Identity`
