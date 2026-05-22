## Reader — Environment / Dependency Injection

**Category:** Monad  
**Source:** `src/Monads/Reader.hs`  
**Tests:** `test/Monads/ReaderSpec.hs`

### What it is

The Reader monad threads a read-only environment through a computation
without passing it explicitly at every call site.
`Reader r a ≅ r → a`: every action is a function waiting for configuration.

### The type

```haskell
newtype Reader r a = Reader { runReader :: r -> a }

instance Monad (Reader r) where
  return x = Reader (const x)
  m >>= f  = Reader (\r -> runReader (f (runReader m r)) r)
```

Key operations: `ask`, `asks`, `local`.

### Why it matters

Reader encodes *dependency injection* at the type level.  It also arises
from the same product adjunction (- × r) ⊣ (r → -) that produces the
Store comonad — showing that monad and comonad are **mates** from a single
adjunction.  The dual structure is `Comonads.Env`.

### Examples

- `greet`, `fullGreeting` — config-driven greeting with indentation and debug flag
- `evalExpr` — a mini expression evaluator with a variable environment

### Citations

- Jones, M.P. (1995). *Functional Programming with Overloading and Higher-Order Polymorphism*.
  https://web.cecs.pdx.edu/~mpj/pubs/springschool95.pdf

### Related

- `Comonads.Env` — the categorical dual: environment as context, not parameter
- `Monads.Writer` — the two can be combined into RWS
