-- | Comonads.CofreeRose
--
-- The Cofree comonad over the list functor [] is a rose tree:
--
--   Cofree [] a  =  a  :<  [Cofree [] a]
--
-- This is a tree where every node carries an `a` label and has a list of
-- children.  It is a comonad where:
--   extract    : take the root label
--   duplicate  : annotate every subtree with itself (the "context is the subtree")
--   extend f   : replace every node's label with f applied to the subtree at that node
--
-- DENDROIDAL CONNECTION: Cofree [] is precisely the carrier of a free operad
-- on a set of operations.  In the dendroidal category Ω (Cisinski–Moerdijk),
-- objects are rooted trees; Cofree [] a enumerates the structured rooted trees
-- with leaf labels in a.
--
-- See: /experiments/idea-developer/dendrotope — the Dendrotope kernel uses
-- precisely this rose-tree structure as its "shape" type.
--
-- Citation: Uustalu, T. & Vene, V. (2008). Comonadic Notions of Computation.
--   https://cs.ioc.ee/~tarmo/papers/icalp08.pdf
--   Cisinski & Moerdijk (2011). Dendroidal Sets as Models for Homotopy Operads.
--   https://arxiv.org/abs/0902.1954
module Comonads.CofreeRose
  ( RoseTree
  , leaf
  , node
  , depth
  , size
  , paths
  , labelDepths
  , mapLabels
  , runExamples
  ) where

import Control.Comonad
import Control.Comonad.Cofree

-- ---------------------------------------------------------------------------
-- Control.Comonad.Cofree provides:
--
--   data Cofree f a = a :< f (Cofree f a)
--
--   instance (Functor f) => Comonad (Cofree f) where
--     extract   (a :< _)  = a
--     duplicate w@(_ :< t) = w :< fmap duplicate t
--     extend f  w         = f w :< fmap (extend f) (unwrap w)
-- ---------------------------------------------------------------------------

type RoseTree a = Cofree [] a

-- | A leaf node with no children.
leaf :: a -> RoseTree a
leaf x = x :< []

-- | An internal node with children.
node :: a -> [RoseTree a] -> RoseTree a
node x children = x :< children

-- | Depth of the tree (0 for a leaf).
depth :: RoseTree a -> Int
depth (_ :< [])       = 0
depth (_ :< children) = 1 + maximum (map depth children)

-- | Total number of nodes.
size :: RoseTree a -> Int
size (_ :< children) = 1 + sum (map size children)

-- | All root-to-leaf paths.
paths :: RoseTree a -> [[a]]
paths (x :< [])       = [[x]]
paths (x :< children) = map (x:) (concatMap paths children)

-- | Replace each label with (label, depth-of-node).
labelDepths :: RoseTree a -> RoseTree (a, Int)
labelDepths = extend (\t -> (extract t, depth t))

-- | Map a function over all labels (via Functor, not Comonad).
mapLabels :: (a -> b) -> RoseTree a -> RoseTree b
mapLabels = fmap

runExamples :: IO ()
runExamples = do
  putStrLn "=== Comonads.CofreeRose ==="
  let t = node 1
            [ node 2 [leaf 4, leaf 5]
            , node 3 [leaf 6]
            ]
  print (extract t)           -- 1
  print (depth t)             -- 2
  print (size t)              -- 6
  print (paths t)             -- [[1,2,4],[1,2,5],[1,3,6]]
  let t' = labelDepths t
  print (extract t')          -- (1, 2)
  -- Dendroidal note: this tree has the shape of a 2-level corolla.
  -- In Ω, it corresponds to the tree with root, two internal edges, three leaves.
  let counted = extend size t
  print (extract counted)     -- 6 (whole tree)
  print (map extract (unwrap counted))  -- [3, 2] (child subtree sizes)
