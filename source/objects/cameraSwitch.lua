local horizontalCameraSwitches = {}

function CreateHorizontalCameraSwitch(World, x, y, w, h)
    local horizontalCameraSwitch = {}
    horizontalCameraSwitch.body = love.physics.newBody(World, x + (w/2), y + (h/2),"static")
    horizontalCameraSwitch.shape = love.physics.newRectangleShape(w, h)
    horizontalCameraSwitch.fixture = love.physics.newFixture(horizontalCameraSwitch.body, horizontalCameraSwitch.shape, 1)

    horizontalCameraSwitch.fixture:setSensor(true)
    horizontalCameraSwitch.fixture:setUserData("horizontalCameraSwitch")
end

function DrawHorizontalCameraSwitch()
    for i = 1, #horizontalCameraSwitches, 1 do
    love.graphics.setColor(0, 1, 0)
    love.graphics.polygon("fill", horizontalCameraSwitches[i].body:getWorldPoints(horizontalCameraSwitches[i].shape:getPoints()))
    end
end

function CleanCameraSwitch()
    for _, obj in ipairs(horizontalCameraSwitches) do
        obj.body:destroy()
    end
    horizontalCameraSwitches = {}
end

local verticalCameraSwitches = {}

function CreateVerticalCameraSwitch(World, x, y, w, h)
    local verticalCameraSwitch = {}
    verticalCameraSwitch.body = love.physics.newBody(World, x + (w/2), y + (h/2),"static")
    verticalCameraSwitch.shape = love.physics.newRectangleShape(w, h)
    verticalCameraSwitch.fixture = love.physics.newFixture(verticalCameraSwitch.body, verticalCameraSwitch.shape, 1)

    verticalCameraSwitch.fixture:setSensor(true)
    verticalCameraSwitch.fixture:setUserData("verticalCameraSwitch")
end

function DrawVerticalCameraSwitch()
    for i = 1, #verticalCameraSwitches, 1 do
    love.graphics.setColor(1, 0, 0)
    love.graphics.polygon("fill", verticalCameraSwitches[i].body:getWorldPoints(verticalCameraSwitches[i].shape:getPoints()))
    end
end

function CleanCameraSwitch()
    for _, obj in ipairs(verticalCameraSwitches) do
        obj.body:destroy()
    end
    verticalCameraSwitches = {}
end