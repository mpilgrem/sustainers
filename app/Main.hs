{-# LANGUAGE LambdaCase #-}

module Main
  ( main
  ) where

import           Control.Monad ( forM_ )
import qualified Data.List as List
import qualified Data.Set as Set
import           Data.String ( IsString (..) )
import           Data.Text ( unpack )
import           Distribution.Hackage.Maintainers ( getAllMaintainers )
import           Distribution.Types.PackageName ( PackageName )
import           System.Environment ( getArgs )

main :: IO ()
main = do
  packages <- getArgs >>= \case
    [] -> fmap toPackage . lines <$> getContents
    args' -> pure $ fromString <$> args'
  usernames <- getAllMaintainers packages
  countMsg "packages" List.length packages
  countMsg "maintainers" Set.size usernames
  forM_ usernames $ \username -> putStr $ unpack username <> ", "
 where
  countMsg name counter items =
    putStrLn $ "The number of " <> name <> " is: " <> show (counter items)

toPackage :: String -> PackageName
toPackage =
    fromString
  . List.dropWhileEnd (`elem` chars)
  . List.dropWhileEnd (`notElem` chars)
 where
  chars = [' ', '-']
