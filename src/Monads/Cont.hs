-- | Monads.Cont
--
-- The Cont monad (continuation monad) is the "mother of all monads":
-- every monad can be embedded in Cont via a monad morphism.
--
-- A continuation is a function representing "the rest of the computation".
-- Cont r a  ≅  (a -> r) -> r
--
-- Key operation: callCC (call with current continuation) captures the
-- current continuation, allowing early exit, exceptions, coroutines, etc.
--
-- Category theory: Cont r is the monad arising from the self-adjunction of
-- the contravariant hom functor (- → r) ⊣ (- → r)^op.
-- This is the double-negation monad in logic (¬¬A ⊢ A in classical logic).
--
-- Citation: Wadler, P. (1994). Monads and Composable Continuations.
--   https://homepages.inf.ed.ac.uk/wadler/papers/cont-monad/cont-monad.ps
module Monads.Cont
  ( square
  , addWithCallCC
  , earlyExit
  , listToMaybeCont
  , chainCPS
  , runExamples
  ) where

import Control.Monad.Cont

-- ---------------------------------------------------------------------------
-- Control.Monad.Cont provides:
--
--   newtype ContT r m a = ContT { runContT :: (a -> m r) -> m r }
--   type    Cont  r a   = ContT r Identity a
--
--   callCC :: ((a -> Cont r b) -> Cont r a) -> Cont r a
--     -- Call with current continuation.  The supplied function receives
--     -- the current continuation; calling it aborts the rest of the
--     -- computation and returns its argument as the result.
-- ---------------------------------------------------------------------------

-- | Trivial: compute n² via the continuation.
square :: Int -> Cont r Int
square n = return (n * n)

-- | Add two numbers, demonstrating callCC for "early return".
addWithCallCC :: Int -> Int -> Cont r Int
addWithCallCC x y = callCC $ \k -> do
  let result = x + y
  if result > 100
    then k 100     -- cap at 100
    else return result

-- | Search a list for the first element satisfying a predicate;
--   return Nothing if none found.  Uses callCC for early exit.
earlyExit :: (a -> Bool) -> [a] -> Cont r (Maybe a)
earlyExit p xs = callCC $ \exit -> do
  mapM_ (\x -> if p x then exit (Just x) else return ()) xs
  return Nothing

-- | Convert a list to Maybe via Cont, demonstrating monad embedding.
listToMaybeCont :: [a] -> Cont r (Maybe a)
listToMaybeCont []    = return Nothing
listToMaybeCont (x:_) = return (Just x)

-- | A chain of CPS transforms, equivalent to nested function calls.
--
-- f(g(x)) in direct style becomes:
--   runCont (return x >>= \a -> return (g a) >>= \b -> return (f b)) id
chainCPS :: (b -> c) -> (a -> b) -> a -> c
chainCPS f g x = runCont computation id
  where
    computation = do
      a <- return x
      b <- return (g a)
      return (f b)

runExamples :: IO ()
runExamples = do
  putStrLn "=== Monads.Cont ==="
  print (runCont (square 5) id)                     -- 25
  print (runCont (addWithCallCC 40 50) id)           -- 90
  print (runCont (addWithCallCC 60 50) id)           -- 100 (capped)
  print (runCont (earlyExit even [1,3,5,4,7]) id)   -- Just 4
  print (runCont (earlyExit even [1,3,5]) id)        -- Nothing
  print (chainCPS (*2) (+1) (10 :: Int))             -- 22
