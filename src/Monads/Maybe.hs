-- | Monads.Maybe
--
-- The Maybe monad models computations that may fail to produce a value.
-- It is the simplest useful monad and the standard introduction to the concept.
--
-- Category theory: Maybe is the monad arising from the adjunction between
-- Set and the category of pointed sets.  The unit η : A → Maybe A is Just,
-- the multiplication μ : Maybe (Maybe A) → Maybe A is join = concat.
--
-- Citation: Wadler, P. (1992). Monads for Functional Programming.
--   https://homepages.inf.ed.ac.uk/wadler/papers/marktoberdorf/baastad.pdf
module Monads.Maybe
  ( safeDiv
  , safeHead
  , safeIndex
  , safeReciprocal
  , lookupChain
  , parsePositiveInt
  , runExamples
  ) where

import qualified Data.Map.Strict as Map

-- ---------------------------------------------------------------------------
-- Core type: Maybe is already in Prelude, so we work directly with it.
--
--   data Maybe a = Nothing | Just a
--
--   instance Functor Maybe where
--     fmap f (Just x) = Just (f x)
--     fmap _ Nothing  = Nothing
--
--   instance Applicative Maybe where
--     pure = Just
--     Just f <*> Just x = Just (f x)
--     _       <*> _     = Nothing
--
--   instance Monad Maybe where
--     return = pure
--     Nothing >>= _ = Nothing
--     Just x  >>= f = f x
-- ---------------------------------------------------------------------------

-- | Integer division that returns Nothing on division by zero.
safeDiv :: Int -> Int -> Maybe Int
safeDiv _ 0 = Nothing
safeDiv x y = Just (x `div` y)

-- | Safe head of a list.
safeHead :: [a] -> Maybe a
safeHead []    = Nothing
safeHead (x:_) = Just x

-- | Safe indexing into a list.
safeIndex :: [a] -> Int -> Maybe a
safeIndex []     _ = Nothing
safeIndex (x:_)  0 = Just x
safeIndex (_:xs) n = safeIndex xs (n - 1)

-- | Reciprocal that fails on zero.
safeReciprocal :: Double -> Maybe Double
safeReciprocal 0 = Nothing
safeReciprocal x = Just (1.0 / x)

-- | Chain of Map lookups.  Demonstrates do-notation sequencing.
lookupChain :: String -> Map.Map String String -> Map.Map String String -> Maybe String
lookupChain key m1 m2 = do
  v1 <- Map.lookup key m1
  v2 <- Map.lookup v1 m2
  return v2

-- | Parse a positive integer, failing gracefully.
parsePositiveInt :: String -> Maybe Int
parsePositiveInt s = do
  n <- case reads s of
         [(n, "")] -> Just n
         _         -> Nothing
  if n > 0 then Just n else Nothing

-- | Print a few examples to stdout.
runExamples :: IO ()
runExamples = do
  putStrLn "=== Monads.Maybe ==="
  print (safeDiv 10 2)          -- Just 5
  print (safeDiv 10 0)          -- Nothing
  print (safeHead ([] :: [Int])) -- Nothing
  print (safeHead [1,2,3])       -- Just 1
  let m1 = Map.fromList [("a","b"),("x","y")]
      m2 = Map.fromList [("b","found!"),("y","also found!")]
  print (lookupChain "a" m1 m2)  -- Just "found!"
  print (lookupChain "z" m1 m2)  -- Nothing
  -- Applicative style
  print ((*) <$> safeDiv 10 2 <*> Just 3) -- Just 15
