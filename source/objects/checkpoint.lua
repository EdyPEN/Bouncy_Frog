Checkpoints = {}

function CreateCheckpoint(World, x, y, w, h)
    local checkpoint = {}
    checkpoint.framerate = 1/12
    checkpoint.frame = 1
    checkpoint.timer = 0
    checkpoint.sadSprites = {}
    checkpoint.happySprites = {}
    for i = 1, 11, 1 do
        checkpoint.sadSprites[i] = love.graphics.newImage("assets/sprites/fireflies/sad/firefly_sad_"..i..".png")
        checkpoint.happySprites[i] = love.graphics.newImage("assets/sprites/fireflies/happy/firefly_happy_"..i..".png")
    end
    checkpoint.direction = 1 -- 1 = right, -1 = left

    checkpoint.body = love.physics.newBody(World, x + (w/2), y + (h/2),"static")
    checkpoint.shape = love.physics.newRectangleShape(w, h)
    checkpoint.fixture = love.physics.newFixture(checkpoint.body, checkpoint.shape, 1)

    checkpoint.fixture:setSensor(true)
    checkpoint.fixture:setUserData{type = "checkpoint", reference = checkpoint, on = false}

    table.insert(Checkpoints, checkpoint)
end

function UpdateCheckpoint(dt)
    for i = 1, #Checkpoints, 1 do
        local checkpoint = Checkpoints[i]
        checkpoint.timer = checkpoint.timer + dt
        if checkpoint.timer > checkpoint.framerate then
            checkpoint.frame = checkpoint.frame + 1
            if checkpoint.frame > 11 then
                checkpoint.frame = 1
            end
            checkpoint.timer = 0
        end
    end
end

function DrawCheckpoint()
    for i = 1, #Checkpoints, 1 do
        local checkpoint = Checkpoints[i]
        local checkpointPosition = GetCheckpointPosition(i)
        if checkpoint.fixture:getUserData().on == true then
            love.graphics.setColor(1, 1, 1)
            local offsetX = 60
            local offsetY = 60
            love.graphics.draw(checkpoint.happySprites[checkpoint.frame], checkpointPosition.x - (offsetX * checkpoint.direction), checkpointPosition.y - offsetY, 0, checkpoint.direction, 1)
        else
            love.graphics.setColor(1, 1, 1)
            local offsetX = 60
            local offsetY = 60
            love.graphics.draw(checkpoint.sadSprites[checkpoint.frame], checkpointPosition.x - (offsetX * checkpoint.direction), checkpointPosition.y - offsetY, 0, checkpoint.direction, 1)
        end
    end
end

function CleanCheckpoint()
    for _, obj in ipairs(Checkpoints) do
        obj.body:destroy()
    end
    Checkpoints = {}
end

function GetCheckpointPosition(i)
        return vector2.new(Checkpoints[i].body:getPosition())
end