module Core.Game
    ( Game
    , GameState(..)
    , Tile(..)
    , Floor(..)
    , World(..)
    , getWorld
    , setWorld
    , getEntityMap
    , setEntityMap
    , getEntityById
    , getNextEntityId
    , addNewEntity
    , Difficulty(..)
    , Seed(..)
    , SessionSettings(..)
    , Session(..)
    , getActiveSession
    , setActiveSession
    , Input(..)
    , InputReceiver(..)
    , getCurrentInputReceiver
    ) where

import Control.Monad.State
import Data.Map
import Core.Entity
import Core.Action

type Game a = StateT GameState IO a

data GameState = GameState
    { currentInputReceiver :: Maybe InputReceiver
    , inputBuffer :: String
    , activeSession :: Maybe Session
    , exit :: Bool
    }

data Tile
    = Wall
    | TileSpace [EntityId]
    deriving (Show)
data Floor = Floor
    { tiles :: [[Tile]]
    , modifier :: [String]
    } deriving (Show)

data World = World
    { floors :: [Floor]
    , entities :: Map EntityId Entity
    , nextEntityId :: EntityId
    , players :: [EntityId]
    , timeCounter :: Time
    } deriving (Show)

getWorld :: Game (Maybe World)
getWorld = do
    session <- getActiveSession
    case session of
        Just s -> case world s of
            Just w -> return $ Just w
            _ -> return Nothing
        _ -> return Nothing

setWorld :: World -> Game (Bool)
setWorld w = do
    session <- getActiveSession
    case session of
        Just s -> do
            setActiveSession s {world = Just w}
        _ -> do
            liftIO (putStrLn "Internal Error: Tried to set World parameter without active Session")
            return False

getEntityMap :: Game (Maybe (Map EntityId Entity))
getEntityMap = do
    world <- getWorld
    case world of
        Just w -> return $ Just (entities w)
        _ -> return Nothing

setEntityMap :: Map EntityId Entity -> Game (Bool)
setEntityMap m = do
    world <- getWorld
    case world of
        Just w -> do
            setWorld w {entities = m}
        _ -> do
            liftIO (putStrLn "Internal Error: Tried to set Entity Map without loaded World.")
            return False

getEntityById :: EntityId -> Game (Maybe Entity)
getEntityById id = do
    entityMap <- getEntityMap
    case entityMap of
        Just m -> do
            let memId = member id m
            if memId
                then return $ Just (m ! id)
                else return Nothing
        _ -> return Nothing

getNextEntityId :: Game (Maybe EntityId)
getNextEntityId = do
    world <- getWorld
    case world of
        Just w -> do
            let id = nextEntityId w
            let w_new = w {nextEntityId = (id + 1)}
            setWorldSuc <- setWorld w_new
            case setWorldSuc of
                True -> return $ Just id
                _ -> return Nothing
        _ -> return Nothing

addNewEntity :: Entity -> Game (Maybe EntityId)
addNewEntity e = do
    nextId <- getNextEntityId
    case nextId of
        Just id -> do
            entMap <- getEntityMap
            case entMap of
                Just m -> do
                    let e_new = e {entityId = id}
                    isEntSetSuc <- setEntityMap $ insert id e_new m
                    case isEntSetSuc of
                        True -> return $ Just id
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
    { sessionSettings :: SessionSettings
    , world :: Maybe World
    } deriving (Show)


getActiveSession :: Game (Maybe Session)
getActiveSession = gets activeSession

setActiveSession :: Session -> Game (Bool)
setActiveSession s = do
    modify $ \gs -> gs {activeSession = Just s}
    return True

data Input
    = Character Char
    | ESC
    deriving (Show)

data InputReceiver = InputReceiver
    { printIR :: Game ()
    , handleInput :: Input -> Game ()
    , activate :: Game ()
    , activateWithPrev :: Maybe InputReceiver -> Game ()
    }

getCurrentInputReceiver :: Game (Maybe InputReceiver)
getCurrentInputReceiver = gets currentInputReceiver

--setCurrentInputReceiver :: InputReceiver -> Game ()