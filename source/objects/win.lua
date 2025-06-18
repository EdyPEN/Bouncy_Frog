local wins = {}

function CreateWin(World, x, y, w, h)
    local win = {}
    win.body = love.physics.newBody(World, x + (w/2), y + (h/2),"static")
    win.shape = love.physics.newRectangleShape(w, h)
    win.fixture = love.physics.newFixture(win.body, win.shape, 1)

    win.fixture:setSensor(true)
    win.fixture:setUserData("win")

    table.insert(wins, win)
end

function DrawWin()
    for i = 1, #wins, 1 do
    love.graphics.setColor(0, 0, 1)
    love.graphics.polygon("fill", wins[i].body:getWorldPoints(wins[i].shape:getPoints()))
    end
end

function CleanWin()
    for _, obj in ipairs(wins) do
        obj.body:destroy()
    end
    wins = {}
end