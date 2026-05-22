## Identity — Trivial Comonad

**Category:** Comonad  
**Source:** `src/Comonads/Identity.hs`  
**Tests:** `test/Comonads/IdentitySpec.hs`

### What it is

The Identity comonad wraps a single value in a trivial context.
It is the baseline for understanding comonad laws and structure.

```haskell
newtype Identity a = Identity { runIdentity :: a }

instance Comonad Identity where
  extract   (Identity x) = x
  duplicate (Identity x) = Identity (Identity x)
  extend f  w            = Identity (f w)
```

### The comonad laws

```
extract . duplicate        = id           (left counit)
fmap extract . duplicate   = id           (right counit)
duplicate . duplicate      = fmap duplicate . duplicate  (coassociativity)
```

These are exactly dual to the monad laws (`return`, `join`).

### Why it matters

Identity is to comonads what the Identity monad is to monads: the trivial
instance that lets you test laws and understand the interface before
moving to richer contexts.

### Citations

- Uustalu, T. & Vene, V. (2008). *Comonadic Notions of Computation*.
  https://cs.ioc.ee/~tarmo/papers/icalp08.pdf

### Related

- `Comonads.Coiter` — `Cofree Identity a` = infinite stream
- `Monads.IOMonad` — the Identity monad underlies many monad transformers
