-- | Comonads.Identity
--
-- The Identity comonad is the simplest possible comonad: it wraps a value
-- in a trivial context.  It is the comonadic counterpart of the Identity
-- monad — and the baseline for understanding comonad laws.
--
-- Comonad laws (dual to monad laws):
--   extract . duplicate  = id          (left counit)
--   fmap extract . duplicate = id      (right counit)
--   duplicate . duplicate = fmap duplicate . duplicate  (coassociativity)
--
-- In category theory a comonad on a category C is a functor W : C → C
-- together with natural transformations:
--   ε : W → Id    (counit, analogous to monad's unit)
--   δ : W → W∘W   (comultiplication, analogous to monad's join)
--
-- Citation: Uustalu, T. & Vene, V. (2008). Comonadic Notions of Computation.
--   https://cs.ioc.ee/~tarmo/papers/icalp08.pdf
module Comonads.Identity
  ( runIdentityComonad
  , applyExtend
  , comonadLawCheck
  , runExamples
  ) where

import Control.Comonad
import Control.Comonad.Identity

-- ---------------------------------------------------------------------------
-- Control.Comonad.Identity provides:
--
--   newtype Identity a = Identity { runIdentity :: a }
--
--   instance Comonad Identity where
--     extract   (Identity x) = x
--     duplicate (Identity x) = Identity (Identity x)
--     extend f  w            = Identity (f w)
-- ---------------------------------------------------------------------------

-- | extract recovers the value; extend applies a context-sensitive function.
runIdentityComonad :: a -> b -> (Identity a -> b) -> b
runIdentityComonad x _ f = extract (extend f (Identity x))

-- | Demonstrates extend: double every value in context.
applyExtend :: Int -> Identity Int
applyExtend n = extend (\(Identity x) -> x * 2) (Identity n)

-- | Check comonad left-unit law: extract . duplicate = id
comonadLawCheck :: Eq a => a -> Bool
comonadLawCheck x =
  let w = Identity x
  in (extract . duplicate) w == w

runExamples :: IO ()
runExamples = do
  putStrLn "=== Comonads.Identity ==="
  let w = Identity (42 :: Int)
  print (extract w)                     -- 42
  print (extract (duplicate w))         -- Identity 42
  print (applyExtend 5)                 -- Identity 10
  print (comonadLawCheck (99 :: Int))   -- True
  -- extend applies a neighbourhood function
  let doubled = extend (\(Identity x) -> x + 1) w
  print (extract doubled)               -- 43
