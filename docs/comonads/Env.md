## Env — Environment Pair (Dual to Writer)

**Category:** Comonad  
**Source:** `src/Comonads/Env.hs`  
**Tests:** `test/Comonads/EnvSpec.hs`

### What it is

`Env e a ≅ (e, a)`: a value paired with an environment.
`extract` discards the environment; `ask` reads it; `local` transforms it.

```haskell
instance Comonad (Env e) where
  extract (e, a) = a
  duplicate (e, a) = (e, (e, a))
  extend f w = (ask w, f w)
```

### Sheaf connection

In sheaf theory, restriction maps send a section over an open set to its
restriction over a smaller open.  The Env comonad models the *stalk* at a
point: the environment `e` is the germ of the sheaf context.
Connection: `/experiments/topologies` — sheaf restriction = comonadic extension.

### Citations

- Uustalu, T. & Vene, V. (2005). *The Essence of Dataflow Programming*.
  https://cs.ioc.ee/~tarmo/papers/aplas05.pdf

### Related

- `Monads.Writer` — the categorical dual (`(a, w)` monad)
- `Comonads.Store` — generalises Env by adding a lookup function
