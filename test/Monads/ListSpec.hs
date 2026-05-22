module Monads.ListSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Data.List (sort)
import Monads.List

tests :: TestTree
tests = testGroup "List"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "pairs correct" $
      sort (pairs [1,2 :: Int] ['a','b']) @?= [(1,'a'),(1,'b'),(2,'a'),(2,'b')]
  , testCase "pythagorean triples up to 20 includes (3,4,5)" $
      (3,4,5) `elem` pythagoreanTriples 20 @?= True
  , testCase "pythagorean triples up to 20 count" $
      length (pythagoreanTriples 20) @?= 6   -- (3,4,5),(6,8,10),(5,12,13),(8,15,17),(9,12,15),(12,16,20)
  , testCase "powerset size" $
      length (powerset [1,2,3 :: Int]) @?= 8
  , testCase "knightMoves from centre" $
      length (knightMoves (4,4)) @?= 8
  , testCase "knightMoves from corner" $
      length (knightMoves (1,1)) @?= 2
  ]

lawTests :: TestTree
lawTests = testGroup "monad laws"
  [ testProperty "right identity: xs >>= return = xs" $
      \(xs :: [Int]) -> (xs >>= return) == xs
  , testProperty "left identity: return x >>= f = f x" $
      \(x :: Int) ->
        let f n = [n, n+1, n-1]
        in (return x >>= f) == f x
  , testProperty "associativity" $
      \(xs :: [Int]) ->
        let f x = [x, x*2]
            g x = if even x then [x] else []
        in ((xs >>= f) >>= g) == (xs >>= \x -> f x >>= g)
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "list monad as non-determinism" $
      [ x+y | x <- [1,2 :: Int], y <- [10,20] ] @?= [11,21,12,22]
  , testCase "concatMap = bind" $
      ([1,2,3 :: Int] >>= \x -> [x, x*x]) @?= concatMap (\x -> [x,x*x]) [1,2,3]
  , testCase "guard-like filtering" $
      (do x <- [1..10 :: Int]; if even x then [x] else []) @?= [2,4,6,8,10]
  ]
