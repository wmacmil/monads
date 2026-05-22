-- | Comonads.Coiter
--
-- The Coiter comonad (also called the "cofree on Maybe" or "Nu" for the
-- greatest fixed point) is the categorical dual of the Free monad:
--
--   Free f a   = Pure a | Free (f (Free f a))   -- least fixed point (trees)
--   Coiter f a = a :< f (Coiter f a)            -- greatest fixed point (streams)
--
-- Where Free builds finite trees (inductive), Coiter builds potentially
-- infinite streams/codata (coinductive).
--
-- The `free` package represents this as:
--   data Cofree f a = a :< f (Cofree f a)
-- with `CoiterT f m a = m (a, f (CoiterT f m a))`.
--
-- Key insight: any comonad W can be written as Cofree W', for some functor W'.
-- This mirrors the fact that any monad M can be written as Free M' for some
-- functor M'.
--
-- Connection: Coiter Identity = Stream.
--             Coiter []      = RoseTree (= CofreeRose).
--             Coiter Maybe   = non-empty list (spine).
--
-- Citation: Kmett, E. free package.
--   https://hackage.haskell.org/package/free
module Comonads.Coiter
  ( CoiterStream
  , coiterNats
  , coiterFibs
  , coiterTake
  , coiterMap
  , unfoldStream
  , CoiterTree
  , coiterBinTree
  , runExamples
  ) where

import Control.Comonad
import Control.Comonad.Cofree
import Data.Functor.Identity (Identity(..))

-- ---------------------------------------------------------------------------
-- We use Cofree Identity as a stream (dual to Free Identity = list).
-- ---------------------------------------------------------------------------

type CoiterStream a = Cofree Identity a

-- | Build a CoiterStream from a seed and a step function.
unfoldStream :: (s -> (a, s)) -> s -> CoiterStream a
unfoldStream f s =
  let (a, s') = f s
  in a :< Identity (unfoldStream f s')

-- | Natural numbers as a Coiter stream.
coiterNats :: Int -> CoiterStream Int
coiterNats = unfoldStream (\n -> (n, n+1))

-- | Fibonacci as a Coiter stream.
coiterFibs :: CoiterStream Integer
coiterFibs = unfoldStream (\(a,b) -> (a, (b, a+b))) (0, 1)

-- | Take n elements from a CoiterStream.
coiterTake :: Int -> CoiterStream a -> [a]
coiterTake 0 _              = []
coiterTake n (x :< Identity xs) = x : coiterTake (n-1) xs

-- | Map over a CoiterStream.
coiterMap :: (a -> b) -> CoiterStream a -> CoiterStream b
coiterMap = fmap

-- ---------------------------------------------------------------------------
-- Cofree [] = rose tree: shows how Coiter generalises.
-- ---------------------------------------------------------------------------

type CoiterTree a = Cofree [] a

-- | An infinite complete binary tree using Cofree [].
coiterBinTree :: Int -> CoiterTree Int
coiterBinTree n = n :< [coiterBinTree (2*n), coiterBinTree (2*n+1)]

-- | Take the first 3 levels of a CoiterTree as nested lists.
treeLevel :: Int -> CoiterTree a -> [[a]]
treeLevel 0 (x :< _)   = [[x]]
treeLevel n (_ :< cs)   = concatMap (\c -> let ls = treeLevel (n-1) c in ls) cs
  where _ = n  -- suppress warning

treeTake :: Int -> CoiterTree a -> [a]
treeTake 0 _        = []
treeTake n (x :< cs) = x : concatMap (treeTake (n-1)) cs

runExamples :: IO ()
runExamples = do
  putStrLn "=== Comonads.Coiter ==="
  let nats = coiterNats 0
  print (coiterTake 10 nats)           -- [0,1,2,3,4,5,6,7,8,9]
  print (coiterTake 10 coiterFibs)     -- [0,1,1,2,3,5,8,13,21,34]
  -- extend: every position sees the stream from that point
  let sq = extend (\(n :< _) -> n * n) nats
  print (coiterTake 6 sq)              -- [0,1,4,9,16,25]
  -- binary tree
  let bt = coiterBinTree 1
  print (extract bt)                   -- 1
  print (treeTake 7 bt)                -- [1,2,3,4,5,6,7]
