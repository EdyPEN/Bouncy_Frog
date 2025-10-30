require "source/general/vector2"
-- require "source/objects/checkpoint"

Player = {}
local frog = {
    framerate = 1/12,
    direction = 1, -- 1 = right, -1 = left
    idle = {
        frame = 1,
        timer = 0,
        position = Player.position,
        sprites = {},
        cycle = 1,
    },
    walking = {
        frame = 1,
        timer = 0,
        position = Player.position,
        sprites = {},
    },
    inflating = {
        frame = 1,
        timer = 0,
        position = Player.position,
        sprites = {},
    },
    rolling = {
        frame = 1,
        timer = 0,
        position = Player.position,
        sprites = {},
    },
    falling = {
        frame = 1,
        timer = 0,
        position = Player.position,
        sprites = {},
    },
    deflating = {
        frame = 1,
        timer = 0,
        position = Player.position,
        sprites = {},
    },
    death = {
        frame = 1,
        timer = 0,
        position = Player.position,
        sprites = {},
    },
}

function CreatePlayer(World)
    Player.density = 0.6125
    Player.position = vector2.new(4 * Map.tileSize, Map.height - 3 * Map.tileSize)
    Player.body = love.physics.newBody(World, Player.position.x, Player.position.y, "dynamic")
    Player.shape = love.physics.newRectangleShape(32, 32)
    Player.fixture = love.physics.newFixture(Player.body, Player.shape, Player.density)
    Player.fixture:setUserData("player")
    Player.fixture:setFriction(1.5)
    Player.fixture:setCategory(1)
    Player.body:setFixedRotation(true)
    Player.maxvelocity = 200
    Player.maxverticalvelocity = 825
    Player.onground = false
    Player.directionTime = 0.25
    Player.directionTimeCounter = Player.directionTime
    Player.buffering = 0.1
    Player.bufferingTimer = Player.buffering
    Player.wantsJump = false
    Player.groundContacts = 0
    Player.wallContacts = 0
    Player.alive = true
    Player.win = false
    Player.secret = false
    Player.lose = false
    Player.finish = false
    Player.ghost = false
    Player.lock = false
    Player.lockTimer = 0
    Player.reset = false
    Player.checkpoint = false
    Player.checkpointPosition = Player.position
    Player.movingPlatform = false
    Player.inflated = false
    Player.destroyed = true
    Player.falling = false
    Player.moving = false

    -- Animations
    -- Idle
    for i = 1, 2, 1 do
        frog.idle.sprites[i] = love.graphics.newImage("assets/sprites/frog/idle/frog_idle_"..i..".png")
    end
    -- Walking
    for i = 1, 12, 1 do
        frog.walking.sprites[i] = love.graphics.newImage("assets/sprites/frog/walking/frog_walking_"..i..".png")
    end
    -- Rolling
    for i = 1, 16, 1 do
        frog.rolling.sprites[i] = love.graphics.newImage("assets/sprites/frog/rolling/frog_rolling_"..i..".png")
    end
    -- Inflating
    for i = 1, 4, 1 do
        frog.inflating.sprites[i] = love.graphics.newImage("assets/sprites/frog/inflating/frog_inflating_"..i..".png")
    end
    -- Deflating
    for i = 1, 4, 1 do
        frog.deflating.sprites[i] = love.graphics.newImage("assets/sprites/frog/inflating/frog_inflating_"..i..".png")
    end
    -- Falling
    for i = 1, 4, 1 do
        frog.falling.sprites[i] = love.graphics.newImage("assets/sprites/frog/falling/frog_falling_"..i..".png")
    end
    -- Death
    for i = 1, 17, 1 do
        frog.death.sprites[i] = love.graphics.newImage("assets/sprites/frog/death/frog_death_"..i..".png")
    end
end

function UpdatePlayer(dt)
    -- player movement
    if Player.ghost == false then
        -- Movement
        PlayerDeflated()
        PlayerInflated()
        PlayerJumping()
        PlayerJumpBuffering(dt)
        PlayerDeathLock(dt)
        PlayerDirectionLock(dt)
        PlayerSpeedCaps()
        -- Animations
        PlayerDirection()
        if Player.inflated == true then
            frog.deflating.frame = 4
            frog.idle.frame = 1
            frog.idle.cycle = 1
            frog.walking.frame = 1
            frog.falling.frame = 1
            UpdatePlayerInflatedAnimations(dt)
        else
            frog.inflating.frame = 1
            frog.rolling.frame = 1
            UpdatePlayerDeflatedAnimations(dt)
        end
        Player.falling = not Player.onground
    else
        PlayerGhost()
    end
end


function DrawPlayer()
    local PlayerPosition = GetPlayerPosition()
    love.graphics.setColor(1,1,1)
    if Player.alive == true then
        if Player.inflated == true then
            if frog.inflating.frame < 4 then
                local offsetX = 25
                local offsetY = 25
                love.graphics.draw(frog.inflating.sprites[frog.inflating.frame], PlayerPosition.x - (offsetX * frog.direction), PlayerPosition.y - offsetY, 0, frog.direction, 1)
            else
                local offsetX = 22
                local offsetY = 19
                love.graphics.draw(frog.rolling.sprites[frog.rolling.frame], PlayerPosition.x - offsetX, PlayerPosition.y - offsetY, 0)
            end
        else
            if frog.deflating.frame > 1 then
                local offsetX = 25
                local offsetY = 25
                love.graphics.draw(frog.deflating.sprites[frog.deflating.frame], PlayerPosition.x - (offsetX * frog.direction), PlayerPosition.y - offsetY, 0, frog.direction, 1)
            else
                if Player.falling == false then
                    if Player.moving == true then
                        local offsetX = 20
                        local offsetY = 21
                        love.graphics.draw(frog.walking.sprites[frog.walking.frame], PlayerPosition.x - (offsetX * frog.direction), PlayerPosition.y - offsetY, 0, frog.direction, 1)
                    else
                        local offsetX = 20
                        local offsetY = 21
                        love.graphics.draw(frog.idle.sprites[frog.idle.frame], PlayerPosition.x - (offsetX * frog.direction), PlayerPosition.y - offsetY, 0, frog.direction, 1)
                    end
                else
                    local offsetX = 25
                    local offsetY = 25
                    love.graphics.draw(frog.falling.sprites[frog.falling.frame], PlayerPosition.x - (offsetX * frog.direction), PlayerPosition.y - offsetY, 0, frog.direction, 1)
                end
            end
        end
    else
        local cameraPosition = GetCameraPosition()
        love.graphics.draw(frog.death.sprites[frog.death.frame], cameraPosition.x -ScreenWidth / 2 + 12.5, cameraPosition.y)
    end
end

function PlayerBeginContact(fixtureA, fixtureB, contact)
    local categoryA = fixtureA:getCategory()
    local categoryB = fixtureB:getCategory()

    -- Player interactions with platforms and walls
    if (categoryA == 1 and categoryB == 2) then
        local normal = vector2.new(contact:getNormal())
        if normal.y > 0.4 then
            Player.onground = true
            Player.groundContacts = Player.groundContacts + 1
        else
            Player.wallContacts = Player.wallContacts + 1
        end
    else if (categoryA == 2 and categoryB == 1) then
            local normal = vector2.new(contact:getNormal())
            if normal.y < -0.4 then
                Player.onground = true
                Player.groundContacts = Player.groundContacts + 1
            else
                Player.wallContacts = Player.wallContacts + 1
            end
        end
    end

    -- Player interactions with other objects using user data
    local playerFixture, otherFixture
    if fixtureA:getUserData() == "player" then
        playerFixture = fixtureA
        otherFixture = fixtureB
    elseif fixtureB:getUserData() == "player" then
        playerFixture = fixtureB
        otherFixture = fixtureA
    end
    if playerFixture then
        if otherFixture:getUserData() == "movingPlatform" then
        Player.movingPlatform = true
        elseif otherFixture:getUserData() == "enemy" or otherFixture:getUserData() == "thorns" then
            Player.alive = false
        elseif otherFixture:getUserData() == "win" then
            Player.win = true
        elseif otherFixture:getUserData().type == "checkpoint" then
            FireflyOn:setVolume(1 * Volume)
            for i = 1, #Checkpoints, 1 do
                if Checkpoints[i] == otherFixture:getUserData().reference then
                    if Checkpoints[i].fixture:getUserData().on == false then
                        love.audio.play(FireflyOn)
                        Checkpoints[i].fixture:setUserData{type = "checkpoint", reference = Checkpoints[i], on = true}
                    end
                end
                if Checkpoints[i] ~= otherFixture:getUserData().reference then
                    if Checkpoints[i].fixture:getUserData().on == true then
                        Checkpoints[i].fixture:setUserData{type = "checkpoint", reference = Checkpoints[i], on = false}
                    end
                end
            end
            local otherBody = otherFixture:getBody()
            Player.checkpoint = true
            Player.checkpointPosition = vector2.new(otherBody:getPosition())
        elseif otherFixture:getUserData() == "lose" then
            Player.secret = true
        elseif otherFixture:getUserData() == "horizontalCameraSwitch" and Camera.horizontal == false then
            Camera.horizontal = true
            ResetCamera()
        elseif otherFixture:getUserData() == "verticalCameraSwitch" and Camera.horizontal == true then
            Camera.horizontal = false
            ResetCamera()
        end
    end
end

function PlayerEndContact(fixtureA, fixtureB, contact)
    local categoryA = fixtureA:getCategory()
    local categoryB = fixtureB:getCategory()

    -- Player interactions with platforms and walls
    if (categoryA == 1 and categoryB == 2) or (categoryA == 2 and categoryB == 1) then
        if Player.groundContacts > 0 or Player.wallContacts > 0 then
            if Player.wallContacts > 0 then
                Player.wallContacts = Player.wallContacts - 1
            else
                Player.groundContacts = Player.groundContacts - 1
            end
        end
        if Player.groundContacts == 0 then
            Player.onground = false
        end
    end

    -- Player interactions with other objects using user data
    local playerFixture, otherFixture
    if fixtureA:getUserData() == "player" then
        playerFixture = fixtureA
        otherFixture = fixtureB
    elseif fixtureB:getUserData() == "player" then
        playerFixture = fixtureB
        otherFixture = fixtureA
    end
    if playerFixture then
        if otherFixture:getUserData() == "movingPlatform" then
        Player.movingPlatform = false
        end
    end
end

-- Jumping
function PlayerKeyPressed(key)
    if key == "up" or key == "w" or key == "space" then
        Player.wantsJump = true
    elseif key == "g" then
        if love.keyboard.isDown("lshift") then
            FilthyCheater = true
            Player.ghost = not Player.ghost
        end
    end
end

-- Movement
function PlayerDeflated()
    Player.body:setGravityScale(1)
    Player.fixture:setSensor(false)
    Player.fixture:setUserData("player")
    if Player.directionTimeCounter > 0 then
        if (love.keyboard.isDown("right") or love.keyboard.isDown("d")) then
            local moveForce = vector2.new(1200, 0)
            Player.body:applyForce(moveForce.x, moveForce.y)
        end
        if (love.keyboard.isDown("left") or love.keyboard.isDown("a")) then
            local moveForce = vector2.new(-1200, 0)
            Player.body:applyForce(moveForce.x, moveForce.y)
        end
    else
        if (love.keyboard.isDown("right") or love.keyboard.isDown("d")) then
        local moveForce = vector2.new(100, 0)
        Player.body:applyForce(moveForce.x, moveForce.y)
        end
        if (love.keyboard.isDown("left") or love.keyboard.isDown("a")) then
            local moveForce = vector2.new(-100, 0)
            Player.body:applyForce(moveForce.x, moveForce.y)
        end
    end
end

function PlayerInflated()
    if love.keyboard.isDown("up") or love.keyboard.isDown("w") or love.keyboard.isDown("space") then
        Player.destroyed = false
        Player.inflated = true
        Player.fixture:setFriction(0.01)
        Player.fixture:setRestitution(0.8)
        Player.maxvelocity = 420
    else
        if Player.destroyed == false then
            Player.shape = love.physics.newRectangleShape(32, 32)
            Player.fixture:destroy()
            Player.fixture = love.physics.newFixture(Player.body, Player.shape, Player.density)
            Player.fixture:setUserData("player")
            Player.fixture:setFriction(1.5)
            Player.fixture:setRestitution(0)
            Player.maxvelocity = 200
            Player.destroyed = true
        end
        Player.inflated = false

        local PlayerVelocity = GetPlayerVelocity()

        if Player.onground == false then
            Player.body:applyForce(0, 1500)
            if PlayerVelocity.x > 0.1 then
                local moveForce = vector2.new(-75, 0)
                Player.body:applyForce(moveForce.x, moveForce.y)
            elseif PlayerVelocity.x < -0.1 then
                local moveForce = vector2.new(75, 0)
                Player.body:applyForce(moveForce.x, moveForce.y)
            end
        end
    end
end

function PlayerJumping()
    if Player.onground == true and Player.wantsJump == true then
    local jumpForce = vector2.new(0, -425)
    Player.body:applyLinearImpulse(jumpForce.x, jumpForce.y)
    Player.wantsJump = false
    end
end

function PlayerJumpBuffering(dt)
    if Player.wantsJump == true then
    Player.bufferingTimer = Player.bufferingTimer - dt
    end
    if Player.bufferingTimer <= 0 then
        Player.wantsJump = false
    end
end

function PlayerDeathLock(dt)
    if Player.lock == true then
        Player.body:setLinearVelocity(0, 0)
        Player.lockTimer = Player.lockTimer + dt
        if Player.lockTimer >= 0.25 then
            Player.lock = false
            Player.lockTimer = 0
        end
    end
end

function PlayerDirectionLock(dt)
    if Player.onground == true then
        Player.directionTimeCounter = Player.directionTime
        Player.bufferingTimer = Player.buffering
    else
        Player.directionTimeCounter = Player.directionTimeCounter - dt
    end
end

function PlayerSpeedCaps()
    local velocity = GetPlayerVelocity()

    -- horizontal speed cap
    local cappedX
    if velocity.x > 0 then
        cappedX = math.min(velocity.x, Player.maxvelocity)
    else
        cappedX = math.max(velocity.x, -Player.maxvelocity)
    end

    -- vertical speed cap
    local cappedY
    if velocity.y > 0 then
        cappedY = velocity.y
    else
        cappedY = math.max(velocity.y, -Player.maxverticalvelocity)
    end

    Player.body:setLinearVelocity(cappedX, cappedY)
end

function PlayerGhost()
    Player.body:setGravityScale(0)
    Player.fixture:setSensor(true)
    Player.fixture:setUserData("ghost")

    local xInput, yInput
    if love.keyboard.isDown("right") or love.keyboard.isDown("d") then
        xInput = 1
    elseif love.keyboard.isDown("left") or love.keyboard.isDown("a") then
        xInput = -1
    else
        xInput = 0
    end

    if love.keyboard.isDown("up") or love.keyboard.isDown("w") then
        yInput = -1
    elseif love.keyboard.isDown("down") or love.keyboard.isDown("s") then
        yInput = 1
    else
        yInput = 0
    end

    local ghostSpeed = 1
    if love.keyboard.isDown("space") then
        ghostSpeed = 2
    else
        ghostSpeed = 1
    end

    Player.body:setLinearVelocity(xInput * 750 * ghostSpeed, yInput * 750 * ghostSpeed)
end

-- Animatios
function PlayerDirection()
    local PlayerVelocity = GetPlayerVelocity()
    if ((love.keyboard.isDown("right") or love.keyboard.isDown("d")) and PlayerVelocity.x >= 0) or PlayerVelocity.x > 0.1  then
        frog.direction = 1
    end
    if ((love.keyboard.isDown("left") or love.keyboard.isDown("a")) and PlayerVelocity.x <= 0) or PlayerVelocity.x < -0.1 then
        frog.direction = -1
    end
end

function UpdatePlayerIdleAnimation(dt)
    frog.idle.timer = frog.idle.timer + dt
    if frog.idle.cycle > 24 then
        frog.idle.cycle = 1
    end
    if frog.idle.timer > frog.framerate then
        if frog.idle.cycle <= 22 then -- normal idle
            frog.idle.frame = frog.idle.frame + 1
            if frog.idle.frame > 1 then
                frog.idle.frame = 1
                frog.idle.cycle = frog.idle.cycle + math.random(0,2)
            end
            frog.idle.timer = 0
        else -- blinking
            if frog.idle.cycle > 22 then
                if frog.idle.frame < 2 then
                    frog.idle.frame = 2
                    frog.idle.cycle = 47
                end
                frog.idle.frame = frog.idle.frame + 1
                if frog.idle.frame > 2 then
                    frog.idle.frame = 2
                    frog.idle.cycle = frog.idle.cycle + 1
                end
                frog.idle.timer = 0
            end
        end
    end
end

function UpdatePlayerWalkingAnimation(dt)
    frog.walking.timer = frog.walking.timer + dt
    if frog.walking.timer > frog.framerate then
        frog.walking.frame = frog.walking.frame + 1
        if frog.walking.frame > 12 then
            frog.walking.frame = 1
        end
        frog.walking.timer = 0
    end
end

function UpdatePlayerFallingAnimation(dt)
    if frog.falling.frame < 4 then
        frog.falling.timer = frog.falling.timer + dt
        if frog.falling.timer > frog.framerate then
            frog.falling.frame = frog.falling.frame + 1
            if frog.falling.frame > 4 then
                frog.falling.frame = 1
            end
            frog.falling.timer = 0
        end
    end
end

function UpdatePlayerRollingAnimation(dt)
    local PlayerVelocity = GetPlayerVelocity()
    frog.rolling.timer = frog.rolling.timer + dt
    if frog.rolling.timer > frog.framerate then
        if PlayerVelocity.x > 50 then
            frog.rolling.frame = frog.rolling.frame + math.ceil(PlayerVelocity.x / 400)
            if frog.rolling.frame > 16 then
                frog.rolling.frame = 1
            end
            frog.rolling.timer = 0
        else
            if PlayerVelocity.x < -50 then
                frog.rolling.frame = frog.rolling.frame + math.floor(PlayerVelocity.x / 400)
                if frog.rolling.frame < 1 then
                    frog.rolling.frame = 16
                end
                frog.rolling.timer = 0
            end
        end
    end
end

function UpdatePlayerDeflatedAnimations(dt)
    local PlayerVelocity = GetPlayerVelocity()
    frog.deflating.timer = frog.deflating.timer + dt
    if frog.deflating.timer > frog.framerate then
        if frog.deflating.frame <= 1 then
            if Player.onground == true then
                if (love.keyboard.isDown("right") or love.keyboard.isDown("d") or (PlayerVelocity.x > 1 and Player.movingPlatform == false))
                or (love.keyboard.isDown("left") or love.keyboard.isDown("a") or (PlayerVelocity.x < -1 and Player.movingPlatform == false)) then
                    Player.moving = true
                    UpdatePlayerWalkingAnimation(dt)
                    frog.falling.frame = 1
                    frog.idle.frame = 1
                elseif PlayerVelocity.x == 0 or Player.movingPlatform == true then
                    Player.moving = false
                    UpdatePlayerIdleAnimation(dt)
                    frog.walking.frame = 1
                    frog.falling.frame = 1
                else
                    Player.moving = false
                    UpdatePlayerIdleAnimation(dt)
                    frog.walking.frame = 1
                    frog.falling.frame = 1
                end
            else
                UpdatePlayerFallingAnimation(dt)
                frog.idle.frame = 1
                frog.walking.frame = 1
            end
        else
            frog.deflating.frame = frog.deflating.frame - 1
            frog.deflating.timer = 0
        end
    end
end

function UpdatePlayerInflatedAnimations(dt)
    frog.walking.frame = 1
    frog.falling.frame = 1
    frog.idle.frame = 1
    frog.inflating.timer = frog.inflating.timer + dt
    if frog.inflating.timer > frog.framerate then
        if frog.inflating.frame >= 4 then
            UpdatePlayerRollingAnimation(dt)
            Player.moving = true
        else
            Player.moving = false
            frog.inflating.frame = frog.inflating.frame + 1
            frog.inflating.timer = 0
        end
    end
end

function UpdatePlayerDeathAnimation(dt)
    Player.lock = true
    frog.death.timer = frog.death.timer + dt
    if Player.reset == false then
        if frog.death.timer < frog.framerate and frog.death.frame == 1 then
            FrogDying1:setVolume(0.4 * Volume)
            love.audio.play(FrogDying1)
        end
        if frog.death.timer > frog.framerate then
            frog.death.frame = frog.death.frame + 1
            if frog.death.frame == 9 then
                love.audio.stop(FrogDying1)
                FrogDying2:setVolume(1 * Volume)
                love.audio.play(FrogDying2)
                ResetMap()
            end
            if frog.death.frame > 17 then
                Player.alive = true
                frog.death.frame = 1
                Player.lock = false
            end
            frog.death.timer = 0
        end
    else
        if frog.death.timer > frog.framerate then
            frog.death.frame = frog.death.frame + 1
            if frog.death.frame > 17 then
                Player.alive = true
                frog.death.frame = 1
                Player.lock = false
            end
            frog.death.timer = 0
        end
    end
end

-- Behavior
function PlayerRespawn(dt)
    if Player.alive == true then
        frog.death.frame = 1
    else
        UpdatePlayerDeathAnimation(dt)
        if Map.currentLevel == 0 and Player.checkpoint == false then
            SpeedrunTimer = 0
            Minutes = 0
        end
    end
end

function ResetPlayerPosition()
    frog.deflating.frame = 1
    frog.direction = 1
    Player.shape = love.physics.newRectangleShape(32, 32)
    Player.fixture:destroy()
    Player.fixture = love.physics.newFixture(Player.body, Player.shape, Player.density)
    Player.fixture:setUserData("player")
    Player.fixture:setFriction(1.5)
    Player.bufferingTimer = 0
    if Player.checkpoint == true then
        Player.body:setPosition(Player.checkpointPosition.x, Player.checkpointPosition.y + 45)
    else
        Player.body:setPosition(4 * Map.tileSize, Map.height - 3 * Map.tileSize)
    end
    ResetCamera()
    if Player.reset == true then
        love.audio.stop(FrogDying1)
        love.audio.stop(FrogDying2)
        FrogDying2:setVolume(1 * Volume)
        love.audio.play(FrogDying2)
        frog.death.frame = 9
        Player.reset = false
    end
end

function GetPlayerPosition()
    return vector2.new(Player.body:getPosition())
end

function GetPlayerVelocity()
    return vector2.new(Player.body:getLinearVelocity())
end