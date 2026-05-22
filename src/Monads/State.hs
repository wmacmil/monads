-- | Monads.State
--
-- The State monad threads a mutable state value through a pure computation.
-- It combines Reader (read the state) and Writer (write the state) in one:
--
--   State s a  ≅  s -> (a, s)
--
-- Every bind threads the output state of one action as the input state
-- of the next, simulating imperative state in a purely functional setting.
--
-- Category theory: State s is the monad arising from the product-with-s
-- and hom-from-s adjunction: (- × s) ⊣ (s → -).
-- This is the same adjunction that gives the Env and Store comonads.
--
-- Dual: The Store comonad (s → a, s) is the categorical dual — see Comonads.Store.
--
-- Citation: Wadler, P. (1992). Monads for Functional Programming.
--   https://homepages.inf.ed.ac.uk/wadler/papers/marktoberdorf/baastad.pdf
module Monads.State
  ( Stack
  , push
  , pop
  , peek
  , stackOps
  , numberTree
  , Tree(..)
  , Counter
  , freshId
  , runExamples
  ) where

import Control.Monad.State

-- ---------------------------------------------------------------------------
-- Control.Monad.State provides:
--
--   newtype StateT s m a = StateT { runStateT :: s -> m (a, s) }
--   type    State  s a   = StateT s Identity a
--
--   get    :: State s s           -- read the current state
--   put    :: s -> State s ()     -- overwrite the state
--   modify :: (s -> s) -> State s ()  -- update the state
--   gets   :: (s -> a) -> State s a   -- project from state
-- ---------------------------------------------------------------------------

-- | A simple stack implementation using State.
type Stack a = [a]

push :: a -> State (Stack a) ()
push x = modify (x:)

pop :: State (Stack a) (Maybe a)
pop = do
  s <- get
  case s of
    []   -> return Nothing
    x:xs -> do put xs; return (Just x)

peek :: State (Stack a) (Maybe a)
peek = gets (\s -> case s of { [] -> Nothing; x:_ -> Just x })

-- | A sequence of stack operations demonstrating bind threading state.
stackOps :: State (Stack Int) [Maybe Int]
stackOps = do
  push 1
  push 2
  push 3
  a <- pop
  b <- pop
  push 10
  c <- peek
  return [a, b, c]

-- | A binary tree we will number with unique IDs.
data Tree a = Leaf | Node (Tree a) a (Tree a) deriving (Show, Eq)

-- | Assign a unique counter value to every node in a tree (in-order).
type Counter = Int

freshId :: State Counter Int
freshId = do
  n <- get
  modify (+1)
  return n

numberTree :: Tree a -> State Counter (Tree (a, Int))
numberTree Leaf         = return Leaf
numberTree (Node l x r) = do
  l' <- numberTree l
  i  <- freshId
  r' <- numberTree r
  return (Node l' (x, i) r')

runExamples :: IO ()
runExamples = do
  putStrLn "=== Monads.State ==="
  let (results, finalStack) = runState stackOps []
  putStrLn ("Stack results: " ++ show results)
  putStrLn ("Final stack:   " ++ show finalStack)
  let t = Node (Node Leaf 'a' Leaf) 'b' (Node Leaf 'c' Leaf)
      (numbered, count) = runState (numberTree t) 0
  print numbered
  putStrLn ("Nodes visited: " ++ show count)
