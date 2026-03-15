module Generator.NewGame
    () where

data NewGame = NewGame
    { difficulty :: Int
    , world :: World
    }

data Game = Game
    { world :: World}

data World = World
    { entities :: Map EntityId Entity
    , players :: [EntityId]
    , }

data Seed = Seed Integer

generateWorld :: Seed -> Difficulty -> World