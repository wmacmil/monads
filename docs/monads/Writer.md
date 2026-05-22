## Writer — Logging / Output Accumulation

**Category:** Monad  
**Source:** `src/Monads/Writer.hs`  
**Tests:** `test/Monads/WriterSpec.hs`

### What it is

The Writer monad accumulates an output value (a Monoid) alongside a computation.
`Writer w a ≅ (a, w)`: every action produces a result and appends to the log.

### The type

```haskell
newtype Writer w a = Writer { runWriter :: (a, w) }

instance Monoid w => Monad (Writer w) where
  return x = Writer (x, mempty)
  Writer (x, w) >>= f =
    let Writer (y, w') = f x
    in  Writer (y, w <> w')
```

Key operation: `tell :: w -> Writer w ()` appends to the log.

### Why it matters

Writer is dual to Env (the environment comonad).  The monoid constraint
is the price of "writing" — it ensures outputs compose.
Common `w` choices: `[String]` (log), `Sum Int` (counter), `Any` (flag).

### Examples

- `factorialW` — factorial with multiplication log
- `fibonacciW` — Fibonacci with step count (Sum Int)
- `processItems` — filtering with pass/fail audit trail
- `loggedSort` — insertion sort with swap log

### Citations

- Wadler, P. (1992). *Monads for Functional Programming*.
  https://homepages.inf.ed.ac.uk/wadler/papers/marktoberdorf/baastad.pdf

### Related

- `Comonads.Traced` — the categorical dual: `m → a`
- `Monads.Reader` — can be combined with Writer into Reader-Writer
