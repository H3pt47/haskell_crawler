{-# LANGUAGE ExistentialQuantification #-}
module Lib.Core
    ( GameState(..)
    , InputResult(..)
    , InputHandler(..)
    , InputReceiver(..)
    , mkReceiver
    ) where

import Control.Monad.State

type Game a = StateT GameState IO a

data GameState = GameState
    { currentInputReceiver :: InputReceiver
    , newGameCreation :: NewGame
    , activeGame :: Game
    }

data InputResult
    = UpdateState GameState
    | UpdateStateWithMessage GameState String
    | NoChange String

class InputHandler a where
    getOutput :: GameState -> a -> String
    handleInput :: GameState -> a -> Char -> InputResult
    handleEscape :: GameState -> a -> InputResult

-- data InputReceiver = forall a. InputHandler a => InputReceiver a

data InputReceiver = InputReceiver
    { runOutput :: GameState -> String
    , runInput  :: GameState -> Char -> InputResult
    , runEscape :: GameState -> InputResult
    }

mkReceiver :: InputHandler a => a -> InputReceiver
mkReceiver a = InputReceiver
    { runOutput = \gs   -> getOutput gs a
    , runInput  = \gs c -> handleInput gs a c
    , runEscape = \gs   -> handleEscape gs a
    }

