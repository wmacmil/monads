-- | Monads.Reader
--
-- The Reader monad (also called the Environment monad) threads a read-only
-- environment through a computation without passing it explicitly.
--
-- Underlying type: Reader r a  ≅  r -> a
-- This makes it the monad arising from the self-adjunction of the
-- product-with-r functor (Curry/Lambda adjunction).
--
-- Dual: The Env comonad is the categorical dual — see Comonads.Env.
--
-- Citation: Jones, M.P. (1995). Functional Programming with Overloading
--   and Higher-Order Polymorphism.
--   https://web.cecs.pdx.edu/~mpj/pubs/springschool95.pdf
module Monads.Reader
  ( Config(..)
  , defaultConfig
  , greet
  , fullGreeting
  , indented
  , lookupVar
  , Env
  , Expr(..)
  , evalExpr
  , runExamples
  ) where

import Control.Applicative (liftA2)
import Control.Monad.Reader
import qualified Data.Map.Strict as Map

-- ---------------------------------------------------------------------------
-- Control.Monad.Reader provides:
--
--   newtype ReaderT r m a = ReaderT { runReaderT :: r -> m a }
--   type    Reader  r a   = ReaderT r Identity a
--
--   ask    :: Reader r r          -- retrieve the whole environment
--   asks   :: (r -> a) -> Reader r a  -- project a field
--   local  :: (r -> r) -> Reader r a -> Reader r a  -- run with modified env
--   reader :: (r -> a) -> Reader r a
-- ---------------------------------------------------------------------------

data Config = Config
  { cfgGreeting :: String
  , cfgIndent   :: Int
  , cfgDebug    :: Bool
  } deriving (Show, Eq)

defaultConfig :: Config
defaultConfig = Config
  { cfgGreeting = "Hello"
  , cfgIndent   = 2
  , cfgDebug    = False
  }

-- | Produce a greeting using the configured prefix.
greet :: String -> Reader Config String
greet name = do
  greeting <- asks cfgGreeting
  return (greeting ++ ", " ++ name ++ "!")

-- | Produce an indented greeting.
indented :: String -> Reader Config String
indented msg = do
  n <- asks cfgIndent
  return (replicate n ' ' ++ msg)

-- | A greeting with indentation and optional debug info.
fullGreeting :: String -> Reader Config String
fullGreeting name = do
  msg <- greet name
  ind <- indented msg
  dbg <- asks cfgDebug
  if dbg
    then return ("[DEBUG] " ++ ind)
    else return ind

-- | A tiny variable-environment evaluator.
type Env = Map.Map String Int

data Expr
  = Lit Int
  | Var String
  | Add Expr Expr
  | Mul Expr Expr
  deriving (Show)

evalExpr :: Expr -> Reader Env (Maybe Int)
evalExpr (Lit n)   = return (Just n)
evalExpr (Var v)   = asks (Map.lookup v)
evalExpr (Add l r) = do
  lv <- evalExpr l
  rv <- evalExpr r
  return (liftA2 (+) lv rv)
evalExpr (Mul l r) = do
  lv <- evalExpr l
  rv <- evalExpr r
  return (liftA2 (*) lv rv)

lookupVar :: String -> Reader Env (Maybe Int)
lookupVar v = asks (Map.lookup v)

runExamples :: IO ()
runExamples = do
  putStrLn "=== Monads.Reader ==="
  let cfg = defaultConfig
  putStrLn (runReader (fullGreeting "World") cfg)
  putStrLn (runReader (fullGreeting "Alice") cfg { cfgDebug = True })
  -- local: temporarily change the greeting
  let altGreeting = local (\c -> c { cfgGreeting = "Hi" }) (greet "Bob")
  putStrLn (runReader altGreeting cfg)
  -- expression evaluator
  let env  = Map.fromList [("x", 3), ("y", 4)]
      expr = Add (Mul (Var "x") (Var "x")) (Mul (Var "y") (Var "y"))
  print (runReader (evalExpr expr) env)  -- Just 25 (3²+4²=25)
