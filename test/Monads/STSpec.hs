module Monads.STSpec (tests) where

import qualified Data.Map.Strict as Map
import Data.List (sort)
import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Monads.ST

tests :: TestTree
tests = testGroup "ST"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "sumArray [1..100] = 5050" $
      sumArray [1..100] @?= 5050
  , testCase "sumArray empty = 0" $
      sumArray [] @?= 0
  , testCase "bubbleSort" $
      bubbleSort [5,3,1,4,2 :: Int] @?= [1,2,3,4,5]
  , testCase "fibST 0 = 0" $
      fibST 0 @?= 0
  , testCase "fibST 10 = 55" $
      fibST 10 @?= 55
  , testCase "fibST 50 = 12586269025" $
      fibST 50 @?= 12586269025
  ]

lawTests :: TestTree
lawTests = testGroup "laws"
  [ testProperty "sumArray = sum" $
      \(xs :: [Int]) -> sumArray xs == sum xs
  , testProperty "bubbleSort = sort" $
      \(xs :: [Int]) -> bubbleSort xs == sort xs
  , testProperty "fibST matches naive for small n" $
      \(NonNegative n) ->
        let n' = n `mod` 20
            fib :: Int -> Integer
            fib 0 = 0
            fib 1 = 1
            fib k = fib (k-1) + fib (k-2)
        in fibST n' == fib n'
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "histogram counts correctly" $
      histogram ("abracadabra" :: String)
        @?= Map.fromList [('a',5),('b',2),('r',2),('c',1),('d',1)]
  , testCase "histogram empty" $
      histogram ("" :: String) @?= Map.empty
  ]
