-- | Comonads.GameOfLife
--
-- Conway's Game of Life implemented with the Store comonad.
-- This is the canonical demonstration that comonads capture
-- "context-dependent" computation elegantly.
--
-- The key insight: Store (Int,Int) Bool represents an infinite 2D boolean
-- grid, focused at a coordinate.  A single step of Life is:
--
--   step :: Store (Int,Int) Bool -> Bool
--   step grid = rule (extract grid) (liveNeighbours grid)
--
--   nextGen :: Store (Int,Int) Bool -> Store (Int,Int) Bool
--   nextGen = extend step
--
-- The comonad laws guarantee that extend step applies step coherently at
-- every cell simultaneously, producing the next generation.
--
-- Citation: Kmett, E. (2012). "Comonads are Objects".
--   http://comonad.com/reader/2011/monads-from-comonads/
--   Overton, D. (2014). Comonads in Haskell.
--   https://speakerdeck.com/dmoverton/comonads-in-haskell
module Comonads.GameOfLife
  ( Cell
  , Grid
  , makeGrid
  , fromPattern
  , liveNeighbours
  , step
  , nextGen
  , iterateLife
  , renderGrid
  , glider
  , blinker
  , runExamples
  ) where

import Control.Comonad.Store
import qualified Data.Set as Set

type Cell = (Int, Int)
type Grid = Store Cell Bool

-- | Build a grid from a Set of live cells.
makeGrid :: Set.Set Cell -> Cell -> Grid
makeGrid liveCells focus = store (`Set.member` liveCells) focus

-- | Build a grid from a list of live cell coordinates.
fromPattern :: [Cell] -> Grid
fromPattern cells = makeGrid (Set.fromList cells) (0, 0)

-- | Count live neighbours of the current focus.
liveNeighbours :: Grid -> Int
liveNeighbours g =
  let (r, c) = pos g
      offsets = [ (dr, dc) | dr <- [-1,0,1], dc <- [-1,0,1], (dr,dc) /= (0,0) ]
  in length [ () | (dr,dc) <- offsets, peek (r+dr, c+dc) g ]

-- | One cell's next state given the Game of Life rules.
step :: Grid -> Bool
step g =
  let alive = extract g
      n     = liveNeighbours g
  in if alive then n == 2 || n == 3
              else n == 3

-- | Advance the entire grid by one generation.
nextGen :: Grid -> Grid
nextGen = extend step

-- | Run n generations, returning all grids.
iterateLife :: Int -> Grid -> [Grid]
iterateLife n g = take (n+1) (iterate nextGen g)

-- | Render a bounding box of the grid as ASCII art.
renderGrid :: (Int, Int) -> (Int, Int) -> Grid -> String
renderGrid (r0, c0) (r1, c1) g =
  unlines [ [ if peek (r, c) g then '#' else '.'
            | c <- [c0..c1] ]
          | r <- [r0..r1] ]

-- | The classic glider pattern (5 live cells).
glider :: Grid
glider = fromPattern [(0,1),(1,2),(2,0),(2,1),(2,2)]

-- | A simple blinker (oscillator with period 2).
blinker :: Grid
blinker = fromPattern [(1,0),(1,1),(1,2)]

runExamples :: IO ()
runExamples = do
  putStrLn "=== Comonads.GameOfLife ==="
  putStrLn "Blinker generation 0:"
  putStr (renderGrid (0,0) (2,3) blinker)
  let b1 = nextGen blinker
  putStrLn "Blinker generation 1:"
  putStr (renderGrid (0,0) (2,3) b1)
  let b2 = nextGen b1
  putStrLn "Blinker generation 2 (same as 0):"
  putStr (renderGrid (0,0) (2,3) b2)
  putStrLn "Glider generation 0:"
  putStr (renderGrid (-1,-1) (3,4) glider)
  putStrLn "Glider generation 4:"
  putStr (renderGrid (-1,-1) (3,4) (iterateLife 4 glider !! 4))
