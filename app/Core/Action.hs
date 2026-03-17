module Core.Action
    ( Action(..)
    , DamageType(..)
    , ElementalDamageType(..)
    , KineticDamageType(..)
    , 
    ) where

import Core.Entity

data DamageType
    = All
    | Cold
    | Heat
    | Holy
    | Demonic
    | Abyss
    | Serene
    | Poison
    | Venom
    | Radioactive
    | Blunt
    | Slash
    | Pierce
    | Choke
    deriving (Show)

data Range = Range Int

data Attack = Attack
    { damageType :: DamageType
    , minRange :: Range
    , maxRange :: Range
    , isAoe :: Bool
    } deriving (Show)

data ActionArgument
    = String String
    | Int Int
    | Float Float
    | EntityId EntityId
    deriving (Show)

data ActionId = ActionId Int deriving (Show)



-- who, with what, what action, against whom
--performAction :: Entity -> Maybe Entity -> Action -> Maybe Entity -> (Entity, Maybe Entity, Maybe Entity)
--performAction user item action enemy = (user, item, enemy)