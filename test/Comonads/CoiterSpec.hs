module Comonads.CoiterSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Control.Comonad
import Control.Comonad.Cofree (unwrap)
import Comonads.Coiter

tests :: TestTree
tests = testGroup "Coiter comonad"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "coiterNats starts at 0" $
      coiterTake 5 (coiterNats 0) @?= [0,1,2,3,4]
  , testCase "coiterNats starts at 10" $
      coiterTake 3 (coiterNats 10) @?= [10,11,12]
  , testCase "coiterFibs first 10" $
      coiterTake 10 coiterFibs @?= [0,1,1,2,3,5,8,13,21,34]
  , testCase "coiterMap doubles" $
      coiterTake 4 (coiterMap (*2) (coiterNats 1)) @?= [2,4,6,8]
  ]

lawTests :: TestTree
lawTests = testGroup "comonad laws"
  [ testProperty "extract . duplicate gives same head" $
      \(NonNegative n) ->
        let s = coiterNats (n `mod` 100)
        -- duplicate s :: CoiterStream (CoiterStream Int)
        -- extract (duplicate s) :: CoiterStream Int (same as s)
        in coiterTake 5 (extract (duplicate s)) == coiterTake 5 s
  , testProperty "extend extract = id (first n elements)" $
      \(NonNegative n) ->
        let s = coiterNats (n `mod` 100)
        in coiterTake 5 (extend extract s) == coiterTake 5 s
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "extend squares" $
      coiterTake 5 (extend (\w -> extract w * extract w) (coiterNats 1)) @?= [1,4,9,16,25]
  , testCase "binary tree root" $
      extract (coiterBinTree 1) @?= 1
  , testCase "binary tree has two children" $
      length (unwrap (coiterBinTree (1 :: Int))) @?= 2
  ]
