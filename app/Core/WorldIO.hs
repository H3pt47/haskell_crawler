module Core.WorldIO
    () where

import Core.Entity
import Core.Game

data PlayerController = PlayerController
    { player :: Entity
    } deriving (Show)

printPlayerController :: PlayerController -> String
printPlayerController pc = 

playerControllerToInputReceiver :: PlayerController -> Maybe InputReceiver
playerControllerToInputReceiver pc = Just InputReceiver
    { printIR}