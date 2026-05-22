-- | Monads.ST
--
-- The ST monad provides a stateful computation with mutable references
-- (STRef) that can be safely encapsulated and run as a pure function via
-- `runST`.  The rank-2 type of runST prevents STRefs from escaping:
--
--   runST :: (forall s. ST s a) -> a
--
-- The `s` phantom type parameter is a "thread token" that ties every
-- STRef to its containing runST scope.  This is a beautiful application
-- of rank-2 polymorphism to enforce encapsulation.
--
-- Unlike IO, ST computations are always deterministic and side-effect-free
-- to the caller: `runST` is a pure function.
--
-- Citation: Launchbury, J. & Peyton Jones, S. (1994). Lazy Functional
--   State Threads. PLDI '94.
--   https://www.microsoft.com/en-us/research/wp-content/uploads/1994/06/lazy-functional-state-threads.pdf
module Monads.ST
  ( sumArray
  , bubbleSort
  , fibST
  , histogram
  , runExamples
  ) where

import Control.Monad (forM_, when)
import Control.Monad.ST
import Data.STRef
import qualified Data.Map.Strict as Map

-- | Sum a list using a mutable accumulator — same semantics as `sum`,
--   but demonstrates STRef read/write.
sumArray :: [Int] -> Int
sumArray xs = runST $ do
  acc <- newSTRef (0 :: Int)
  forM_ xs $ \x -> modifySTRef acc (+x)
  readSTRef acc

-- | In-place bubble sort on a list (via STRef-backed array simulation).
bubbleSort :: Ord a => [a] -> [a]
bubbleSort xs = runST $ do
  -- Simulate a mutable array with a list of STRefs
  refs <- mapM newSTRef xs
  let n = length refs
  forM_ [0..n-2] $ \_ ->
    forM_ [0..n-2] $ \i -> do
      a <- readSTRef (refs !! i)
      b <- readSTRef (refs !! (i+1))
      when (a > b) $ do
        writeSTRef (refs !! i)     b
        writeSTRef (refs !! (i+1)) a
  mapM readSTRef refs

-- | Fast Fibonacci using ST mutable state (O(n), no stack overflow).
fibST :: Int -> Integer
fibST n = runST $ do
  a <- newSTRef 0
  b <- newSTRef 1
  forM_ [1..n] $ \_ -> do
    av <- readSTRef a
    bv <- readSTRef b
    writeSTRef a bv
    writeSTRef b (av + bv)
  readSTRef a

-- | Build a frequency histogram from a list of keys.
histogram :: Ord a => [a] -> Map.Map a Int
histogram xs = runST $ do
  ref <- newSTRef Map.empty
  forM_ xs $ \x ->
    modifySTRef ref (Map.insertWith (+) x 1)
  readSTRef ref

runExamples :: IO ()
runExamples = do
  putStrLn "=== Monads.ST ==="
  print (sumArray [1..100])               -- 5050
  print (bubbleSort [5,3,1,4,2 :: Int])   -- [1,2,3,4,5]
  print (fibST 50)                         -- 12586269025
  print (histogram ("abracadabra" :: String))
