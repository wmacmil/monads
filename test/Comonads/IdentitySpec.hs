module Comonads.IdentitySpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Control.Comonad
import Control.Comonad.Identity
import Comonads.Identity

tests :: TestTree
tests = testGroup "Identity comonad"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "extract" $
      extract (Identity (42 :: Int)) @?= 42
  , testCase "duplicate wraps" $
      extract (duplicate (Identity (1 :: Int))) @?= Identity 1
  , testCase "extend doubles" $
      extract (applyExtend 5) @?= 10
  ]

lawTests :: TestTree
lawTests = testGroup "comonad laws"
  [ testProperty "left counit: extract . duplicate = id" $
      \(x :: Int) -> comonadLawCheck x
  , testProperty "right counit: fmap extract . duplicate = id" $
      \(x :: Int) ->
        let w = Identity x
        in (fmap extract . duplicate) w == w
  , testProperty "extend extract = id" $
      \(x :: Int) ->
        let w = Identity x
        in extend extract w == w
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "extend applies function in context" $
      extract (extend (\(Identity n) -> n * 3) (Identity 7 :: Identity Int)) @?= 21
  , testCase "fmap is consistent with extend" $ do
      let w = Identity (5 :: Int)
      extract (fmap (+1) w) @?= extract (extend (\(Identity n) -> n+1) w)
  ]
