module Comonads.CofreeRoseSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Control.Comonad
import Comonads.CofreeRose

tests :: TestTree
tests = testGroup "CofreeRose comonad"
  [ unitTests
  , lawTests
  , applicationTests
  ]

sampleTree :: RoseTree Int
sampleTree = node 1 [ node 2 [leaf 4, leaf 5], node 3 [leaf 6] ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "extract root" $
      extract sampleTree @?= 1
  , testCase "depth" $
      depth sampleTree @?= 2
  , testCase "size" $
      size sampleTree @?= 6
  , testCase "paths" $
      paths sampleTree @?= [[1,2,4],[1,2,5],[1,3,6]]
  , testCase "leaf depth = 0" $
      depth (leaf 'a') @?= 0
  , testCase "leaf size = 1" $
      size (leaf 'a') @?= 1
  ]

lawTests :: TestTree
lawTests = testGroup "comonad laws"
  [ testCase "extract . duplicate = id (root)" $
      (extract . duplicate) sampleTree @?= sampleTree
  , testCase "extend extract root = root" $
      extract (extend extract sampleTree) @?= extract sampleTree
  , testProperty "fmap id = id on labels" $
      \(xs :: [Int]) ->
        let t = foldr (\x acc -> node x [acc]) (leaf 0) xs
        in fmap id t == t
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "labelDepths annotates correctly" $ do
      let t' = labelDepths sampleTree
      extract t' @?= (1, 2)
  , testCase "extend size gives subtree sizes" $ do
      let t' = extend size sampleTree
      extract t' @?= 6
  , testCase "mapLabels doubles labels" $
      extract (mapLabels (*2) sampleTree) @?= 2
  ]
