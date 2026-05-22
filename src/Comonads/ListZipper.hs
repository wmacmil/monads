-- | Comonads.ListZipper
--
-- A list zipper focuses on a single element in a doubly-infinite list,
-- with context available to the left and right.  Every zipper is a comonad:
-- extract returns the focused element; extend applies a neighbourhood
-- function at every possible focus simultaneously.
--
-- This makes ListZipper ideal for 1D cellular automata: one step of
-- Rule 110 is `extend rule110Step`.
--
-- Theorem (McBride 2001): The zipper for a regular type T is the
-- derivative ∂T in the sense of formal power series differentiation.
-- For lists: ∂([a]) = ([a], [a]), i.e. a pair of lists — exactly the zipper.
--
-- Citation: McBride, C. (2001). The Derivative of a Regular Type is its
--   Type of One-Hole Contexts.
--   https://strictlypositive.org/diff.pdf
module Comonads.ListZipper
  ( Zipper(..)
  , fromList
  , toList
  , left
  , right
  , leftN
  , rightN
  , zipperOf
  , neighbourhood
  , runExamples
  ) where

import Control.Comonad

-- | A doubly-infinite list with a focused element.
data Zipper a = Zipper [a] a [a]
  -- left context (reversed), focus, right context

instance Functor Zipper where
  fmap f (Zipper ls x rs) = Zipper (map f ls) (f x) (map f rs)

instance Comonad Zipper where
  extract   (Zipper _ x _)  = x
  duplicate z = Zipper (tail (iterate left  z))
                       z
                       (tail (iterate right z))

-- | Move focus one step left.
left :: Zipper a -> Zipper a
left (Zipper (l:ls) x rs) = Zipper ls l (x:rs)
left z@(Zipper []    _ _) = z  -- boundary: stay put

-- | Move focus one step right.
right :: Zipper a -> Zipper a
right (Zipper ls x (r:rs)) = Zipper (x:ls) r rs
right z@(Zipper _  _ [])   = z  -- boundary: stay put

-- | Move n steps left.
leftN :: Int -> Zipper a -> Zipper a
leftN n = foldr (.) id (replicate n left)

-- | Move n steps right.
rightN :: Int -> Zipper a -> Zipper a
rightN n = foldr (.) id (replicate n right)

-- | Build a Zipper from a finite list, focused on the first element.
fromList :: [a] -> Maybe (Zipper a)
fromList []     = Nothing
fromList (x:xs) = Just (Zipper [] x xs)

-- | Collect n elements to the left, focus, and n elements to the right.
toList :: Int -> Zipper a -> [a]
toList n (Zipper ls x rs) = reverse (take n ls) ++ [x] ++ take n rs

-- | An infinite zipper with the same value everywhere.
zipperOf :: a -> Zipper a
zipperOf x = Zipper (repeat x) x (repeat x)

-- | The 3-neighbourhood of the current focus.
neighbourhood :: Zipper a -> (a, a, a)
neighbourhood z = (extract (left z), extract z, extract (right z))

runExamples :: IO ()
runExamples = do
  putStrLn "=== Comonads.ListZipper ==="
  let z = Zipper (map negate [1..]) (0 :: Int) [1..]
  print (extract z)                    -- 0
  print (toList 3 z)                   -- [-3,-2,-1,0,1,2,3]
  print (neighbourhood z)              -- (-1, 0, 1)
  let z2 = right z
  print (extract z2)                   -- 1
  -- extend: replace each focus with its neighbourhood sum
  let sumZ = extend (\zz -> let (l,c,r) = neighbourhood zz in l+c+r) z
  print (toList 3 sumZ)                -- [-6,-3,0,3,6,9,...]... no: sums
  -- extend: count non-zero neighbours
  let binary = zipperOf (0 :: Int)
      binary' = extend (\(Zipper _ x _) -> if x /= 0 then 1 else 0) binary
  print (extract binary')              -- 0
