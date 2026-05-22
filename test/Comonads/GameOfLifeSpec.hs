module Comonads.GameOfLifeSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Control.Comonad
import Control.Comonad.Store
import Comonads.GameOfLife

tests :: TestTree
tests = testGroup "GameOfLife comonad"
  [ unitTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "blinker has 3 live cells at gen 0" $
      let alive = filter (\c -> peek c blinker) cells
          cells  = [(r,c) | r <- [0..2], c <- [0..3]]
      in length alive @?= 3
  , testCase "blinker has 3 live cells at gen 1" $
      let b1    = nextGen blinker
          alive = filter (\c -> peek c b1) cells
          cells  = [(r,c) | r <- [0..2], c <- [0..3]]
      in length alive @?= 3
  , testCase "blinker period 2" $
      let b2 = nextGen (nextGen blinker)
          cells = [(r,c) | r <- [0..2], c <- [0..3]]
          same c = peek c b2 == peek c blinker
      in all same cells @?= True
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "glider has 5 live cells at gen 0" $
      let alive = filter (\c -> peek c glider) cells
          cells  = [(r,c) | r <- [-1..3], c <- [-1..4]]
      in length alive @?= 5
  , testCase "glider has 5 live cells after 4 gens" $
      let g4    = iterateLife 4 glider !! 4
          alive = filter (\c -> peek c g4) cells
          cells  = [(r,c) | r <- [-1..4], c <- [-1..5]]
      in length alive @?= 5
  , testCase "empty grid stays empty" $
      let g = fromPattern []
          g1 = nextGen g
          cells = [(r,c) | r <- [0..3], c <- [0..3]]
      in all (\c -> not (peek c g1)) cells @?= True
  ]
