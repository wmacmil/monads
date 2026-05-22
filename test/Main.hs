module Main (main) where

import Test.Tasty

import qualified Monads.MaybeSpec
import qualified Monads.EitherSpec
import qualified Monads.ListSpec
import qualified Monads.ReaderSpec
import qualified Monads.WriterSpec
import qualified Monads.StateSpec
import qualified Monads.IOMonadSpec
import qualified Monads.ContSpec
import qualified Monads.STSpec
import qualified Monads.FreeSpec
import qualified Comonads.IdentitySpec
import qualified Comonads.EnvSpec
import qualified Comonads.StoreSpec
import qualified Comonads.TracedSpec
import qualified Comonads.StreamSpec
import qualified Comonads.ListZipperSpec
import qualified Comonads.CofreeRoseSpec
import qualified Comonads.GameOfLifeSpec
import qualified Comonads.Rule110Spec
import qualified Comonads.CoiterSpec

main :: IO ()
main = defaultMain $ testGroup "monads-playground"
  [ testGroup "Monads"
      [ Monads.MaybeSpec.tests
      , Monads.EitherSpec.tests
      , Monads.ListSpec.tests
      , Monads.ReaderSpec.tests
      , Monads.WriterSpec.tests
      , Monads.StateSpec.tests
      , Monads.IOMonadSpec.tests
      , Monads.ContSpec.tests
      , Monads.STSpec.tests
      , Monads.FreeSpec.tests
      ]
  , testGroup "Comonads"
      [ Comonads.IdentitySpec.tests
      , Comonads.EnvSpec.tests
      , Comonads.StoreSpec.tests
      , Comonads.TracedSpec.tests
      , Comonads.StreamSpec.tests
      , Comonads.ListZipperSpec.tests
      , Comonads.CofreeRoseSpec.tests
      , Comonads.GameOfLifeSpec.tests
      , Comonads.Rule110Spec.tests
      , Comonads.CoiterSpec.tests
      ]
  ]
