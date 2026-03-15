module Menus.MainMenu (
    createMainMenu,
    ) where

--import SaveLoadSystem
import Lib.Core
import Lib.Menu

createNewGame :: GameState -> GameState
createNewGame gs = gs {}

loadGame :: GameState -> GameState
loadGame gs = gs

openSettings :: GameState -> GameState
openSettings gs = gs

quitGame :: GameState -> GameState
quitGame gs = gs

createMainMenu :: OptionMenu
createMainMenu = OptionMenu {
    om_baseMenu = BaseMenu {
        title = "Main Menu",
        description = "Main Menu description",
        parentMenu = Nothing
    },
    om_optionPrefix = "",
    om_options = [
        MenuOption {
            mo_text = "New Game",
            mo_action = createNewGame,
            mo_needsConfirmation = False
        },
        MenuOption {
            mo_text = "Load Game",
            mo_action = createNewGame,
            mo_needsConfirmation = False
        },
        MenuOption {
            mo_text = "Open Settings",
            mo_action = openSettings,
            mo_needsConfirmation = False
        },
        MenuOption {
            mo_text = "Quit Game",
            mo_action = quitGame,
            mo_needsConfirmation = True
        }
    ]
}

newGameMenu :: Menu -> OptionMenu
newGameMenu parent = OptionMenu {
    om_baseMenu = BaseMenu {
        title = "Difficulty",
        description = "Select your difficulty for the new game.",
        parentMenu = parent
    },
    om_optionPrefix = "",
    om_options = [
        MenuOption {
            mo_text = "New Game",
            mo_action = createNewGame,
            mo_needsConfirmation = False
        },
    ]
}