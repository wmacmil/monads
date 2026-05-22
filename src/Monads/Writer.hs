-- | Monads.Writer
--
-- The Writer monad threads an accumulating output value (a Monoid) alongside
-- a computation.  Typical uses: logging, audit trails, collecting diagnostics.
--
-- Underlying type: Writer w a  ≅  (a, w)
-- The Monoid constraint on w ensures that outputs compose: mappend combines
-- the log from sequential binds.
--
-- Dual: The Env comonad is (e, a) — the categorical dual of Writer.
-- The Traced comonad is the dual of Reader, which is itself dual to Writer.
--
-- Citation: Wadler, P. (1992). Monads for Functional Programming.
--   https://homepages.inf.ed.ac.uk/wadler/papers/marktoberdorf/baastad.pdf
{-# LANGUAGE FlexibleContexts #-}
module Monads.Writer
  ( factorialW
  , fibonacciW
  , processItems
  , loggedSort
  , runExamples
  ) where

import Control.Monad.Writer

-- ---------------------------------------------------------------------------
-- Control.Monad.Writer provides:
--
--   newtype WriterT w m a = WriterT { runWriterT :: m (a, w) }
--   type    Writer  w a   = WriterT w Identity a
--
--   tell   :: w -> Writer w ()        -- append to the log
--   listen :: Writer w a -> Writer w (a, w)  -- expose the log
--   pass   :: Writer w (a, w -> w) -> Writer w a  -- modify the log
-- ---------------------------------------------------------------------------

-- | Factorial with a log of multiplications performed.
factorialW :: Int -> Writer [String] Int
factorialW 0 = do
  tell ["0! = 1 (base case)"]
  return 1
factorialW n = do
  prev <- factorialW (n - 1)
  let result = n * prev
  tell [show n ++ " * " ++ show prev ++ " = " ++ show result]
  return result

-- | Fibonacci with step count accumulated as a Sum.
fibonacciW :: Int -> Writer (Sum Int) Int
fibonacciW 0 = return 0
fibonacciW 1 = return 1
fibonacciW n = do
  tell (Sum 1)
  a <- fibonacciW (n - 1)
  b <- fibonacciW (n - 2)
  return (a + b)

-- | Process a list of items, logging which ones pass a predicate.
processItems :: (Show a) => (a -> Bool) -> [a] -> Writer [String] [a]
processItems p xs = do
  results <- mapM step xs
  return (concat results)
  where
    step x
      | p x = do
          tell ["PASS: " ++ show x]
          return [x]
      | otherwise = do
          tell ["FAIL: " ++ show x]
          return []

-- | Insertion sort that logs each swap.
loggedSort :: Ord a => Show a => [a] -> Writer [String] [a]
loggedSort []     = return []
loggedSort (x:xs) = do
  sorted <- loggedSort xs
  insert' x sorted

insert' :: (Ord a, Show a) => a -> [a] -> Writer [String] [a]
insert' x [] = return [x]
insert' x (y:ys)
  | x <= y    = return (x : y : ys)
  | otherwise = do
      tell ["swap " ++ show x ++ " past " ++ show y]
      rest <- insert' x ys
      return (y : rest)

runExamples :: IO ()
runExamples = do
  putStrLn "=== Monads.Writer ==="
  let (result, log') = runWriter (factorialW 5)
  print result
  mapM_ putStrLn log'
  let (fib10, Sum steps) = runWriter (fibonacciW 10)
  putStrLn ("fib 10 = " ++ show fib10 ++ ", steps = " ++ show steps)
  let (evens, log2) = runWriter (processItems even [1..6 :: Int])
  print evens
  mapM_ putStrLn log2
