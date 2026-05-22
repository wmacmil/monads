module Monads.FreeSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Monads.Free

tests :: TestTree
tests = testGroup "Free"
  [ unitTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "greetUser output lines" $
      runPure ["Alice"] greetUser
        @?= ["What is your name?", "Hello, Alice!"]
  , testCase "echo output" $
      runPure ["test input"] echo @?= ["> test input"]
  , testCase "empty input stops ReadLine" $
      runPure [] echo @?= []
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "Terminal DSL runs correctly" $ do
      let prog = do
            printLine "line 1"
            printLine "line 2"
            printLine "line 3"
      runPure [] prog @?= ["line 1", "line 2", "line 3"]
  , testCase "runPure with multiple inputs" $
      let twoEchoes = echo >> echo
      in runPure ["first", "second"] twoEchoes
           @?= ["> first", "> second"]
  , testCase "PrintLine does not consume input" $
      runPure ["x"] (printLine "hello" >> echo)
        @?= ["hello", "> x"]
  ]
