module Menus.Menu (
    BaseMenu(..)
    ,ConfirmationMenu(..)
    ,MenuOption(..)
    ,OptionMenu(..)
    ,Menu(..)
    ) where

import Data.List (intercalate)
import Text.Read (readMaybe)
import Data.Colour
import Lib.Core

data BaseMenu = BaseMenu {
    title :: String,
    description :: String,
    parentMenu :: Maybe Menu
    }

data ConfirmationMenu = ConfirmationMenu {
    cm_baseMenu :: BaseMenu,
    cm_action :: GameState -> GameState
    }

data MenuOption = MenuOption {
    mo_text :: String,
    mo_action :: GameState -> GameState,
    mo_needsConfirmation :: Bool
    }

data OptionMenu = OptionMenu {
    om_baseMenu :: BaseMenu,
    om_optionPrefix :: String,
    om_options :: [MenuOption]
    }

data SettingType
    = FloatInRange Float Float
    | IntInRange Int Int
    | Color Colour Double
    | Path String

data Setting = Setting
    { settingType :: SettingType
    , s_action :: GameState -> GameState
    , s_needsConfirmation :: Bool
    }

data SettingsMenu = SettingsMenu
    { sm_baseMenu :: BaseMenu
    , sm_optionPrefix :: String
    , sm_settings :: [GameState -> Setting]}

data Menu
    = BaseMenu' BaseMenu
    | ConfirmationMenu' ConfirmationMenu
    | OptionMenu' OptionMenu

instance InputHandler BaseMenu where
    getOutput gs menu = title menu
    --handleInput :: GameState -> BaseMenu -> Char -> InputResult
    handleInput gs menu c = NoChange "Base Menu Input Case"
    --handleEscape :: GameState -> BaseMenu -> InputResult
    handleEscape gs menu = 
        case parentMenu menu of
            Just parent -> UpdateState $ gs { currentInputReceiver = mkReceiver parent }
            Nothing -> NoChange "PauseMenu" --openPauseMenu 

instance InputHandler ConfirmationMenu where
    getOutput gs menu = title (cm_baseMenu menu)
    --handleInput :: GameState -> ConfirmationMenu -> Char -> InputResult
    handleInput gs menu 'y' = UpdateState $ cm_action menu gs
    handleInput gs menu 'n' = handleEscape gs menu
    handleInput gs menu c = NoChange "Invalid input."

    --handleEscape :: GameState -> ConfirmationMenu -> InputResult
    handleEscape gs menu = handleEscape gs (cm_baseMenu menu)

instance InputHandler OptionMenu where
    getOutput gs menu = (title (om_baseMenu menu)) ++ "\n" ++ (intercalate "\n" $ zipWith formatOption [0..] (om_options menu))
      where
        formatOption i opt = om_optionPrefix menu <> show i <> ". " <> mo_text opt
    --handleInput :: GameState -> OptionMenu -> Char -> InputResult
    handleInput gs menu c = 
        case readMaybe [c] :: Maybe Int of
            Nothing -> NoChange ("Please enter a valid number.\n")
            Just i
                | i >= 0 && i < length (om_options menu) ->
                    let chosenOption = om_options menu !! i in
                    if mo_needsConfirmation chosenOption
                        -- Create ConfirmationMenu for the option
                        then UpdateState gs {
                            currentInputReceiver = mkReceiver ConfirmationMenu {
                                cm_baseMenu = BaseMenu {
                                    title = "Please confirm your action: " ++ (mo_text chosenOption),
                                    description = "Whatever",
                                    parentMenu = Just (OptionMenu' menu)
                                },
                                cm_action = mo_action chosenOption
                            }
                        }
                        -- Just apply the action without confirmation
                        else UpdateState $ (mo_action chosenOption) gs
                | otherwise ->
                    NoChange ("Number out of range.\n")
    --handleEscape :: GameState -> OptionMenu -> InputResult
    handleEscape gs menu = handleEscape gs (om_baseMenu menu)

instance InputHandler Menu where
    getOutput gs (BaseMenu' b) = getOutput gs b
    getOutput gs (OptionMenu' o) = getOutput gs o
    getOutput gs (ConfirmationMenu' c) = getOutput gs c

    handleInput gs (BaseMenu' b) c = handleInput gs b c
    handleInput gs (OptionMenu' o) c = handleInput gs o c
    handleInput gs (ConfirmationMenu' con) c = handleInput gs con c

    handleEscape gs (BaseMenu' b) = handleEscape gs b
    handleEscape gs (OptionMenu' o) = handleEscape gs o
    handleEscape gs (ConfirmationMenu' c) = handleEscape gs c