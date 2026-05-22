-- | Comonads.Rule110
--
-- Rule 110 is a 1D elementary cellular automaton that is Turing-complete
-- (proved by Matthew Cook, 2004).  Each cell's next state depends on itself
-- and its two immediate neighbours — exactly the shape of a comonad `extend`.
--
-- We represent the tape as a ListZipper and apply:
--   nextTape = extend rule110Step
--
-- The 8 possible (left, centre, right) patterns map to {0,1}:
--
--   111→0  110→1  101→1  100→0
--   011→1  010→1  001→1  000→0
--
-- (Rule number 110 in binary: 01101110)
--
-- Connection to Uustalu & Vene: cellular automata are the motivating example
-- for comonadic notions of computation.  The comonad captures the "global
-- neighbourhood" structure while extend computes the next generation locally.
--
-- Citation: Uustalu, T. & Vene, V. (2005). The Essence of Dataflow Programming.
--   https://cs.ioc.ee/~tarmo/papers/aplas05.pdf
module Comonads.Rule110
  ( Tape
  , mkTape
  , rule110Step
  , stepTape
  , iterateTape
  , renderTape
  , singleCell
  , runExamples
  ) where

import Control.Comonad
import Comonads.ListZipper (Zipper(..), neighbourhood, zipperOf, toList)

type Tape = Zipper Int

-- | Build a tape from a finite list, padding with zeros on both sides.
mkTape :: [Int] -> Tape
mkTape [] = zipperOf 0
mkTape (x:xs) = Zipper (repeat 0) x (xs ++ repeat 0)

-- | A single live cell at the origin, zeros elsewhere.
singleCell :: Tape
singleCell = Zipper (repeat 0) 1 (repeat 0)

-- | Rule 110: map 3-neighbourhood (l,c,r) ∈ {0,1}³ to next cell state.
rule110Step :: Tape -> Int
rule110Step tape = table !! (4*l + 2*c + r)
  where
    (l, c, r) = neighbourhood tape
    table = [0, 1, 1, 1, 0, 1, 1, 0]  -- indices 0..7 = rule 110 in binary

-- | Advance the tape by one generation.
stepTape :: Tape -> Tape
stepTape = extend rule110Step

-- | Run n generations.
iterateTape :: Int -> Tape -> [Tape]
iterateTape n t = take (n+1) (iterate stepTape t)

-- | Render n cells on each side of the focus as a string.
renderTape :: Int -> Tape -> String
renderTape n t = map (\x -> if x == 1 then '#' else '.') (toList n t)

runExamples :: IO ()
runExamples = do
  putStrLn "=== Comonads.Rule110 ==="
  let generations = iterateTape 15 singleCell
  putStrLn "Rule 110, 16 generations from a single live cell:"
  mapM_ (putStrLn . renderTape 20) generations
