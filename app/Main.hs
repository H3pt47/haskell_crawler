module Main (
    main
    ) where

import System.IO
import Control.Monad.State
import Core.Game
import Menus.MainMenu
import Core.Menu

initialGameState :: GameState
initialGameState = GameState
    { currentInputReceiver = menuToInputReceiver mainMenu
    , inputBuffer = ""
    , activeSession = Nothing
    , exit = False}

mainLoop :: Game ()
mainLoop = do
    maybeIR <- getCurrentInputReceiver
    case maybeIR of
        Just ir -> do
            printIR ir
            c <- liftIO getChar
            (handleInput ir) (Character c)
        Nothing -> liftIO (putStrLn "No Active Input Receiver")
    shouldExit <- gets exit
    if shouldExit
        then liftIO (putStrLn "Now Exiting")
        else mainLoop

main :: IO ()
main = do
    putStrLn "Hello"
    hSetBuffering stdin NoBuffering
    hSetEcho stdin False

    _ <- execStateT mainLoop initialGameState
    putStrLn "GoodBye"