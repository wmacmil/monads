-- | Comonads.Env
--
-- The Env comonad (Environment comonad, or Co-Reader) pairs a value with
-- an environment:
--
--   Env e a  ≅  (e, a)
--
-- It is the categorical dual of the Writer monad: where Writer accumulates
-- output alongside a value, Env carries input context alongside a value.
--
-- Operations:
--   extract    : (e, a) → a          (forget the environment)
--   ask        : (e, a) → e          (read the environment)
--   local f    : (e, a) → (e', a)    (transform the environment)
--
-- Category theory: Env e is the comonad arising from the product adjunction
--   (- × e) ⊣ (e → -)
-- which is the same adjunction that yields the Reader monad!
-- The monad and comonad from the same adjunction are "mates".
--
-- Connection: Env e ≅ (e,) functor.  The extension (extend f) applies f to
-- every possible (e', a) pair — but since the environment is fixed, extend
-- simply re-runs f with the same environment: extend f (e, a) = (e, f (e,a)).
--
-- Citation: Uustalu, T. & Vene, V. (2005). The Essence of Dataflow Programming.
--   https://cs.ioc.ee/~tarmo/papers/aplas05.pdf
module Comonads.Env
  ( Config(..)
  , configuredLength
  , addPrefix
  , transformEnv
  , runExamples
  ) where

import Control.Comonad.Env

-- ---------------------------------------------------------------------------
-- Control.Comonad.Env provides:
--
--   newtype EnvT e w a = EnvT (e, w a)
--   type    Env  e a   = EnvT e Identity a
--
--   env    :: e -> a -> Env e a        -- construct
--   runEnv :: Env e a -> (e, a)        -- deconstruct
--   ask    :: ComonadEnv e w => w a -> e   -- read environment
--   asks   :: ComonadEnv e w => (e -> a) -> w a -> a
--   local  :: ComonadEnv e w => (e -> e) -> w a -> w a
-- ---------------------------------------------------------------------------

data Config = Config
  { cfgPrefix  :: String
  , cfgMaxLen  :: Int
  } deriving (Show, Eq)

-- | Truncate the value to the configured max length.
configuredLength :: Env Config String -> String
configuredLength w =
  let cfg = ask w
      s   = extract w
  in take (cfgMaxLen cfg) s

-- | Prepend the configured prefix to the value.
addPrefix :: Env Config String -> String
addPrefix w = cfgPrefix (ask w) ++ extract w

-- | Run the same value under a different environment using local.
transformEnv :: Env Config String -> Env Config String
transformEnv = local (\cfg -> cfg { cfgMaxLen = 3 })

runExamples :: IO ()
runExamples = do
  putStrLn "=== Comonads.Env ==="
  let cfg = Config { cfgPrefix = "[LOG] ", cfgMaxLen = 5 }
      w   = env cfg "hello world"
  -- extract: get the value
  putStrLn (extract w)                       -- "hello world"
  -- ask: get the environment
  print (ask w)                              -- Config {cfgPrefix = "[LOG] ", cfgMaxLen = 5}
  -- extend configuredLength
  putStrLn (extract (extend configuredLength w))   -- "hello"
  -- extend addPrefix
  putStrLn (extract (extend addPrefix w))    -- "[LOG] hello world"
  -- local: change environment
  let w' = transformEnv w
  putStrLn (extract (extend configuredLength w'))  -- "hel"
