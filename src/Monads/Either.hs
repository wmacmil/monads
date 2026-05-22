-- | Monads.Either
--
-- The Either monad (also called the Error monad) extends Maybe by attaching
-- a typed error value to failures.  Left carries the error; Right carries
-- the success.
--
-- Dual note: Either e is the monad arising from the free monad on a constant
-- functor; it is NOT the co-product in Hask but the coproduct in the comma
-- category.
--
-- Citation: Wadler, P. (1992). Monads for Functional Programming.
--   https://homepages.inf.ed.ac.uk/wadler/papers/marktoberdorf/baastad.pdf
module Monads.Either
  ( ParseError(..)
  , parseAge
  , parseName
  , parseUser
  , validateEmail
  , safeDiv
  , pipeline
  , runExamples
  ) where

-- ---------------------------------------------------------------------------
-- The standard Haskell Either type and its Monad instance (in base):
--
--   data Either e a = Left e | Right a
--
--   instance Monad (Either e) where
--     return = Right
--     Left  e >>= _ = Left e
--     Right x >>= f = f x
-- ---------------------------------------------------------------------------

data ParseError
  = EmptyField String
  | InvalidInt  String
  | OutOfRange  String Int Int
  | InvalidEmail String
  deriving (Show, Eq)

-- | Parse a non-negative age.
parseAge :: String -> Either ParseError Int
parseAge "" = Left (EmptyField "age")
parseAge s  = case reads s of
  [(n, "")] | n >= 0 && n <= 150 -> Right n
             | otherwise          -> Left (OutOfRange "age" n 0)
  _                               -> Left (InvalidInt s)

-- | Parse a non-empty name.
parseName :: String -> Either ParseError String
parseName "" = Left (EmptyField "name")
parseName s  = Right s

-- | Validate an email address (minimal: must contain '@').
validateEmail :: String -> Either ParseError String
validateEmail s
  | '@' `elem` s = Right s
  | otherwise    = Left (InvalidEmail s)

-- | Parse a user record from raw strings.
parseUser :: String -> String -> String -> Either ParseError (String, Int, String)
parseUser rawName rawAge rawEmail = do
  name  <- parseName rawName
  age   <- parseAge rawAge
  email <- validateEmail rawEmail
  return (name, age, email)

-- | Safe division with an error message.
safeDiv :: Int -> Int -> Either String Int
safeDiv _ 0 = Left "division by zero"
safeDiv x y = Right (x `div` y)

-- | A pipeline that short-circuits on the first Left.
pipeline :: Int -> Int -> Int -> Either String Int
pipeline x y z = do
  a <- safeDiv x y
  b <- safeDiv a z
  return (a + b)

runExamples :: IO ()
runExamples = do
  putStrLn "=== Monads.Either ==="
  print (parseAge "25")             -- Right 25
  print (parseAge "")               -- Left (EmptyField "age")
  print (parseAge "abc")            -- Left (InvalidInt "abc")
  print (parseAge "200")            -- Left (OutOfRange ...)
  print (parseUser "Alice" "30" "alice@example.com")   -- Right ...
  print (parseUser "" "30" "alice@example.com")         -- Left (EmptyField "name")
  print (pipeline 100 5 2)          -- Right (20 + 10) = Right 30... actually 20+10
  print (pipeline 100 0 2)          -- Left "division by zero"
