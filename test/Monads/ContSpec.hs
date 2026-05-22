module Monads.ContSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Control.Monad.Cont
import Monads.Cont

tests :: TestTree
tests = testGroup "Cont"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "square 5" $
      runCont (square 5) id @?= 25
  , testCase "addWithCallCC under cap" $
      runCont (addWithCallCC 40 50) id @?= 90
  , testCase "addWithCallCC over cap" $
      runCont (addWithCallCC 60 50) id @?= 100
  , testCase "earlyExit finds first even" $
      runCont (earlyExit even [1,3,5,4,7 :: Int]) id @?= Just 4
  , testCase "earlyExit returns Nothing when none" $
      runCont (earlyExit even [1,3,5 :: Int]) id @?= Nothing
  ]

lawTests :: TestTree
lawTests = testGroup "monad laws"
  [ testProperty "right identity" $
      \(x :: Int) ->
        runCont (return x >>= return) id == x
  , testProperty "left identity" $
      \(x :: Int) ->
        let f n = return (n * 2) :: Cont Int Int
        in runCont (return x >>= f) id == runCont (f x) id
  , testProperty "associativity" $
      \(x :: Int) ->
        let f n = return (n + 1) :: Cont Int Int
            g n = return (n * 3) :: Cont Int Int
        in runCont ((return x >>= f) >>= g) id
             == runCont (return x >>= (\n -> f n >>= g)) id
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "chainCPS double then add one" $
      chainCPS (+1) (*2) (5 :: Int) @?= 11
  , testCase "listToMaybeCont" $
      runCont (listToMaybeCont [1,2,3 :: Int]) id @?= Just 1
  , testCase "listToMaybeCont empty" $
      runCont (listToMaybeCont ([] :: [Int])) id @?= Nothing
  ]
