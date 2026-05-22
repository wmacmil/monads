## Free — Free Monad / DSL Construction

**Category:** Monad  
**Source:** `src/Monads/Free.hs`  
**Tests:** `test/Monads/FreeSpec.hs`

### What it is

The Free monad over a functor `f` is the "most general" monad with effects
shaped like `f`:

```haskell
data Free f a = Pure a | Free (f (Free f a))
```

Any functor `f` gives a Free monad.  Computations are built as trees;
interpretation provides an algebra (natural transformation `f ⊸ m`) that
reduces the tree to any target monad `m`.

### Why it matters

Free monads separate **description** from **interpretation**: the same
`Free f a` program can be interpreted in multiple ways (IO for production,
pure list for testing, pretty-printer for debugging).

**Operad connection**: The free monad on a signature functor Σ is the *term monad*;
its algebras are Σ-algebras.  This is the algebraic semantics of DSLs.
Connection to `/experiments/ontologies/complexity` algebraic/coalgebraic
prompt models: Free corresponds to the algebraic (fold) layer.

**Dual**: `Comonads.Coiter` is the categorical dual — `Cofree f a`.

### Examples

- `ConsoleF` — a two-operation DSL (PrintLine, ReadLine)
- `greetUser` — a console program as a Free tree
- `runPure` — pure interpreter (no IO) for testing
- `runIO` — IO interpreter via `foldFree`

### Citations

- Swierstra, W. (2008). *Data Types à la Carte*.
  https://www.cs.ru.nl/~wouters/Publications/DataTypesALaCarte.pdf
- Kmett, E. `free` package.
  https://hackage.haskell.org/package/free

### Related

- `Comonads.Coiter` — the dual: `Cofree f a`
- `/experiments/ontologies/complexity` — algebraic prompt models
