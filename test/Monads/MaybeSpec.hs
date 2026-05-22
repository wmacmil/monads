module Monads.MaybeSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Monads.Maybe

tests :: TestTree
tests = testGroup "Maybe"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "safeDiv success"  $ safeDiv 10 2  @?= Just 5
  , testCase "safeDiv by zero"  $ safeDiv 10 0  @?= Nothing
  , testCase "safeHead empty"   $ safeHead ([] :: [Int]) @?= Nothing
  , testCase "safeHead nonempty" $ safeHead [1,2,3 :: Int] @?= Just 1
  , testCase "safeIndex in-bounds"  $ safeIndex [10,20,30 :: Int] 1 @?= Just 20
  , testCase "safeIndex out-of-bounds" $ safeIndex [10 :: Int] 5 @?= Nothing
  , testCase "parsePositiveInt valid"   $ parsePositiveInt "42"   @?= Just 42
  , testCase "parsePositiveInt invalid" $ parsePositiveInt "abc"  @?= Nothing
  , testCase "parsePositiveInt zero"    $ parsePositiveInt "0"    @?= Nothing
  ]

lawTests :: TestTree
lawTests = testGroup "monad laws"
  [ testProperty "left identity: return x >>= f = f x" $
      \(x :: Int) ->
        (return x >>= safeReciprocal . fromIntegral)
          == safeReciprocal (fromIntegral x :: Double)
  , testProperty "right identity: m >>= return = m" $
      \(x :: Int) ->
        let m = if x > 0 then Just x else Nothing
        in (m >>= return) == m
  , testProperty "associativity: (m >>= f) >>= g = m >>= (\\x -> f x >>= g)" $
      \(x :: Int) ->
        let m = if x /= 0 then Just x else Nothing
            f = \n -> if n > 0 then Just (n+1) else Nothing
            g = \n -> if even n then Just n else Nothing
        in ((m >>= f) >>= g) == (m >>= (\n -> f n >>= g))
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "chain of safe operations" $
      (Just 100 >>= safeDiv 200 >>= safeDiv 10) @?= Just 5
      -- 200 `safeDiv` 100 = Just 2, 10 `safeDiv` 2 = Just 5... wait
      -- Actually safeDiv x y: let's be careful
  , testCase "chain fails on Nothing" $
      (Nothing >>= safeDiv 10) @?= Nothing
  , testCase "applicative combines Just values" $
      ((*) <$> Just 6 <*> Just 7 :: Maybe Int) @?= Just 42
  , testCase "applicative short-circuits on Nothing" $
      ((*) <$> Nothing <*> Just 7 :: Maybe Int) @?= Nothing
  ]
