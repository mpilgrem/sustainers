{-# LANGUAGE OverloadedStrings #-}

module Distribution.Hackage.Maintainers
  ( getAllMaintainers
  , getMaintainers
  , maintainersFromJSON
  ) where

import           Control.Monad ( forM )
import qualified Data.Aeson.KeyMap as Aeson
import           Data.Aeson.Types ( FromJSON (..), Value (..) )
import           Data.Set ( Set )
import qualified Data.Set as Set
import           Data.Text ( Text )
import           Data.Vector ( Vector )
import qualified Data.Vector as Vector
import           Distribution.Types.PackageName ( PackageName, unPackageName )
import           Network.HTTP.Simple ( getResponseBody, httpJSON, parseRequest )

getAllMaintainers :: [PackageName] -> IO (Set Text)
getAllMaintainers packages = do
  results <- forM packages (fmap maintainersFromJSON . getMaintainers)
  pure $ Set.unions $ fmap (Set.fromList . Vector.toList) results

getMaintainers :: FromJSON a => PackageName -> IO a
getMaintainers package = do
  let url =  "https://hackage.haskell.org/package/"
          <> (unPackageName package)
          <> "/maintainers/"
  getResponseBody <$> (parseRequest url >>= httpJSON)

maintainersFromJSON :: Value -> Vector Text
maintainersFromJSON v
  | Object o <- v
  , Just members <- Aeson.lookup "members" o
  , Array l <- members
  = fmap memberToUsername l
  | otherwise = error "maintainersFromJSON: Unexpected format."

memberToUsername :: Value -> Text
memberToUsername v
  | Object o <- v
  , Just username <- Aeson.lookup "username" o
  , String t <- username
  = t
  | otherwise = error "memberToUsername: Unexpected format."
