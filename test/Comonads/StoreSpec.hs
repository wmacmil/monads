module Comonads.StoreSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Control.Comonad
import Control.Comonad.Store
import Comonads.Store

tests :: TestTree
tests = testGroup "Store comonad"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "extract gives focus value" $
      extract (makeGrid id 5) @?= 5
  , testCase "pos gives focus position" $
      pos (makeGrid id (7 :: Int)) @?= 7
  , testCase "peek at another position" $
      at (makeGrid id 0) 10 @?= 10
  , testCase "neighbourSum" $
      neighbourSum (makeGrid id 5) @?= 15  -- 4+5+6
  ]

lawTests :: TestTree
lawTests = testGroup "comonad laws"
  [ testProperty "extend extract = id (via pos)" $
      \(p :: Int) ->
        let g = makeGrid id p
        in pos (extend (\w -> extract w) g) == p
  , testProperty "peek pos = extract" $
      \(p :: Int) ->
        let g = makeGrid (*2) p
        in peek (pos g) g == extract g
  , testProperty "seek then pos = id" $
      \(p :: Int) (q :: Int) ->
        let g = makeGrid id p
        in pos (seek q g) == q
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "smooth decreases variance" $ do
      let g  = makeGrid id 6   -- focus at 6
          g' = smooth g
          g'' = seek 6 g'
      extract g'' @?= 6  -- (5+6+7)/3 = 6
  , testCase "storeExample squares" $
      peek 4 storeExample @?= 16
  , testCase "extend over squares" $ do
      let g = store (\n -> n*n) (0 :: Int)
          g' = extend (\w -> extract w + 1) g
      peek 3 g' @?= 10  -- 3²+1 = 10
  ]
