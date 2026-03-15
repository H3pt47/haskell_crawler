module Lib.Action
    ( Action(..)
    , DamageType(..)
    , ElementalDamageType(..)
    , KineticDamageType(..)
    , 
    ) where

data KineticDamageType
    = All
    | Blunt
    | Slash
    | Pierce
    | Choke


data ElementalDamageType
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


data DamageType
    = All
    | Kinetic KineticAttackType
    | Elemental ElementalAttackType

data Range = Range Int

data Attack = Attack
    { damageType :: DamageType
    , minRange :: Range
    , maxRange :: Range
    , isAoe :: Bool
    }

data Action
    = Attack [DamageType]
    | BeingAttacked [DamageType]
    | Equip
    | Unequip
    | Use
    | Throw
    | Destroy
    | Detection

-- who, with what, what action, against whom
--performAction :: Entity -> Maybe Entity -> Action -> Maybe Entity -> (Entity, Maybe Entity, Maybe Entity)
--performAction user item action enemy = (user, item, enemy)