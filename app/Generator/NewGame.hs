module Generator.NewGame
    ( testPlayer
    , testFloor
    , testWorld
    , testSession
    ) where

import Core.Game
import Data.Map
import Core.Entity

testPlayer :: Entity
testPlayer = Entity
    { entityId = 0
    , entityName = "TestPlayer"
    , entityType = Player
    , baseStats = []
    , dynamicStats = []
    , effects = []
    , temporalEffects = []
    , location = OnTile (0, 0, 0)
    , isDead = False
    , weight = Weight
        { self = 1.0
        , carrying = 0.0}
    , inventory = []
    , inInventory = Nothing
    , tags = []}

testFloor :: Floor
testFloor = Floor
    { tiles = [
        (TileSpace [0]) : Wall : (TileSpace []) : Wall : (TileSpace []) : []
    ]
    , modifier = []}

testWorld :: World
testWorld = World
    { floors = [testFloor]
    , entities = singleton 0 testPlayer
    , nextEntityId = 1
    , players = [0]
    , timeCounter = 0}

testSession :: Session
testSession = Session
    { sessionSettings = SessionSettings
        { difficulty = Difficulty 1
        , seed = Seed 123
        }
    , world = Just testWorld
    }

-- generateWorld :: Seed -> Difficulty -> World
-- generateWorld s d = TestWorld

-- generateDungeon :: Seed -> Difficulty -> [Floor]
-- generateDungeon s d = 