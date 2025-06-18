require "source/general/vector2"

Camera = {}
function CreateCamera(horizontalCamera)
    Camera.position = vector2.new(love.graphics.getWidth() / 2 - 12.5, Map.height - love.graphics.getHeight())
    Camera.velocity = vector2.new(0, 0)
    Camera.horizontal = horizontalCamera
end

function UpdateCamera(dt)
    local playerPosition = GetPlayerPosition()
    local playerVelocity = GetPlayerVelocity()
    if Player.alive == true then
        if Camera.horizontal then
            UpdateHorizontalCamera(dt, playerPosition, playerVelocity)
        else
            UpdateVerticalCamera(dt, playerPosition, playerVelocity)
        end
    end

    -- Off-Camera kill
    if playerPosition.y > Camera.position.y + love.graphics.getHeight() then
        Player.alive = false
    end
end

function DrawCamera()
    love.graphics.translate(-Camera.position.x + love.graphics.getWidth() / 2 - 12.5, -Camera.position.y)
    -- love.graphics.setColor(1,1,0)
    -- love.graphics.rectangle('fill', Camera.position.x, Camera.position.y, 25, 25)
end

function UpdateHorizontalCamera(dt, playerPosition, playerVelocity)
    -- 1 check if the player is above the half of the camera, 2 don't move above the top of the map, 3 check if the player is moving up
    if playerPosition.y < Camera.position.y + 12.5 + love.graphics.getHeight() / 2 and Camera.position.y > 0 and playerVelocity.y < 0 then
        Camera.velocity.y = playerVelocity.y * 1.5
        Camera.position = vector2.add(Camera.position, vector2.mult(Camera.velocity, dt))
        --1 check if the player is below the half of the camera, 2 don't move below the bottom of the map, 3 check if the player is moving down
    elseif playerPosition.y > Camera.position.y + 12.5 + love.graphics.getHeight() / 1.6 and Camera.position.y < Map.height - love.graphics.getHeight() and playerVelocity.y > 0 then
            Camera.velocity.y = playerVelocity.y * 1.5
            Camera.position = vector2.add(Camera.position, vector2.mult(Camera.velocity, dt))
        else
        Camera.velocity.y = 0
    end
    if Camera.position.y < 0 then
        Camera.position = vector2.new(Camera.position.x, 0)
    elseif Camera.position.y > Map.height - love.graphics.getHeight() then
        Camera.position = vector2.new(Camera.position.x, Map.height - love.graphics.getHeight())
    end

    if playerVelocity.x > 0 then
        if playerPosition.x > Camera.position.x + 12.5 - love.graphics.getWidth() / 10 and Camera.position.x < Map.width - love.graphics.getWidth()/2 - 25 then
            Camera.velocity.x = playerVelocity.x * 1.5
            Camera.position = vector2.add(Camera.position, vector2.mult(Camera.velocity, dt))
        else
            Camera.velocity.x = 0
        end
    elseif playerVelocity.x <= 0 then
        if playerPosition.x < Camera.position.x + 12.5 + love.graphics.getWidth() / 10 and Camera.position.x > love.graphics.getWidth() / 2 - 12.5 then
            Camera.velocity.x = playerVelocity.x * 1.5
            Camera.position = vector2.add(Camera.position, vector2.mult(Camera.velocity, dt))
        else
            Camera.velocity.x = 0
        end
    end
    if Camera.position.x < love.graphics.getWidth() / 2 - 12.5 then
        Camera.position = vector2.new(love.graphics.getWidth() / 2 - 12.5, Camera.position.y)
    elseif Camera.position.x > Map.width - love.graphics.getWidth()/2 - 12.5 then
        Camera.position = vector2.new(Map.width - love.graphics.getWidth()/2 - 12.5, Camera.position.y)
    end
end

function UpdateVerticalCamera(dt, playerPosition, playerVelocity)
    if playerPosition.y < Camera.position.y + 12.5 + love.graphics.getHeight() / 2 and Camera.position.y > 12.5 and playerVelocity.y < 0 then
        Camera.velocity.y = playerVelocity.y * 1.5
        Camera.position = vector2.add(Camera.position, vector2.mult(Camera.velocity, dt))
    end
    if Camera.position.y < 0 then
        Camera.position = vector2.new(Camera.position.x, 0)
    end
end

function ResetCamera()
    Camera.velocity = vector2.new(0, 0)
    if Camera.horizontal == true then
        ResetHorizontalCamera()
    else
        ResetVerticalCamera()
    end
end

function ResetHorizontalCamera()
    local playerPosition = GetPlayerPosition()
    if playerPosition.x <= love.graphics.getWidth()/2 then
        if playerPosition.y >= Map.height - 400 then
            Camera.position = vector2.new(love.graphics.getWidth() / 2 - 12.5, playerPosition.y + 60 - love.graphics.getHeight())
        else
            Camera.position = vector2.new(love.graphics.getWidth() / 2 - 12.5, playerPosition.y + 400 - love.graphics.getHeight())
        end
    else
        if playerPosition.y >= Map.height - 400 then
            Camera.position = vector2.new(playerPosition.x - 12.5, playerPosition.y + 60 - love.graphics.getHeight())
        else
            Camera.position = vector2.new(playerPosition.x - 12.5, playerPosition.y + 400 - love.graphics.getHeight())
        end
    end
end

function ResetVerticalCamera()
    local playerPosition = GetPlayerPosition()
    if playerPosition.y >= Map.height - 400 then
        Camera.position = vector2.new(Map.width/2 - 12.5, playerPosition.y + 60 - love.graphics.getHeight())
    else
        Camera.position = vector2.new(Map.width/2 - 12.5, playerPosition.y + 300 - love.graphics.getHeight())
    end
end

function GetCameraPosition()
    return Camera.position
end