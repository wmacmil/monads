module Comonads.StreamSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Control.Comonad
import Comonads.Stream

tests :: TestTree
tests = testGroup "Stream comonad"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "extract nats 0 = 0" $
      extract (nats 0) @?= 0
  , testCase "toList 5 nats = [0..4]" $
      toList 5 (nats 0) @?= [0,1,2,3,4]
  , testCase "fibonacci first 10" $
      toList 10 fibonacci @?= [0,1,1,2,3,5,8,13,21,34]
  , testCase "streamOf constant" $
      toList 4 (streamOf 'x') @?= "xxxx"
  ]

lawTests :: TestTree
lawTests = testGroup "comonad laws"
  [ testProperty "extract . duplicate head = extract" $
      \(NonNegative n) ->
        let s = nats (n `mod` 1000)
        -- duplicate s :: Stream (Stream Int)
        -- extract (duplicate s) :: Stream Int
        in extract (extract (duplicate s)) == extract s
  , testProperty "fmap extract . duplicate = id (finite prefix)" $
      \(NonNegative start) ->
        let s   = nats (start `mod` 100)
            s'  = (fmap extract . duplicate) s
        in toList 5 s' == toList 5 s
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "extend squares each position" $
      toList 5 (extend (\(x :> _) -> x*x) (nats 0)) @?= [0,1,4,9,16]
  , testCase "runningAverage" $
      let ds = fromList [1.0, 3.0, 5.0, 7.0, 9.0, 11.0 :: Double]
      in take 4 (toList 6 (runningAverage ds)) @?= [3.0, 5.0, 7.0, 9.0]
  , testCase "interleave alternates" $
      toList 4 (interleave (streamOf 0) (streamOf 1 :: Stream Int))
        @?= [0,1,0,1]
  ]
