module Monads.StateSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Control.Monad.State
import Monads.State

tests :: TestTree
tests = testGroup "State"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "push then pop" $ do
      let (r, s) = runState (push 1 >> pop) ([] :: Stack Int)
      r @?= Just 1
      s @?= []
  , testCase "peek does not remove" $ do
      let (r, s) = runState (push 42 >> peek) ([] :: Stack Int)
      r @?= Just 42
      s @?= [42]
  , testCase "pop empty stack returns Nothing" $
      fst (runState (pop :: State (Stack Int) (Maybe Int)) []) @?= Nothing
  , testCase "stackOps final stack has 10 on top" $
      head (snd (runState stackOps ([] :: Stack Int))) @?= 10
  , testCase "freshId increments" $
      runState (freshId >> freshId >> freshId) (0 :: Counter)
        @?= (2, 3)
  ]

lawTests :: TestTree
lawTests = testGroup "monad laws"
  [ testProperty "get then put is identity" $
      \(s :: Int) ->
        execState (get >>= put) s == s
  , testProperty "put then get returns put value" $
      \(s :: Int) ->
        evalState (put s >> get) (0 :: Int) == s
  , testProperty "modify twice = compose" $
      \(s :: Int) ->
        execState (modify (+1) >> modify (*2)) s
          == execState (modify ((*2) . (+1))) s
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "numberTree assigns consecutive IDs" $ do
      let t = Node (Node Leaf 'a' Leaf) 'b' (Node Leaf 'c' Leaf)
          (_, count) = runState (numberTree t) 0
      count @?= 3
  , testCase "numberTree in-order numbering" $ do
      let t = Node (Node Leaf 'a' Leaf) 'b' (Node Leaf 'c' Leaf)
          (numbered, _) = runState (numberTree t) 0
          ids = collectIds numbered
      ids @?= [0,1,2]
  ]

collectIds :: Tree (a, Int) -> [Int]
collectIds Leaf           = []
collectIds (Node l (_,i) r) = collectIds l ++ [i] ++ collectIds r
