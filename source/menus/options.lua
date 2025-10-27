Options = {}

Options.options = {"Volume", "Timer", "Back"}
Options.currentSelection = 1

function OptionsKeyPressed(key)
    if key == "up" or key == "w" then
        Options.currentSelection = Options.currentSelection - 1
        if Options.currentSelection < 1 then
            Options.currentSelection = #Options.options
        end
    elseif key == "down" or key == "s" then
        Options.currentSelection = Options.currentSelection + 1
        if Options.currentSelection > #Options.options then
            Options.currentSelection = 1
        end
    elseif (key == "left" or key == "a") and Options.currentSelection == 1 then
        VolumeChange("down")
    elseif (key == "right" or key == "d") and Options.currentSelection == 1 then
        VolumeChange("up")
    elseif key == "return" or key == "space" or key == "e" or key == "z" then
        OptionsSelect()
    elseif key == "backspace" or key == "lshift" or key == "escape" or key == "x" or key == "rshift" then
        OptionsBack()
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

function OptionsSelect()
    local choice = Options.options[Options.currentSelection]
    if choice == "Volume" then
        if Volume > 0 then
            Volume = 0
        else
            Volume = 1
        end
    elseif choice == "Timer" then
        SpeedrunMode = not SpeedrunMode
        MusicShift = true
    elseif choice == "Back" then
        OptionsBack()
    end
end

function OptionsBack()
    GameState = StateMainMenu
    Options.currentSelection = 1
end

function OptionsDraw()
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(AssetMainMenu, 0, 0)

    local buttonSpacing = 25
    local buttonHeight = AssetButton:getHeight()

    for i, option in ipairs(Options.options) do
        local buttonX = (ScreenWidth - AssetButton:getWidth()) / 2
        local buttonY = 420 + (i - 1) * (buttonHeight + buttonSpacing)

        if i == Options.currentSelection then
            love.graphics.draw(AssetButtonActive, buttonX, buttonY)
        else
            love.graphics.draw(AssetButton, buttonX, buttonY)
        end

        local textWidth = love.graphics.getFont():getWidth(option)
        local textX = (ScreenWidth - textWidth) / 2
        local textY = buttonY + (buttonHeight - love.graphics.getFont():getHeight()) / 2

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
