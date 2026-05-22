module Monads.WriterSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Control.Monad.Writer
import Monads.Writer

tests :: TestTree
tests = testGroup "Writer"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "factorialW result" $
      fst (runWriter (factorialW 5)) @?= 120
  , testCase "factorialW log length" $
      length (snd (runWriter (factorialW 5))) @?= 6  -- base + 5 steps
  , testCase "fibonacciW result" $
      fst (runWriter (fibonacciW 7)) @?= 13
  , testCase "loggedSort result" $
      fst (runWriter (loggedSort [3,1,2 :: Int])) @?= [1,2,3]
  ]

lawTests :: TestTree
lawTests = testGroup "monad laws"
  [ testProperty "right identity" $
      \(x :: Int) ->
        let w = writer (x, ["log"])
        in runWriter (w >>= return) == runWriter w
  , testProperty "tell accumulates" $
      \(xs :: [Int]) ->
        let w = mapM_ (\x -> tell [x] :: Writer [Int] ()) xs
        in snd (runWriter w) == xs
  , testProperty "associativity" $
      \(n :: Int) ->
        let w = return n :: Writer [String] Int
            f :: Int -> Writer [String] Int
            f x = writer (x*2, ["doubled"])
            g :: Int -> Writer [String] Int
            g x = writer (x+1, ["incremented"])
        in runWriter ((w >>= f) >>= g)
             == runWriter (w >>= (\x -> f x >>= g))
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "processItems keeps evens" $
      fst (runWriter (processItems even [1..6 :: Int])) @?= [2,4,6]
  , testCase "processItems log has pass and fail entries" $ do
      let (_, log') = runWriter (processItems even [1..4 :: Int])
      length log' @?= 4
  , testCase "loggedSort preserves elements" $
      let xs = [5,3,1,4,2 :: Int]
          (sorted, _) = runWriter (loggedSort xs)
      in sorted @?= [1,2,3,4,5]
  ]
