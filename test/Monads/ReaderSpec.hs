module Monads.ReaderSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Control.Monad.Reader
import qualified Data.Map.Strict as Map
import Monads.Reader

tests :: TestTree
tests = testGroup "Reader"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "greet with default config" $
      runReader (greet "World") defaultConfig @?= "Hello, World!"
  , testCase "greet with custom greeting" $
      runReader (greet "Alice") defaultConfig { cfgGreeting = "Hi" }
        @?= "Hi, Alice!"
  , testCase "indented" $
      runReader (indented "test") defaultConfig @?= "  test"
  , testCase "fullGreeting no debug" $
      runReader (fullGreeting "Bob") defaultConfig @?= "  Hello, Bob!"
  , testCase "fullGreeting with debug" $
      runReader (fullGreeting "Bob") defaultConfig { cfgDebug = True }
        @?= "[DEBUG]   Hello, Bob!"
  ]

lawTests :: TestTree
lawTests = testGroup "monad laws"
  [ testCase "right identity: m >>= return = m" $
      runReader (greet "X" >>= return) defaultConfig
        @?= runReader (greet "X") defaultConfig
  , testCase "left identity: return x >>= f = f x" $
      let s = "World"
          f = greet
      in runReader (return s >>= f) defaultConfig
           @?= runReader (f s) defaultConfig
  , testCase "ask retrieves environment" $
      runReader ask defaultConfig @?= defaultConfig
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "evalExpr with vars" $
      let env  = Map.fromList [("x", 3), ("y", 4)]
          expr = Add (Mul (Var "x") (Var "x")) (Mul (Var "y") (Var "y"))
      in runReader (evalExpr expr) env @?= Just 25
  , testCase "evalExpr missing var" $
      let env  = Map.fromList [("x", 3)]
          expr = Add (Var "x") (Var "y")
      in runReader (evalExpr expr) env @?= Nothing
  , testCase "local overrides env" $
      let alt = local (\c -> c { cfgGreeting = "Bye" }) (greet "Eve")
      in runReader alt defaultConfig @?= "Bye, Eve!"
  ]
