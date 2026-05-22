## ST — Type-Safe Local Mutation

**Category:** Monad  
**Source:** `src/Monads/ST.hs`  
**Tests:** `test/Monads/STSpec.hs`

### What it is

The ST monad provides mutable references (`STRef`) that are encapsulated
and run as a *pure* function via `runST`.  The rank-2 type ensures no
`STRef` escapes its scope:

```haskell
runST :: (forall s. ST s a) -> a
```

The phantom type `s` ties each `STRef s a` to its enclosing `runST`, preventing
aliasing across computation boundaries.

### The type

```haskell
newtype ST s a = ST (STRep s a)
runST :: (forall s. ST s a) -> a
newSTRef  :: a -> ST s (STRef s a)
readSTRef :: STRef s a -> ST s a
writeSTRef :: STRef s a -> a -> ST s ()
```

### Why it matters

`runST` is a *pure* function despite using mutation internally.
This is one of the cleanest demonstrations of rank-2 types enforcing
encapsulation at the type level.  It also shows that `IO ≠ ST`: the IO
monad is for *observable* side effects; ST is for *encapsulated* mutation
that produces a pure result.

### Examples

- `sumArray` — mutable accumulator (same result as `sum`)
- `bubbleSort` — in-place sort that returns a pure `[a]`
- `fibST` — O(n) Fibonacci with two mutable variables
- `histogram` — frequency map built with a mutable `Map` ref

### Citations

- Launchbury, J. & Peyton Jones, S. (1994). *Lazy Functional State Threads*.
  https://www.microsoft.com/en-us/research/wp-content/uploads/1994/06/lazy-functional-state-threads.pdf

### Related

- `Monads.State` — pure state threading (no actual mutation)
- `Monads.IOMonad` — like ST but with observable effects
