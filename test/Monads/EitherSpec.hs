module Monads.EitherSpec (tests) where

import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.QuickCheck
import Monads.Either

tests :: TestTree
tests = testGroup "Either"
  [ unitTests
  , lawTests
  , applicationTests
  ]

unitTests :: TestTree
unitTests = testGroup "unit"
  [ testCase "parseAge valid"       $ parseAge "25"   @?= Right 25
  , testCase "parseAge empty"       $ parseAge ""     @?= Left (EmptyField "age")
  , testCase "parseAge bad string"  $ parseAge "abc"  @?= Left (InvalidInt "abc")
  , testCase "parseName valid"      $ parseName "Bob" @?= Right "Bob"
  , testCase "parseName empty"      $ parseName ""    @?= Left (EmptyField "name")
  , testCase "validateEmail ok"     $ validateEmail "a@b.com" @?= Right "a@b.com"
  , testCase "validateEmail bad"    $ validateEmail "noatsign" @?= Left (InvalidEmail "noatsign")
  , testCase "safeDiv ok"           $ safeDiv 10 2    @?= Right 5
  , testCase "safeDiv zero"         $ safeDiv 10 0    @?= Left "division by zero"
  ]

lawTests :: TestTree
lawTests = testGroup "monad laws"
  [ testProperty "right identity" $
      \(n :: Int) ->
        let e = if n > 0 then Right n else Left ("neg" :: String)
        in (e >>= return) == e
  , testProperty "left identity" $
      \(n :: Int) ->
        (return n >>= \x -> if x > 0 then Right x else Left ("neg" :: String))
          == (if n > 0 then Right n else Left "neg")
  , testProperty "associativity" $
      \(n :: Int) ->
        let e = if n > 0 then Right n else Left ("neg" :: String)
            f x = if x < 100 then Right (x*2) else Left "too big"
            g x = if even x  then Right x    else Left "odd"
        in ((e >>= f) >>= g) == (e >>= \x -> f x >>= g)
  ]

applicationTests :: TestTree
applicationTests = testGroup "application"
  [ testCase "parseUser success" $
      parseUser "Alice" "30" "alice@example.com"
        @?= Right ("Alice", 30, "alice@example.com")
  , testCase "parseUser bad name" $
      parseUser "" "30" "a@b.com"
        @?= Left (EmptyField "name")
  , testCase "parseUser bad email" $
      parseUser "Bob" "25" "invalid"
        @?= Left (InvalidEmail "invalid")
  , testCase "pipeline propagates first error" $
      pipeline 100 0 5 @?= Left "division by zero"
  ]
