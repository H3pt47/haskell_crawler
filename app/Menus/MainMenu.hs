module Menus.MainMenu
    ( mainMenu
    ) where

--import SaveLoadSystem
import Control.Monad.State
import Core.Game
import Core.Menu
import Generator.NewGame

mainMenu :: Menu
mainMenu = Menu
    { title = "Main Menu"
    , description = "MainMenu"
    , menuType = Option
    , onConfirmAction = Nothing
    , parentInputReceiver = Nothing
    , optionPoints =
        [ MenuPoint
            { text = "Continue"
            , needsConfirmation = False
            , action = Just continue
            , settingsType = Nothing}
        , MenuPoint
            { text = "NewGame"
            , needsConfirmation = False
            , action = Just newGame
            , settingsType = Nothing}
        , MenuPoint
            { text = "Load Game"
            , needsConfirmation = False
            , action = Just loadGame
            , settingsType = Nothing}
        , MenuPoint
            { text = "settings"
            , needsConfirmation = False
            , action = Just settings
            , settingsType = Nothing}
        , MenuPoint
            { text = "quitGame"
            , needsConfirmation = True
            , action = Just quitGame
            , settingsType = Nothing}
    ]}

continue :: Game ()
continue = do
    liftIO (putStrLn "Continuing")

newGame :: Game ()
newGame = do
    liftIO (putStrLn "Creating New Game")
    sessActSuc <- setActiveSession testSession
    case sessActSuc of
        True -> liftIO (putStrLn "Successful")
        _ -> liftIO (putStrLn "Failed")


loadGame :: Game ()
loadGame = do
    liftIO (putStrLn "loadGame")

settings :: Game ()
settings = do
    liftIO (putStrLn "settings")

quitGame :: Game ()
quitGame = do
    modify $ \gs -> gs {exit = True}