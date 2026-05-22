-- | Monads.List
--
-- The List monad models non-deterministic computation: a value of type [a]
-- represents a computation that may yield zero or more results.
-- Bind (>>=) maps a function over all branches and concatenates the results.
--
-- Category theory: The list monad is the monad for the free monoid.  Its
-- unit η : A → [A] is pure = (:[]), its multiplication μ : [[A]] → [A]
-- is concat.  This is the monad arising from the adjunction between Set
-- and Mon (monoids and monoid homomorphisms).
--
-- Citation: Wadler, P. (1992). Monads for Functional Programming.
--   https://homepages.inf.ed.ac.uk/wadler/papers/marktoberdorf/baastad.pdf
module Monads.List
  ( pairs
  , pythagoreanTriples
  , permutations
  , powerset
  , knightMoves
  , runExamples
  ) where

-- ---------------------------------------------------------------------------
--   instance Monad [] where
--     return x = [x]
--     xs >>= f = concatMap f xs
-- ---------------------------------------------------------------------------

-- | All pairs (a, b) where a ∈ xs and b ∈ ys.
pairs :: [a] -> [b] -> [(a, b)]
pairs xs ys = do
  x <- xs
  y <- ys
  return (x, y)

-- | Pythagorean triples up to n using the list monad.
pythagoreanTriples :: Int -> [(Int, Int, Int)]
pythagoreanTriples n = do
  c <- [1..n]
  b <- [1..c]
  a <- [1..b]
  if a*a + b*b == c*c then return (a, b, c) else []

-- | All permutations of a list (removes first occurrence of chosen element).
permutations :: Eq a => [a] -> [[a]]
permutations [] = [[]]
permutations xs = [ x : rest | x <- xs, rest <- permutations (removeFirst x xs) ]
  where
    removeFirst _ []     = []
    removeFirst y (z:zs) = if y == z then zs else z : removeFirst y zs

-- | Powerset: all subsets of a list.
powerset :: [a] -> [[a]]
powerset []     = [[]]
powerset (x:xs) = do
  sub <- powerset xs
  [sub, x : sub]

-- | All squares a knight can reach in one move from (r, c) on an 8×8 board.
knightMoves :: (Int, Int) -> [(Int, Int)]
knightMoves (r, c) = do
  (dr, dc) <- [(2,1),(2,-1),(-2,1),(-2,-1),(1,2),(1,-2),(-1,2),(-1,-2)]
  let (r', c') = (r + dr, c + dc)
  if r' >= 1 && r' <= 8 && c' >= 1 && c' <= 8
    then [(r', c')]
    else []

runExamples :: IO ()
runExamples = do
  putStrLn "=== Monads.List ==="
  print (pairs [1,2] ['a','b'])          -- [(1,'a'),(1,'b'),(2,'a'),(2,'b')]
  print (pythagoreanTriples 20)           -- [(3,4,5),(6,8,10),(5,12,13),(8,15,17),(9,12,15)]
  print (length (permutations [1..4 :: Int]))  -- 24
  print (powerset [1,2,3])                -- 8 subsets
  print (knightMoves (4,4))               -- 8 squares
