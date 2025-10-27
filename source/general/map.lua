Map = {}
    Map.images = {}
    for i = 1, 5, 1 do
        Map.images[i] = love.graphics.newImage("assets/backgrounds/level_background_"..i..".png")
    end

local sti = require "libraries/sti"
require "source/objects/movingPlatform"
require "source/objects/enemy"
require "source/objects/thorns"
require "source/objects/win"
require "source/objects/lose"
require "source/objects/checkpoint"
require "source/objects/cameraSwitch"
require "source/general/player"

function CreateMap()
    Map.currentLevel = 1
    InitializeMap()
end

function InitializeMap()
    Player.lock = true
    if Map.currentLevel <= 5 and Map.currentLevel >= 0 then
        Map.level = sti("maps/Level"..Map.currentLevel..".lua", { "box2d" })
        Map.level:box2d_init(World)

        Map.tileSize = 20
        Map.width = Map.level.layers.tiles.width * Map.tileSize
        Map.height = Map.level.layers.tiles.height * Map.tileSize

        MapSpawnEntities()
    end
    local horizontal = Map.currentLevel % 2
    if horizontal == 1 or Map.currentLevel == 0 then
        CreateCamera(true)
    else
        CreateCamera(false)
    end
end

function UpdateMap()
    if Player.win == true then
        if Map.currentLevel == 5 then
            Player.finish = true
        elseif Map.currentLevel == 0 then
            Player.lose = true
            Map.currentLevel = 1
        else
            NextMap()
            Player.win = false
        end
    end
    if Player.secret == true then
        Player.checkpoint = false
        CleanMap()
        Map.currentLevel = 0
        InitializeMap()
        ResetPlayerPosition()
        FilthyCheater = false
        Player.secret = false
        SpeedrunTimer = 0
        Minutes = 0
        if CurrentMusic == Music then
            MusicShift = true
        end
    end
end

function DrawMap(x, y)
    if Map.currentLevel ~= 0 then
        love.graphics.draw(Map.images[Map.currentLevel], x, y)
    end
end

function NextMap()
    Player.checkpoint = false
    CleanMap()
    if Map.currentLevel <= 5 and Map.currentLevel >= 0 then
        Map.currentLevel = Map.currentLevel + 1
        InitializeMap()
    end
    ResetPlayerPosition()
end

function SelectMap(key)
    local level = tonumber(key)
    if level then
        if love.keyboard.isDown("lshift") then
            if level >= 1 and level <= 5 then
                Player.checkpoint = false
                CleanMap()
                Map.currentLevel = level
                InitializeMap()
                ResetPlayerPosition()
                FilthyCheater = true
            end
            if level == 6 then
                Player.checkpoint = true
                CleanMap()
                Player.checkpointPosition = vector2.new(7040, 700)
                Map.currentLevel = 5
                InitializeMap()
                ResetPlayerPosition()
                FilthyCheater = true
            end
            if level == 0 then
                Player.checkpoint = false
                CleanMap()
                Map.currentLevel = level
                InitializeMap()
                ResetPlayerPosition()
                FilthyCheater = false
                Player.secret = false
                SpeedrunTimer = 0
                Minutes = 0
                if CurrentMusic == Music then
                    MusicShift = true
                end
            end
        end
    end
end

function ResetMap()
    CleanMap()
    InitializeMap()
    ResetPlayerPosition()
end

function CleanMap()
    Map.level:box2d_removeLayer("platforms")
    CleanMovingPlatforms()
    CleanEnemies()
    CleanThorns()
    CleanWin()
    CleanLose()
    CleanCameraSwitch()
    if Player.checkpoint == false then
        CleanCheckpoint()
    end
end

function MapSpawnEntities()
    for _, obj in ipairs(Map.level.layers.entity.objects) do
        if obj.type == "movingPlatform1" then
            if obj.properties.direction == "horizontal" then
                CreateMovingPlatform(World, obj.x, obj.y, obj.width, obj.height, obj.properties.magnitude, 0, obj.properties.timer, 0, obj.type)
            else
                CreateMovingPlatform(World, obj.x, obj.y, obj.width, obj.height, 0, obj.properties.magnitude, 0, obj.properties.timer, obj.type)
            end

        elseif obj.type == "movingPlatform2" then
            if obj.properties.direction == "horizontal" then
                CreateMovingPlatform(World, obj.x, obj.y, obj.width, obj.height, obj.properties.magnitude, 0, obj.properties.timer, 0, obj.type)
            else
                CreateMovingPlatform(World, obj.x, obj.y, obj.width, obj.height, 0, obj.properties.magnitude, 0, obj.properties.timer, obj.type)
            end

        elseif obj.type == "enemy" then
            if obj.properties.direction == "horizontal" then
                CreateEnemy(World, obj.x, obj.y, obj.width, obj.height, obj.properties.magnitude, 0, obj.properties.timer, 0)
            else
                CreateEnemy(World, obj.x, obj.y, obj.width, obj.height, 0, obj.properties.magnitude, 0, obj.properties.timer)
            end

        elseif obj.type == "thorn" then
            CreateThorns(World, obj.x, obj.y, obj.width, obj.height)

        elseif obj.type == "win" then
            CreateWin(World, obj.x, obj.y, obj.width, obj.height)

        elseif obj.type == "lose" then
            CreateLose(World, obj.x, obj.y, obj.width, obj.height)

        elseif obj.type == "checkpoint" and Player.checkpoint == false then
            CreateCheckpoint(World, obj.x, obj.y, obj.width, obj.height)

        elseif obj.type == "horizontalCameraSwitch" then
            CreateHorizontalCameraSwitch(World, obj.x, obj.y, obj.width, obj.height)

        elseif obj.type == "verticalCameraSwitch" then
            CreateVerticalCameraSwitch(World, obj.x, obj.y, obj.width, obj.height)
        end
    end
end