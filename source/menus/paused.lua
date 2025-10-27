Paused = {}

Paused.options = {"Resume Game", "Options", "Main Menu"}
Paused.currentSelection = 1

function PausedKeyPressed(key)
    if key == "up" or key == "w" then
        Paused.currentSelection = Paused.currentSelection - 1
        if Paused.currentSelection < 1 then
            Paused.currentSelection = #Paused.options
        end
    elseif key == "down" or key == "s" then
        Paused.currentSelection = Paused.currentSelection + 1
        if Paused.currentSelection > #Paused.options then
            Paused.currentSelection = 1
        end
    elseif key == "return" or key == "space" or key == "e" or key == "z" then
        PausedSelect()
    elseif key == "backspace" or key == "lshift" or key == "escape" or key == "x" or key == "rshift" or key == "c" then
        PausedUnpause()
    end
end

function PausedSelect()
    if GameState == StatePaused then
        local choice = Paused.options[Paused.currentSelection]
        if choice == "Resume Game" then
            GameState = StateGameplay
        elseif choice == "Options" then
            GameState = StatePausedOptions
            print("options")
        elseif choice == "Main Menu" then
            GameState = StateMainMenu
            Paused.currentSelection = 1
            Map.currentLevel = 1
            if CurrentMusic == MusicSpeed and SpeedrunMode == false then
                MusicShift = true
            end
        end
    end
end

function PausedUnpause()
    GameState = StateGameplay
    Paused.currentSelection = 1
end

function PausedDraw()
    local cameraPosition = GetCameraPosition()
    local pausePosition = vector2.new(cameraPosition.x -ScreenWidth / 2, cameraPosition.y)

    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(AssetPauseMenu, pausePosition.x, pausePosition.y)
    local buttonSpacing = 25
    local buttonHeight = AssetButton:getHeight()

    for i, option in ipairs(Paused.options) do
        local buttonX = pausePosition.x + 180
        local buttonY = pausePosition.y + 350 + (i - 1) * (buttonHeight + buttonSpacing)

        if i == Paused.currentSelection then
            love.graphics.draw(AssetButtonActive, buttonX, buttonY)
        else
            love.graphics.draw(AssetButton, buttonX, buttonY)
        end

        local textWidth = love.graphics.getFont():getWidth(option)
        local textX =  buttonX + 140 - textWidth / 2
        local textY =  buttonY + (buttonHeight - love.graphics.getFont():getHeight()) / 2

        love.graphics.print(option, textX, textY)
    end
end

return Paused
