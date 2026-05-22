-- | Comonads.Stream
--
-- An infinite stream is a canonical comonad for "focused sequences".
-- extract gives the current head; extend applies a neighbourhood function
-- to every position simultaneously, returning a new stream of results.
--
-- Streams model signal processing: a filter like a running average is
-- exactly `extend averageWindow`.
--
-- This module defines its own Stream type to make the comonad structure
-- explicit (rather than using the streams package).
--
-- Citation: Uustalu, T. & Vene, V. (2005). The Essence of Dataflow Programming.
--   https://cs.ioc.ee/~tarmo/papers/aplas05.pdf
module Comonads.Stream
  ( Stream(..)
  , fromList
  , toList
  , streamOf
  , nats
  , interleave
  , runningAverage
  , fibonacci
  , runExamples
  ) where

import Control.Comonad

-- | An infinite stream (always non-empty, always has a tail).
data Stream a = a :> Stream a
infixr 5 :>

instance Functor Stream where
  fmap f (x :> xs) = f x :> fmap f xs

instance Comonad Stream where
  extract   (x :> _)  = x
  duplicate s@(_ :> t) = s :> duplicate t
  -- extend f s = f s :> (extend f (tail s))

-- | Build a Stream by repeating a single value.
streamOf :: a -> Stream a
streamOf x = x :> streamOf x

-- | Natural numbers starting from n.
nats :: Int -> Stream Int
nats n = n :> nats (n+1)

-- | Take n elements as a list.
toList :: Int -> Stream a -> [a]
toList 0 _       = []
toList n (x :> xs) = x : toList (n-1) xs

-- | Build a Stream from a list, cycling if finite.
fromList :: [a] -> Stream a
fromList []     = error "fromList: empty list"
fromList xs     = go xs
  where go []     = go xs
        go (y:ys) = y :> go ys

-- | Interleave two streams.
interleave :: Stream a -> Stream a -> Stream a
interleave (x :> xs) ys = x :> interleave ys xs

-- | Running average of the last 3 elements.
--   Uses extend: every position sees its own neighbourhood.
runningAverage :: Stream Double -> Stream Double
runningAverage = extend avg3
  where
    avg3 (a :> b :> c :> _) = (a + b + c) / 3

-- | Fibonacci stream (1, 1, 2, 3, 5, 8, ...).
fibonacci :: Stream Integer
fibonacci = go 0 1
  where go a b = a :> go b (a+b)

runExamples :: IO ()
runExamples = do
  putStrLn "=== Comonads.Stream ==="
  let s = nats 0
  print (toList 6 s)                          -- [0,1,2,3,4,5]
  print (extract s)                            -- 0
  -- extend: square every position
  let sq = extend (\(x :> _) -> x * x) s
  print (toList 6 sq)                         -- [0,1,4,9,16,25]
  -- running average
  let ds = fromList [1.0, 3.0, 5.0, 7.0, 9.0, 11.0 :: Double]
  print (toList 4 (runningAverage ds))         -- [3.0, 5.0, 7.0, 9.0]
  -- fibonacci
  print (toList 10 fibonacci)                  -- [0,1,1,2,3,5,8,13,21,34]
