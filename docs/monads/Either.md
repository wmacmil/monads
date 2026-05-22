## Either — Typed Error Handling

**Category:** Monad  
**Source:** `src/Monads/Either.hs`  
**Tests:** `test/Monads/EitherSpec.hs`

### What it is

The Either monad attaches a typed error value to failures.
`Left e` carries an error; `Right a` carries a successful value.
Bind short-circuits on `Left`, propagating the first error encountered.

### The type

```haskell
data Either e a = Left e | Right a

instance Monad (Either e) where
  return = Right
  Left e  >>= _ = Left e
  Right x >>= f = f x
```

### Why it matters

Either provides *typed* error handling — the error type `e` is tracked
statically.  This makes it vastly more useful than exceptions for pure
validation and parsing pipelines.
Categorically, `Either e` is the coproduct monad for a fixed error type.

### Examples

- `parseAge`, `parseName`, `validateEmail` — independent validators
- `parseUser` — composes validators in sequence, failing on the first error
- `safeDiv` — division with a string error on zero

### Citations

- Wadler, P. (1992). *Monads for Functional Programming*.
  https://homepages.inf.ed.ac.uk/wadler/papers/marktoberdorf/baastad.pdf
- Liang, Hudak & Jones (1995). *Monad Transformers and Modular Interpreters*.
  https://web.cecs.pdx.edu/~mpj/pubs/modinterp.pdf

### Related

- `Monads.Maybe` — Either without a typed error
- `Monads.Cont` — can express early exit with typed "escape" values
