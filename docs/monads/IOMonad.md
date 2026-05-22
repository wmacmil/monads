## IO — Real-World Effects

**Category:** Monad  
**Source:** `src/Monads/IOMonad.hs`  
**Tests:** `test/Monads/IOMonadSpec.hs`  
**Sandbox:** `sandbox/IO/sample.txt`

### What it is

The IO monad is Haskell's mechanism for sequencing real-world effects
(file I/O, network, clocks) while maintaining referential transparency
everywhere else.  `IO a` is an *abstract description* of an action; the
runtime executes exactly the single `IO ()` value bound to `main`.

### The type

```haskell
-- IO is abstract; conceptually:
newtype IO a = IO (RealWorld -> (a, RealWorld))
```

The `>>=` operator sequences IO actions by threading the `RealWorld` token,
enforcing temporal ordering without exposing the state explicitly.

### Why it matters

Moggi (1991) showed that IO fits the monad pattern.  Haskell's adoption of
this insight (Peyton Jones & Wadler 1993) resolved the fundamental tension
between pure functional programming and side effects.
IO is the *universal effect monad*: all other effects (State, Reader, etc.)
can be embedded into IO via `liftIO`.

### Examples

- `countLines` — count lines in a file
- `wordFrequency` — build a word frequency map from a file
- `copyFile'` — copy with a header
- `interactiveEcho` — pure line-numbering function (testable without IO)

### Citations

- Moggi, E. (1991). *Notions of Computation and Monads*.
  https://www.cs.cmu.edu/~crary/819-f09/Moggi91.pdf
- Peyton Jones, S. & Wadler, P. (1993). *Imperative Functional Programming*.
  https://www.microsoft.com/en-us/research/wp-content/uploads/1993/01/imperative.pdf

### Related

- `Monads.ST` — pure encapsulated mutation (subset of IO's power)
- `Monads.Free` — IO can be modelled as a Free monad over a system-call functor
