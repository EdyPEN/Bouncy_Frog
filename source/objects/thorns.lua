local thorns = {}

function CreateThorns(World, x, y, w, h)
    local thorn = {}
    thorn.body = love.physics.newBody(World, x + (w/2), y + (h/2),"static")
    thorn.shape = love.physics.newRectangleShape(w, h)
    thorn.fixture = love.physics.newFixture(thorn.body, thorn.shape, 1)

    thorn.fixture:setSensor(true)
    thorn.fixture:setUserData("thorns")
    
    table.insert(thorns, thorn)
end

function DrawThorns()
    for i = 1, #thorns, 1 do
        love.graphics.setColor(1, 0, 1)
        love.graphics.polygon("fill", thorns[i].body:getWorldPoints(thorns[i].shape:getPoints()))
    end
end

function CleanThorns()
    for _, obj in ipairs(thorns) do
        obj.body:destroy()
    end
    thorns = {}
end