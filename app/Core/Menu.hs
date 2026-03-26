module Core.Menu
    ( MenuSettingsType(..)
    , MenuPoint(..)
    , MenuType(..)
    , Menu(..)
    , createConfMenuFromPoint
    , printMenu
    , handleConfirmationInput
    , menuHandleInput
    , menuActivate
    , menuActivateWithPrev
    , menuToInputReceiver
    ) where

import Data.List (intercalate)
import Text.Read
import Control.Monad.State
import Core.Game

data MenuSettingsType
    = IntSlider Int Int
    | FloatSlider Float Float
    -- | Color Colour Double
    | Path String

data MenuPoint = MenuPoint
    { text :: String
    , needsConfirmation :: Bool
    --, opensMenu :: Maybe Menu
    , action :: Maybe (Game ())
    , settingsType :: Maybe MenuSettingsType
    }

data MenuType
    = Option
    | Confirmation
    | Setting

data Menu = Menu
    { title :: String
    , description :: String
    , menuType :: MenuType
    , onConfirmAction :: Maybe (Game ())
    , parentInputReceiver :: Maybe InputReceiver
    --, isQuickSelectMenu :: Bool
    , optionPoints :: [MenuPoint]
    }

createConfMenuFromPoint :: MenuPoint -> Menu
createConfMenuFromPoint p = Menu
    { title = "Please confirm the action " ++ text p ++ " [y/n]"
    , description = ""
    , menuType = Confirmation
    , onConfirmAction = action p
    , optionPoints = []
}

printMenu :: Menu -> String
printMenu menu =
    let output = title menu in
    case menuType menu of
        Confirmation -> output
        _ -> output ++ "\n" ++ (intercalate "\n" $ zipWith formatOption [0..] (optionPoints menu))
          where
            formatOption i opt = show i <> ". " <> text opt

handleConfirmationInput :: Menu -> Char -> Game ()
handleConfirmationInput m 'y' = case onConfirmAction m of
    Just a -> a
    _ -> liftIO (putStrLn "Error: No Action for Confirmation Menu?")
handleConfirmationInput m 'n' = case parentInputReceiver m of
    Just i -> activate i
    Nothing -> liftIO (putStrLn "Internal Error: No parent InputReceiver for Confirmation Menu")
handleConfirmationInput _ _ = liftIO (putStrLn "Wrong Input!")

menuHandleInput :: Menu -> Input -> Game ()
menuHandleInput menu input = case input of
    ESC -> modify $ \gs -> gs {currentInputReceiver = (parentInputReceiver menu)}
    Character c -> case menuType menu of
        Confirmation -> handleConfirmationInput menu c
        _ -> case readMaybe [c] :: Maybe Int of
            Nothing -> liftIO (putStrLn "Please enter a valid number.")
            Just i
                | i >= 0 && i < length (optionPoints menu) ->
                    let chosenOption = (optionPoints menu) !! i in
                    if needsConfirmation chosenOption
                        then menuActivateWithPrev (createConfMenuFromPoint chosenOption) (menuToInputReceiver menu)
                        else case action chosenOption of
                            Nothing -> liftIO (putStrLn "Selected an option with no action?")
                            Just a -> a
                | otherwise ->
                    liftIO (putStrLn "Number out of range.")

menuActivate :: Menu -> Game ()
menuActivate menu = modify $ \gs -> gs {currentInputReceiver = menuToInputReceiver menu}

menuActivateWithPrev :: Menu -> Maybe InputReceiver -> Game ()
menuActivateWithPrev menu prev =
    modify $ \gs -> gs {
        currentInputReceiver = 
            menuToInputReceiver (menu {parentInputReceiver = prev})
    }

menuToInputReceiver :: Menu -> Maybe InputReceiver
menuToInputReceiver menu = Just InputReceiver
    { printIR = liftIO (putStrLn $ printMenu menu)
    , handleInput = \input -> menuHandleInput menu input
    , activate = menuActivate menu
    , activateWithPrev = \prev -> menuActivateWithPrev menu prev
    }