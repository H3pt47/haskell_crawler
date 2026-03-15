module Main (
    main
    ) where

import System.IO
import Lib.Core
import Lib.Menu
import MainMenu

createGameState :: GameState
createGameState = GameState {
    currentInputReceiver = mkReceiver createMainMenu
}

mainLoop :: GameState -> IO ()
mainLoop gs = do
    putStrLn ((runOutput (currentInputReceiver gs)) gs)
    c <- getChar
    case (runInput (currentInputReceiver gs)) gs c of
        UpdateState gs_new -> mainLoop gs_new
        UpdateStateWithMessage gs_new msg -> putStrLn msg >> mainLoop gs_new
        NoChange msg -> putStrLn msg >> mainLoop gs

main :: IO ()
main = do
    putStrLn "Hello"
    hSetBuffering stdin NoBuffering
    hSetEcho stdin False
    mainLoop createGameState
    --MainMenu.mainMenu