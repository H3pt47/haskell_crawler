module Core.Entity
    ( Time
    , Chance
    , BaseStatType(..)
    , Stat(..)
    , Modifier(..)
    , Location(..)
    , Level(..)
    , Rarity(..)
    , Weight(..)
    , Requirement(..)
    , Target(..)
    , EffectType(..)
    , Effect(..)
    , TemporalEffect(..)
    , ApplyEffect(..)
    , Tag(..)
    , EntityType(..)
    , EntityId(..)
    , Entity(..)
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
    deriving (Show)
data Stat
    = Stat BaseStatType Float
    | Resistance Action Float Modifier
    | Advantage Action Float Modifier
    deriving (Show)
data Modifier
    = Flat
    | Bonus
    | Mult
    deriving (Show)
data Location
    = OnTile (Int, Int, Int) 
    | InInventory EntityId
    | Equiped EntityId
    deriving (Show)
data Level = Level Int deriving (Show)
data Rarity
    = Common
    | Uncommon
    | Rare
    | Epic
    | Legendary
    | Mythical
    | TheOne
    deriving (Show)
data Weight = Weight
    { self :: Float
    , carrying :: Float
    } deriving (Show)
data Requirement
    = LevelReq Level
    | StatReq [Stat]
    | ActiveEffect Effect
    | HasTag Tag
    deriving (Show)

data Target
    = Self
    | Enemy
    | HeldItem
    | Area
    deriving (Show)

data EffectType
    = StatAlt [Stat]
    | Rarity Rarity
    -- | Level Level
    | Requires Action Requirement
    -- | Curse CurseType
    -- | Blessing BlessingType
    | OnAction Action [ApplyEffect]
    | HasAction Action
    deriving (Show)

data Effect = Effect
    { effectName :: String
    , effectDescription :: String
    , effectType :: [EffectType]
    } deriving (Show)

data TemporalEffect = TemporalEffect
    { timeRemaining :: Time
    , effect :: Effect
    } deriving (Show)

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

type EntityId = Integer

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

