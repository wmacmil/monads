-- | Monads.IOMonad
--
-- The IO monad is Haskell's mechanism for sequencing real-world effects
-- (file I/O, network, randomness, time) while maintaining referential
-- transparency in the rest of the language.
--
-- Moggi (1991) showed that any notion of computation can be modelled as
-- a monad; Peyton Jones & Wadler (1993) implemented IO as a monad in
-- Haskell, replacing the earlier approach of "dialogue I/O".
--
-- Operationally: IO a is an abstract description of an action; only the
-- runtime "executes" it.  This is why `main :: IO ()` — the runtime runs
-- exactly one IO action.
--
-- Citation: Moggi, E. (1991). Notions of Computation and Monads.
--   https://www.cs.cmu.edu/~crary/819-f09/Moggi91.pdf
module Monads.IOMonad
  ( countLines
  , wordFrequency
  , copyFile'
  , interactiveEcho
  , runExamples
  , sandboxPath
  ) where

import Data.Char (toLower)
import qualified Data.Map.Strict as Map
import System.IO

-- | Path to the sandbox fixture file.  Tests use this path.
sandboxPath :: FilePath
sandboxPath = "sandbox/IO/sample.txt"

-- | Count the number of lines in a file.
countLines :: FilePath -> IO Int
countLines path = do
  contents <- readFile path
  return (length (lines contents))

-- | Count word frequencies in a file (case-insensitive).
wordFrequency :: FilePath -> IO (Map.Map String Int)
wordFrequency path = do
  contents <- readFile path
  let ws = words (map toLower contents)
  return (foldr (\w acc -> Map.insertWith (+) w 1 acc) Map.empty ws)

-- | Copy a file, prepending a header line.
copyFile' :: FilePath -> FilePath -> String -> IO ()
copyFile' src dst header = do
  contents <- readFile src
  writeFile dst (header ++ "\n" ++ contents)

-- | Echo lines back with line numbers (reads from a string for testability).
interactiveEcho :: String -> String
interactiveEcho input =
  unlines (zipWith (\n l -> show n ++ ": " ++ l) [1..] (lines input))

-- | Run IO examples against the sandbox fixture.
runExamples :: IO ()
runExamples = do
  putStrLn "=== Monads.IOMonad ==="
  n <- countLines sandboxPath
  putStrLn ("Lines in sample.txt: " ++ show n)
  freq <- wordFrequency sandboxPath
  putStrLn "Top word counts:"
  mapM_ (\(w, c) -> putStrLn ("  " ++ w ++ ": " ++ show c))
        (take 5 (Map.toDescList freq))
  let demo = "first\nsecond\nthird\n"
  putStr (interactiveEcho demo)
