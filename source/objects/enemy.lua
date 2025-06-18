local enemies = {}

function CreateEnemy(World, x, y, w, h, horizontalMoveForce, verticalMoveForce, horizontalDistanceTime, verticalDistanceTime)
    local enemy = {}
    enemy.framerate = 1/12
    enemy.frame = 1
    enemy.timer = 0
    enemy.position = Player.position
    enemy.sprites = {}
    for i = 1, 4, 1 do
        enemy.sprites[i] = love.graphics.newImage("assets/sprites/mosquitos/mosquito_"..i..".png")
    end
    enemy.direction = 1 -- 1 = right, -1 = left
    
    enemy.body = love.physics.newBody(World, x + (w/2), y + (h/2),"kinematic")
    enemy.shape = love.physics.newRectangleShape(w, h)
    enemy.fixture = love.physics.newFixture(enemy.body, enemy.shape, 1)
    enemy.horizontalMoveForce = horizontalMoveForce
    enemy.verticalMoveForce = verticalMoveForce
    enemy.horizontalDistanceTime = horizontalDistanceTime
    enemy.verticalDistanceTime = verticalDistanceTime
    enemy.fixture:setSensor(true)
    enemy.fixture:setUserData("enemy")

    -- Horizontal movement control
    enemy.movingRight = 1
    enemy.horizontalTimeLeftToSwitch = horizontalDistanceTime

    -- Vertical movement control
    enemy.movingUp = 1
    enemy.verticalTimeLeftToSwitch = verticalDistanceTime

    table.insert(enemies, enemy)
end

function UpdateEnemies(dt)
    for i = 1, #enemies, 1 do
        local enemy = enemies[i]

        -- Horizontal movement logic
        enemy.horizontalTimeLeftToSwitch = enemy.horizontalTimeLeftToSwitch - dt
        if enemy.horizontalTimeLeftToSwitch <= 0 then
            enemy.movingRight = -enemy.movingRight
            enemy.horizontalTimeLeftToSwitch = enemy.horizontalDistanceTime
        end

        -- Vertical movement logic
        enemy.verticalTimeLeftToSwitch = enemy.verticalTimeLeftToSwitch - dt
        if enemy.verticalTimeLeftToSwitch <= 0 then
            enemy.movingUp = -enemy.movingUp
            enemy.verticalTimeLeftToSwitch = enemy.verticalDistanceTime
        end

        -- Set the enemy's velocity
        local horizontalVelocity = enemy.movingRight * enemy.horizontalMoveForce
        local verticalVelocity = enemy.movingUp * enemy.verticalMoveForce
        enemy.body:setLinearVelocity(horizontalVelocity, verticalVelocity)
    
        enemy.timer = enemy.timer + dt
        if enemy.timer > enemy.framerate then
            enemy.frame = enemy.frame + 1
            if enemy.frame > 4 then
                enemy.frame = 1
            end
            enemy.timer = 0
        end
    end
end

function DrawEnemies()
    for i = 1, #enemies, 1 do
        local enemy = enemies[i]
        local enemyPosition = GetEnemyPosition(i)
        local PlayerPosition = GetPlayerPosition()
        if enemyPosition.x < PlayerPosition.x then
            enemy.direction = 1
        else
            enemy.direction = -1
        end
        love.graphics.setColor(1, 1, 1)
        local offsetX = 32
        local offsetY = 30
        love.graphics.draw(enemy.sprites[enemy.frame], enemyPosition.x - (offsetX * enemy.direction), enemyPosition.y - offsetY, 0, enemy.direction, 1)
    end
end

function CleanEnemies()
    for _, obj in ipairs(enemies) do
        obj.body:destroy()
    end
    enemies = {}
end

function GetEnemyPosition(i)
        return vector2.new(enemies[i].body:getPosition())
end