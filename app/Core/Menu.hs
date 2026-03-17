module Core.Menu
    ( 
    ) where

import Data.Colour
import Data.List (intercalate)
import Core.Game

data MenuSettingsType
    = IntSlider Int Int
    | FloatSlider Float Float
    | Color Colour Double
    | Path String

data MenuPoint = MenuPoint
    { text :: String
    , needsConfirmation :: Bool
    , opensMenu :: Maybe Menu
    , action :: Maybe (Game ())
    , settingsType :: Maybe MenuSettingsType
    } deriving (Show)

data Menu = Menu
    { title :: String
    , description :: String
    , isConfirmationMenu :: Bool
    , onConfirmAction :: Maybe (Game ())
    , parentInputReceiver :: Maybe InputReceiver
    --, isQuickSelectMenu :: Bool
    , optionPoints :: [MenuPoint]
    , isSettingsMenu :: Bool
    } deriving (Show)

printMenu :: Menu -> String
printMenu menu =
    let output = title menu
    if (isConfirmationMenu menu)
        then output
        else output ++ "\n" ++ (intercalate "\n" $ zipWith formatOption [0..] (optionPoints menu))
          where
            formatOption i opt = show i <> ". " <> text opt

handleConfirmationInput :: Menu -> Char -> Game ()
handleConfirmationInput m "y" = onConfirmAction m
handleConfirmationInput m "n" = case parentInputReceiver of
    Just i -> activate i
    Nothing -> putStrLn "Internal Error: No parent InputReceiver for Confirmation Menu"
handleConfirmationInput _ _ = putStrLn "Wrong Input!"

handleInput :: Menu -> Input -> Game ()
handleInput menu input = case input of
    ESC -> modify $ \gs -> gs {currentInputReceiver = (parentInputReceiver menu)}
    Char c -> if (isConfirmationMenu menu)
        then handleConfirmationInput menu c
        else 

activate :: Menu -> Game ()
activate menu = modify $ \gs -> gs {currentInputReceiver = menu}

activateWithPrev :: Menu -> InputReceiver -> Game ()
activateWithPev menu prev = modify $ \gs -> gs {currentInputReceiver = menu {parentInputReceiver = prev}}

menuToInputReceiver :: Menu -> InputReceiver
menuToInputReceiver menu = InputReceiver
    { print = putStrLn $ printMenu menu
    , handleInput = \input -> handleInput menu input
    , activate = activate menu
    , activateWithPrev = \prev -> activateWithPev menu prev 
    }