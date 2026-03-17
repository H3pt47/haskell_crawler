module Core.Game
    ( Game(..)
    , GameState(..)
    , Tile(..)
    , Floor(..)
    , World(..)
    , Difficulty(..)
    , Seed(..)
    , SessionSettings(..)
    , Session(..)
    , Input(..)
    , InputReceiver(..)
    , Action(..)
    ) where

import Control.Monad.State
import Core.Entity
import Core.Action

type Game a = StateT GameState IO a

data GameState = GameState
    { currentInputReceiver :: Maybe InputReceiver
    , inputBuffer :: String
    , activeSession :: Maybe Session
    } deriving (Show)

data Tile
    = Wall
    | [EntityId]
    deriving (Show)
data Floor = [[Tile]] deriving (Show)

data World = World
    { floors :: [Floor]
    , entities :: Map EntityId Entity
    , nextEntityId :: EntityId
    , players :: [EntityId]
    , timeCounter :: Time
    } deriving (Show)

getWorld :: Game (Maybe World)
getWorld = case getActiveSession of
    Just s -> case world s of
        Just w -> return Just w
        _ -> return Nothing
    _ -> return Nothing

setWorld :: World -> Game (Bool)
setWorld w = case getActiveSession of
    Just s -> do
        return setActiveSession s {world = w}
    _ -> do
        putStrLn "Internal Error: Tried to set World parameter without active Session"
        return False

getEntityMap :: Game (Maybe Map EntityId Entity)
getEntityMap = case getWorld of
    Just w -> return $ Just (entities w)
    _ -> Nothing

setEntityMap :: Map EntityId Entity -> Game (Bool)
setEntityMap m = case getWorld of
    Just w -> do
        return setWorld w {entities = m}
    _ -> do
        putStrLn "Internal Error: Tried to set Entity Map without loaded World."
        return False

getEntityById :: EntityId -> Game (Maybe Entity)
getEntityById id = case getEntityMap of
    Just m -> do
        if member id m
            then return $ Just (m ! id)
            else return Nothing
    _ -> return Nothing

getNextEntityId :: Game (Maybe EntityId)
getNextEntityId = case getWorld of
    Just w -> do
        (EntityId id) <- nextEntityId w
        w_new <- w {nextEntityId = (EntityId id + 1)}
        case setWorld w_new of
            True -> return Just (EntityId id)
            _ -> return Nothing
    _ -> return Nothing

addNewEntity :: Entity -> Game (Maybe EntityId)
addNewEntity e = case getNextEntityId of
    Just id -> case getEntityMap of
        Just m -> do
            e_new <- e {entityId = id}
            case (setEntityMap $ insert id e_new m) of
                True -> return Just id
                _ -> return Nothing
        _ -> return Nothing
    _ -> return Nothing




data Difficulty = Difficulty Int deriving (Show)
data Seed = Seed Integer deriving (Show)

data SessionSettings = SessionSettings
    { difficulty :: Difficulty
    , seed :: Seed
    } deriving (Show)

data Session = Session
    { sessionSettings :: sessionSettings
    , world :: Maybe World
    } deriving (Show)


getActiveSession :: Game (Maybe Session)
getActiveSession = gets activeSession

setActiveSession :: Session -> Game (Bool)
setActiveSession s = do
    modify $ \gs -> gs {activeSession = s}
    return True

data Input
    = Char Char
    | ESC
    deriving (Show)

data InputReceiver = InputReceiver
    { print :: Game ()
    , handleInput :: Input -> Game ()
    , activate :: Game ()
    , activateWithPrev :: InputReceiver -> Game ()
    } deriving (Show)

getCurrentInputReceiver :: Game (Maybe InputReceiver)
getCurrentInputReceiver = gets currentInputReceiver

--setCurrentInputReceiver :: InputReceiver -> Game ()

-- Actions
data Action = [ActionArgument] -> Game ()    