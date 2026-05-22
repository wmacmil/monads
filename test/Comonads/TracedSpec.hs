module Comonads.TracedSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Control.Comonad
import Control.Comonad.Traced
import Comonads.Traced

tests :: TestTree
tests = testGroup "Traced comonad"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "extract = apply to mempty (String)" $
      extract buildString @?= "base"
  , testCase "trace applies suffix" $
      trace "!" buildString @?= "base!"
  , testCase "scoreByPrefix empty" $
      extract scoreByPrefix @?= 0
  , testCase "scoreByPrefix a-prefix" $
      trace "alpha" scoreByPrefix @?= 10
  , testCase "scoreByPrefix non-a" $
      trace "beta" scoreByPrefix @?= 1
  , testCase "accumulateSum empty" $
      extract accumulateSum @?= 0
  , testCase "accumulateSum list" $
      trace [1,2,3,4,5] accumulateSum @?= 15
  ]

lawTests :: TestTree
lawTests = testGroup "comonad laws"
  [ testProperty "extract = runTraced w mempty" $
      \(s :: String) ->
        let w = traced (\t -> t ++ s)
        in extract w == runTraced w mempty
  , testProperty "extend extract = id" $
      \(s :: String) ->
        let w = traced (\t -> t ++ s)
        in runTraced (extend extract w) mempty == runTraced w mempty
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "extend modifies output" $
      trace [1,2,3 :: Int] (extend (\w -> extract w + 1) accumulateSum) @?= 7
  , testCase "traced String function" $ do
      let w = traced (\t -> t ++ "!")
      trace "hello" w @?= "hello!"
      extract w @?= "!"
  ]
