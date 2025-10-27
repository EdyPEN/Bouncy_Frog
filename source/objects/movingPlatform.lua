local movingPlatforms = {}

function CreateMovingPlatform(World, x, y, w, h, horizontalMoveForce, verticalMoveForce, horizontalDistanceTime, verticalDistanceTime, type)
    local movingPlatform = {}
    movingPlatform.framerate = 1/12
    movingPlatform.frame = 1
    movingPlatform.timer = 0
    movingPlatform.flySprites = {}
    movingPlatform.cockroachSprites = {}
    for i = 1, 6, 1 do
        movingPlatform.flySprites[i] = love.graphics.newImage("assets/sprites/flies/fly_"..i..".png")
    end
    for i = 1, 11, 1 do
        movingPlatform.cockroachSprites[i] = love.graphics.newImage("assets/sprites/cockroach/cockroach_"..i..".png")
    end
    movingPlatform.direction = 1 -- 1 = right, -1 = left
    movingPlatform.body = love.physics.newBody(World, x + (w/2), y + (h/2), "kinematic")
    movingPlatform.shape = love.physics.newRectangleShape(w, h)
    movingPlatform.fixture = love.physics.newFixture(movingPlatform.body, movingPlatform.shape, 1)
    movingPlatform.horizontalMoveForce = horizontalMoveForce
    movingPlatform.verticalMoveForce = verticalMoveForce
    movingPlatform.horizontalDistanceTime = horizontalDistanceTime
    movingPlatform.verticalDistanceTime = verticalDistanceTime
    movingPlatform.type = type

    movingPlatform.fixture:setUserData("movingPlatform")
    movingPlatform.fixture:setCategory(2)

    -- Horizontal movement control
    movingPlatform.movingRight = 1
    movingPlatform.horizontalTimeLeftToSwitch = horizontalDistanceTime

    -- Vertical movement control
    movingPlatform.movingUp = 1
    movingPlatform.verticalTimeLeftToSwitch = verticalDistanceTime

    table.insert(movingPlatforms, movingPlatform)
end

function UpdateMovingPlatforms(dt)
    for i = 1, #movingPlatforms, 1 do
        local platform = movingPlatforms[i]

        -- Horizontal movement logic
        platform.horizontalTimeLeftToSwitch = platform.horizontalTimeLeftToSwitch - dt
        if platform.horizontalTimeLeftToSwitch <= 0 then
            platform.movingRight = -platform.movingRight
            platform.horizontalTimeLeftToSwitch = platform.horizontalDistanceTime
        end

        -- Vertical movement logic
        platform.verticalTimeLeftToSwitch = platform.verticalTimeLeftToSwitch - dt
        if platform.verticalTimeLeftToSwitch <= 0 then
            platform.movingUp = -platform.movingUp
            platform.verticalTimeLeftToSwitch = platform.verticalDistanceTime
        end

        -- Set the platform's velocity
        local horizontalVelocity = platform.movingRight * platform.horizontalMoveForce
        local verticalVelocity = platform.movingUp * platform.verticalMoveForce
        platform.body:setLinearVelocity(horizontalVelocity, verticalVelocity)

        -- Animation
        if platform.type == "movingPlatform1" then
            platform.timer = platform.timer + dt
            if platform.timer > platform.framerate then
                platform.frame = platform.frame + 1
                if platform.frame > 6 then
                    platform.frame = 1
                end
                platform.timer = 0
            end
        else
            platform.timer = platform.timer + dt
            if platform.timer > platform.framerate then
                platform.frame = platform.frame + 1
                if platform.frame > 11 then
                    platform.frame = 1
                end
                platform.timer = 0
            end
        end
    end
end

function DrawMovingPlatforms()
    for i = 1, #movingPlatforms, 1 do
        local platform = movingPlatforms[i]
        local platformPosition = GetMovingPlatformPosition(i)
        local platformVelocity = GetMovingPlatformVelocity(i)
        if platform.type == "movingPlatform1" then
            love.graphics.setColor(1, 1, 1)
            local offsetX = 45
            local offsetY = 29
            love.graphics.draw(platform.flySprites[platform.frame], platformPosition.x - (offsetX * platform.direction), platformPosition.y - offsetY, 0, platform.direction, 1)
        else
            if platformVelocity.x < 0 then
                platform.direction = -1
            else
                platform.direction = 1
            end
            love.graphics.setColor(1, 1, 1)
            local offsetX = 50
            local offsetY = 32
            love.graphics.draw(platform.cockroachSprites[platform.frame], platformPosition.x - (offsetX * platform.direction), platformPosition.y - offsetY, 0, platform.direction, 1)
        end
    end
end

function CleanMovingPlatforms()
    for _, obj in ipairs(movingPlatforms) do
        obj.body:destroy()
    end
    movingPlatforms = {}
end

function GetMovingPlatformPosition(i)
        return vector2.new(movingPlatforms[i].body:getPosition())
end

function GetMovingPlatformVelocity(i)
    return vector2.new(movingPlatforms[i].body:getLinearVelocity())
end