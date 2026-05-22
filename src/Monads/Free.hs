-- | Monads.Free
--
-- The Free monad over a functor f gives the "most general" monad
-- whose Kleisli arrows have the shape of f-trees:
--
--   data Free f a = Pure a | Free (f (Free f a))
--
-- Any functor f generates a Free monad.  To interpret it, provide a
-- natural transformation (f-algebra) from f to your target monad.
-- This separates the *description* of a computation (the Free tree)
-- from its *interpretation* (the algebra).
--
-- Connection: The Coiter comonad is the categorical dual of Free.
-- See Comonads.Coiter.
--
-- Connection to operads: the free monad on a signature functor Σ is the
-- term monad; its algebras are exactly Σ-algebras (initial algebra of
-- Σ-alg).  This is the operadic perspective on free monads.
--
-- Citation: Swierstra, W. (2008). Data Types à la Carte.
--   Journal of Functional Programming 18(4), 423–436.
--   https://www.cs.ru.nl/~wouters/Publications/DataTypesALaCarte.pdf
module Monads.Free
  ( TerminalF(..)
  , Terminal
  , printLine
  , readLine
  , echo
  , greetUser
  , runPure
  , runIO
  , ConsoleF(..)
  , Console
  , runExamples
  ) where

import Control.Monad.Free

-- ---------------------------------------------------------------------------
-- Control.Monad.Free provides:
--
--   data Free f a = Pure a | Free (f (Free f a))
--
--   liftF  :: Functor f => f a -> Free f a
--   foldFree :: Monad m => (forall x. f x -> m x) -> Free f a -> m a
-- ---------------------------------------------------------------------------

-- | The functor for a simple console DSL.
data ConsoleF next
  = PrintLine String next     -- print a line, then continue
  | ReadLine  (String -> next) -- read a line, pass it on
  deriving Functor

type Console = Free ConsoleF

-- | Lift operations into the Console free monad.
printLine :: String -> Console ()
printLine s = liftF (PrintLine s ())

readLine :: Console String
readLine = liftF (ReadLine id)

-- | Echo a line back, prefixed with "> ".
echo :: Console ()
echo = do
  s <- readLine
  printLine ("> " ++ s)

-- | A small console program: greet, read name, reply.
greetUser :: Console ()
greetUser = do
  printLine "What is your name?"
  name <- readLine
  printLine ("Hello, " ++ name ++ "!")

-- | Pure interpreter: supply input lines, collect output lines.
runPure :: [String] -> Console a -> [String]
runPure _      (Pure _)              = []
runPure inputs (Free (PrintLine s k)) = s : runPure inputs k
runPure []     (Free (ReadLine _))    = []
runPure (i:is) (Free (ReadLine k))   = runPure is (k i)

-- | IO interpreter: reads from stdin, prints to stdout.
runIO :: Console a -> IO a
runIO = foldFree interpret
  where
    interpret (PrintLine s k) = putStrLn s >> return k
    interpret (ReadLine  k)   = fmap k getLine

-- | A second example DSL: a simple terminal with two operations.
data TerminalF next
  = TWrite String next
  | THalt
  deriving Functor

type Terminal = Free TerminalF

-- | 'TerminalF' write.
twrite :: String -> Terminal ()
twrite s = liftF (TWrite s ())

-- | Interpret Terminal into a list of strings.
runTerminal :: Terminal a -> [String]
runTerminal (Pure _)            = []
runTerminal (Free (TWrite s k)) = s : runTerminal k
runTerminal (Free THalt)        = []

runExamples :: IO ()
runExamples = do
  putStrLn "=== Monads.Free ==="
  let output = runPure ["Alice"] greetUser
  mapM_ putStrLn output
  let prog = do { twrite "line 1"; twrite "line 2"; twrite "line 3" }
  print (runTerminal prog)
