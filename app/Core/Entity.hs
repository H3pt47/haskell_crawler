module Core.Entity
    ( Time(..)
    , Chance(..)
    , StatType(..)
    , Stat(..)
    , Modifier(..)
    , Location(..)
    , Level(..)
    , Rarity(..)
    , Weight(..)
    , Requirement(..)
    , Resistance(..)
    , Target(..)
    , EffectType(..)
    , Effect(..)
    , TemporalEffect(..)
    , ApplyEffect(..)
    , EntityType(..)
    , Entity(..)
    , World(..)
    ) where

import Core.Action

type Time = Integer
type Chance = Float
data BaseStatType
    = STR
    | CON
    | INT
    | DEX
    | WIS
    | CHA
data Stat
    = Stat StatType Float
    | Resistance Action Float Modifier
    | Advantage Action Float Modifier
data Modifier = Flat | Bonus | Mult
data Location
    = OnGround (Int, Int, Int) 
    | InInventory EntityId
    | Equiped EntityId
data Level = Level Int
data Rarity = Common | Uncommon | Rare | Epic | Legendary | Mythical | TheOne
data Weight = Weight
    { self :: Float
    , carrying :: Float
    } deriving (Show)
data Requirement
    = Level Level
    | Stat [Stat]
    | ActiveEffect Effect
    | HasTag Tag

data Target = Self | Enemy | HeldItem | Area

data EffectType
    = givesStat [Stat]
    | Rarity Rarity
    | Level Level
    | Requires Action Requirement
    -- | Curse CurseType
    -- | Blessing BlessingType
    | Resistance Resistance
    | OnAction Action [ApplyEffect]
    | HasAction Action

data Effect = Effect
    { effectName :: String
    , effectDescription :: String
    , effectType :: [EffectType]}

data TemporalEffect = TemporalEffect
    { timeRemaining :: Time
    , effect :: Effect
    }

data ApplyEffect
    = Permanent Chance Effect Target
    | Temporal Chance TemporalEffect Target
    deriving (Show)

data Tag = Tag String deriving (Show)

data EntityType
    = Player
    | Item
    | NPC
    | Environment
    deriving (Show)

data EntityId = Integer deriving (Show)

data Entity = Entity
    { entityId :: EntityId
    , entityName :: String
    , entityType :: EntityType
    , baseStats :: [Stat]
    , dynamicStats :: [Stat]
    , effects :: [Effect]
    , temporalEffects :: [TemporalEffect]
    , location :: Location
    , isDead :: Bool
    , weight :: Weight
    , inventory :: [EntityId]
    , inInventory :: Maybe EntityId
    , tags :: [Tag]
    } deriving (Show)

