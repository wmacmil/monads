module Comonads.EnvSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Control.Comonad
import Control.Comonad.Env
import Comonads.Env

tests :: TestTree
tests = testGroup "Env comonad"
  [ unitTests
  , lawTests
  , applicationTests
  ]

cfg :: Config
cfg = Config { cfgPrefix = "[X] ", cfgMaxLen = 3 }

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "extract gives value" $
      extract (env cfg "hello") @?= "hello"
  , testCase "ask gives environment" $
      ask (env cfg "hello") @?= cfg
  , testCase "configuredLength truncates" $
      extract (extend configuredLength (env cfg "hello")) @?= "hel"
  , testCase "addPrefix prepends" $
      extract (extend addPrefix (env cfg "world")) @?= "[X] world"
  ]

lawTests :: TestTree
lawTests = testGroup "comonad laws"
  [ testProperty "extract . duplicate preserves value" $
      \(s :: String) ->
        let w = env cfg s
        -- can't compare Env with == (no Eq instance), compare extract
        in extract ((extract . duplicate) w) == extract w
  , testProperty "fmap extract . duplicate preserves value" $
      \(s :: String) ->
        let w = env cfg s
        in extract ((fmap extract . duplicate) w) == extract w
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "local transforms environment" $ do
      let w  = env cfg "test"
          w' = transformEnv w
      ask w' @?= cfg { cfgMaxLen = 3 }
  , testCase "extend is context-aware" $
      let w = env cfg { cfgMaxLen = 2 } "abcde"
      in extract (extend configuredLength w) @?= "ab"
  ]
