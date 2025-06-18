Menu = {}

Menu.options = {"Start Game", "Options", "Quit"}
Menu.currentSelection = 1

function MenuKeyPressed(key)
    if key == "up" or key == "w" then
        Menu.currentSelection = Menu.currentSelection - 1
        if Menu.currentSelection < 1 then
            Menu.currentSelection = #Menu.options
        end
    elseif key == "down" or key == "s" then
        Menu.currentSelection = Menu.currentSelection + 1
        if Menu.currentSelection > #Menu.options then
            Menu.currentSelection = 1
        end
    elseif key == "return" or key == "space" or key == "e" or key == "z" then
        MenuSelect()
    end
end

function MenuSelect()
    local choice = Menu.options[Menu.currentSelection]
    if choice == "Start Game" then
        StartGameplay()
    elseif choice == "Options" then
        GameState = StateOptions
    elseif choice == "Quit" then
        love.event.quit()
    end
end

function MenuDraw()
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(AssetMainMenu)

    local buttonSpacing = 25
    local buttonHeight = AssetButton:getHeight()

    for i, option in ipairs(Menu.options) do
        local buttonX = (ScreenWidth - AssetButton:getWidth()) / 2
        local buttonY = 420 + (i - 1) * (buttonHeight + buttonSpacing)

        if i == Menu.currentSelection then
            love.graphics.draw(AssetButtonActive, buttonX, buttonY)
        else
            love.graphics.draw(AssetButton, buttonX, buttonY)
        end

        local textWidth = love.graphics.getFont():getWidth(option)
        local textX = (ScreenWidth - textWidth) / 2
        local textY = buttonY + (buttonHeight - love.graphics.getFont():getHeight()) / 2

        love.graphics.print(option, textX, textY)
    end
end
