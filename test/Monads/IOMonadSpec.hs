module Monads.IOMonadSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Monads.IOMonad

tests :: TestTree
tests = testGroup "IOMonad"
  [ unitTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "countLines sandbox file" $ do
      n <- countLines sandboxPath
      n @?= 5
  , testCase "wordFrequency is non-empty" $ do
      freq <- wordFrequency sandboxPath
      (not (null freq)) @?= True
  , testCase "interactiveEcho prefixes line numbers" $
      interactiveEcho "a\nb\n" @?= "1: a\n2: b\n"
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "interactiveEcho single line" $
      interactiveEcho "hello\n" @?= "1: hello\n"
  , testCase "interactiveEcho empty" $
      interactiveEcho "" @?= ""
  , testCase "countLines returns positive number" $ do
      n <- countLines sandboxPath
      (n > 0) @?= True
  ]
