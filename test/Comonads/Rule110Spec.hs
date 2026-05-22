module Comonads.Rule110Spec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Control.Comonad
import Comonads.Rule110
import Comonads.ListZipper (Zipper(..), toList)

tests :: TestTree
tests = testGroup "Rule110 comonad"
  [ unitTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "rule110 111 -> 0" $
      -- need focus surrounded by 1s: Zipper [1,...] 1 [1,...]
      let tape = Zipper (repeat 1) 1 (repeat 1)
      in rule110Step tape @?= 0
  , testCase "rule110 110 -> 1" $
      let tape = mkTape [1,1,0]
      in rule110Step tape @?= 1
  , testCase "rule110 000 -> 0" $
      let tape = mkTape [0,0,0]
      in rule110Step tape @?= 0
  , testCase "rule110 011 -> 1" $
      let tape = mkTape [0,1,1]
      in rule110Step tape @?= 1
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "single cell gen 0 has one live cell" $
      toList 3 singleCell @?= [0,0,0,1,0,0,0]
  , testCase "step produces non-trivial next gen" $ do
      let t1 = stepTape singleCell
          cs = toList 3 t1
      cs /= [0,0,0,0,0,0,0] @?= True
  , testCase "10 generations all valid (0 or 1)" $ do
      let gens = iterateTape 10 singleCell
          valid g = all (\x -> x == 0 || x == 1) (toList 15 g)
      all valid gens @?= True
  ]
