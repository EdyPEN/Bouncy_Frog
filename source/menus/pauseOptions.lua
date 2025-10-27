PauseOptions = {}

PauseOptions.options = {"Volume", "Timer", "Back"}
PauseOptions.currentSelection = 1

function PauseOptionsKeyPressed(key)
    if key == "up" or key == "w" then
        PauseOptions.currentSelection = PauseOptions.currentSelection - 1
        if PauseOptions.currentSelection < 1 then
            PauseOptions.currentSelection = #PauseOptions.options
        end
    elseif key == "down" or key == "s" then
        PauseOptions.currentSelection = PauseOptions.currentSelection + 1
        if PauseOptions.currentSelection > #PauseOptions.options then
            PauseOptions.currentSelection = 1
        end
    elseif (key == "left" or key == "a") and PauseOptions.currentSelection == 1 then
        VolumeChange("down")
    elseif (key == "right" or key == "d") and PauseOptions.currentSelection == 1 then
        VolumeChange("up")
    elseif key == "return" or key == "space" or key == "e" or key == "z" then
        PauseOptionsSelect()
    elseif key == "backspace" or key == "lshift" or key == "x" or key == "rshift" then
        PauseOptionsBack()
    elseif  key == "c" or key == "escape" then
        PauseOptionsBack()
        PausedUnpause()
    end
end

function VolumeChange(direction)
    if direction == "up" then
        Volume = math.min(Volume + 0.2, 1)
    end
    if direction == "down" then
        Volume = math.max(Volume - 0.2, 0)
    end
end

function PauseOptionsSelect()
    local choice = PauseOptions.options[PauseOptions.currentSelection]
    if choice == "Volume" then
        if Volume > 0 then
            Volume = 0
        else
            Volume = 1
        end
    elseif choice == "Timer" then
        SpeedrunMode = not SpeedrunMode
        if Map.currentLevel ~= 0 then
            MusicShift = true
        end
    elseif choice == "Back" then
        PauseOptionsBack()
    end
end

function PauseOptionsBack()
    GameState = StatePaused
    PauseOptions.currentSelection = 1
end

function PauseOptionsDraw()
    local cameraPosition = GetCameraPosition()
    local pausePosition = vector2.new(cameraPosition.x -ScreenWidth / 2, cameraPosition.y)

    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(AssetPauseMenu, pausePosition.x, pausePosition.y)
    local buttonSpacing = 25
    local buttonHeight = AssetButton:getHeight()

    for i, option in ipairs(PauseOptions.options) do
        local buttonX = pausePosition.x + 180
        local buttonY = pausePosition.y + 350 + (i - 1) * (buttonHeight + buttonSpacing)

        if i == PauseOptions.currentSelection then
            love.graphics.draw(AssetButtonActive, buttonX, buttonY)
        else
            love.graphics.draw(AssetButton, buttonX, buttonY)
        end

        local textWidth = love.graphics.getFont():getWidth(option)
        local textX =  buttonX + 140 - textWidth / 2
        local textY =  buttonY + (buttonHeight - love.graphics.getFont():getHeight()) / 2

        if option == "Timer" then
            if SpeedrunMode == true then
                love.graphics.print(option..": On", textX - 32, textY)
            else
                love.graphics.print(option..": Off", textX - 32, textY)
            end
        elseif option == "Volume" then
                if Volume < 0.1 then
                    Volume = 0
                end
                    love.graphics.print(option..": "..Volume * 100 .."%", textX - 32, textY)
            else
            love.graphics.print(option, textX, textY)
        end
    end
end
