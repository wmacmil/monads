-- | Comonads.Traced
--
-- The Traced comonad (Co-Writer) is the dual of the Reader monad:
--
--   Traced m a  ≅  m → a
--
-- where m is a Monoid.  extract applies the function to mempty (the "zero
-- context"); extend accumulates context by pre-pending with mappend.
--
-- It implements the "Builder" and "Accumulator" design patterns, allowing
-- computations to be sensitive to an accumulated history (trace).
--
-- Dual: Traced m is the dual of Reader m (where m is viewed as an additive
-- environment).  Equivalently, it is the dual of Writer.
--
-- Citation: Kmett, E. comonad package.
--   https://hackage.haskell.org/package/comonad
--   Uustalu, T. & Vene, V. (2008). Comonadic Notions of Computation.
module Comonads.Traced
  ( traced
  , runTraced
  , buildString
  , scoreByPrefix
  , accumulateSum
  , runExamples
  ) where

import Control.Comonad.Traced

-- ---------------------------------------------------------------------------
-- Control.Comonad.Traced provides:
--
--   newtype TracedT m w a = TracedT (w (m -> a))
--   type    Traced  m a   = TracedT m Identity a
--
--   traced   :: (m -> a) -> Traced m a   -- lift a function
--   runTraced :: Traced m a -> m -> a    -- apply the function
--   trace    :: Comonad w => m -> TracedT m w a -> a
--                                         -- apply with a specific trace
-- ---------------------------------------------------------------------------

-- | Build a string by appending a suffix from the trace.
buildString :: Traced String String
buildString = traced (\suffix -> "base" ++ suffix)

-- | A scoring function that rewards strings starting with 'a'.
scoreByPrefix :: Traced String Int
scoreByPrefix = traced (\s -> if null s then 0 else if head s == 'a' then 10 else 1)

-- | Accumulate an integer sum from a [Int] trace.
accumulateSum :: Traced [Int] Int
accumulateSum = traced sum

-- | Demonstrate extract, trace, and extend.
runExamples :: IO ()
runExamples = do
  putStrLn "=== Comonads.Traced ==="
  -- extract = apply to mempty
  print (extract buildString)              -- "base"
  print (trace "!" buildString)           -- "base!"
  print (trace "XYZ" buildString)         -- "baseXYZ"
  print (extract scoreByPrefix)           -- 0 (empty string)
  print (trace "alpha" scoreByPrefix)     -- 10
  print (trace "beta" scoreByPrefix)      -- 1
  print (extract accumulateSum)           -- 0 (empty list)
  print (trace [1,2,3,4,5] accumulateSum) -- 15
  -- extend: add 1 to every result
  let incr = extend (\w -> extract w + 1) accumulateSum
  print (trace [1,2,3] incr)             -- 7 (6+1)
