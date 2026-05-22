-- | Comonads.Store
--
-- The Store comonad (also called Costate) models a "focus" on a position
-- in an infinite space of values:
--
--   Store s a  ≅  (s → a, s)
--
-- Given a lookup function and a current position, extract reads the value
-- at the current position; extend applies a context-sensitive function to
-- every possible focus (the function sees the full store but a different pos).
--
-- Lens connection: Store s a is the costate comonad.  Every van Laarhoven
-- lens `Lens s a` is equivalent to a coalgebra for the Store comonad:
--   type Lens s a  =  s → Store a s
-- This makes Store central to the theory of optics.
--
-- Dual: Store is the categorical dual of the State monad.
-- State s a ≅ s → (a, s),  Store s a ≅ (s → a, s).
--
-- Citation: Kmett, E. comonad package.
--   https://hackage.haskell.org/package/comonad
module Comonads.Store
  ( Grid
  , makeGrid
  , at
  , neighbourSum
  , smooth
  , storeExample
  , runExamples
  ) where

import Control.Comonad.Store

-- ---------------------------------------------------------------------------
-- Control.Comonad.Store provides:
--
--   data StoreT s w a = StoreT (w (s -> a)) s
--   type Store  s a   = StoreT s Identity a
--
--   store  :: (s -> a) -> s -> Store s a    -- construct
--   runStore :: Store s a -> (s -> a, s)    -- deconstruct
--   pos    :: ComonadStore s w => w a -> s  -- current position
--   peek   :: ComonadStore s w => s -> w a -> a  -- peek at another position
--   peeks  :: ComonadStore s w => (s -> s) -> w a -> a
--   seek   :: ComonadStore s w => s -> w a -> w a  -- move focus
--   seeks  :: ComonadStore s w => (s -> s) -> w a -> w a
-- ---------------------------------------------------------------------------

-- | A 1D integer grid (infinite in both directions) stored as Store Int Int.
type Grid = Store Int Int

-- | Build a grid from a function mapping position → value.
makeGrid :: (Int -> Int) -> Int -> Grid
makeGrid f = store f

-- | Value at a given position.
at :: Grid -> Int -> Int
at g p = peek p g

-- | Sum of the 3-neighbourhood around the focus.
neighbourSum :: Grid -> Int
neighbourSum g =
  let p = pos g
  in peek (p-1) g + peek p g + peek (p+1) g

-- | Smooth the grid: replace each position with the mean of its 3-neighbourhood.
smooth :: Grid -> Grid
smooth = extend (\g' -> neighbourSum g' `div` 3)

-- | A simple store example: squares.
storeExample :: Store Int Int
storeExample = store (^(2 :: Int)) 0  -- focus at 0, values = squares

runExamples :: IO ()
runExamples = do
  putStrLn "=== Comonads.Store ==="
  let g = makeGrid id 5  -- values: position itself; focus at 5
  print (extract g)           -- 5
  print (pos g)               -- 5
  print (at g 10)             -- 10
  print (neighbourSum g)      -- 4+5+6 = 15
  let g2  = smooth g
      g2' = seek 5 g2
  print (extract g2')         -- (4+5+6)/3 = 5
  -- Store as a lens coalgebra: x ↦ store (set x) (get x)
  let record = (10 :: Int, "hello")
      fstStore = store (\n -> (n, snd record)) (fst record)
  print (extract fstStore)    -- 10
  print (peek 99 fstStore)    -- (99, "hello")
