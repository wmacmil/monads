module Comonads.ListZipperSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Control.Comonad
import Comonads.ListZipper

tests :: TestTree
tests = testGroup "ListZipper comonad"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "extract gives focus" $
      extract (Zipper [] (5 :: Int) []) @?= 5
  , testCase "right moves focus" $
      extract (right (Zipper [] 1 [2,3 :: Int])) @?= 2
  , testCase "left moves focus" $
      extract (left (Zipper [0,1 :: Int] 2 [])) @?= 0
  , testCase "neighbourhood" $
      neighbourhood (Zipper [-1 :: Int] 0 [1]) @?= (-1, 0, 1)
  , testCase "fromList Just" $
      fmap extract (fromList [1,2,3 :: Int]) @?= Just 1
  , testCase "fromList Nothing is Nothing" $
      case fromList ([] :: [Int]) of { Nothing -> return (); Just _ -> assertFailure "expected Nothing" }
  ]

lawTests :: TestTree
lawTests = testGroup "comonad laws"
  [ testProperty "extract . right . left = extract (when well-defined)" $
      \(NonEmpty xs) ->
        let z = Zipper ([] :: [Int]) (head xs) (tail xs)
        in extract (left (right z)) == extract z
  , testProperty "extend extract = id (first element)" $
      \(x :: Int) ->
        let z = Zipper [] x [1,2,3 :: Int]
        in extract (extend extract z) == x
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "extend neighbourhood sum" $ do
      let z   = Zipper (repeat (-1)) (0 :: Int) (repeat 1)
          z'  = extend (\zz -> let (l,c,r) = neighbourhood zz in l+c+r) z
      extract z' @?= 0
  , testCase "rightN moves n steps" $
      extract (rightN 3 (Zipper [] 0 [1,2,3,4,5 :: Int])) @?= 3
  , testCase "toList symmetric" $ do
      let z = Zipper [-1,-2 :: Int] 0 [1,2]
      toList 2 z @?= [-2,-1,0,1,2]
  ]
