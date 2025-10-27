require "source/general/vector2"
require "source/general/player"
require "source/general/camera"
require "source/general/map"
require "source/menus/menu"
require "source/menus/options"
require "source/menus/paused"
require "source/menus/pauseOptions"
require "source/general/victoryText"

-- Game States
GameState = 0
StateMainMenu = 0
StateOptions = 1
StateGameplay = 2
StatePaused = 3
StatePausedOptions = 4

local targetFPS = 240
local targetDeltaTime = 1 / targetFPS

ScreenWidth = love.graphics.getWidth()

SpeedrunMode = false
SpeedrunTimer = 0
Minutes = 0 -- This is used in the draw and StartGameplay functions maybe it could have been defined in a better place but Idk

Volume = 1

FilthyCheater = false

function love.load()
    love.mouse.setVisible(false)

    love.physics.setMeter(30)
    World = love.physics.newWorld(0, 35 * love.physics.getMeter(), true)
    World:setCallbacks(BeginContact, EndContact)

    -- UI assets
    AssetMainMenu = love.graphics.newImage("assets/menus/main_menu.png")
    AssetButton = love.graphics.newImage("assets/menus/button.png")
    AssetButtonActive = love.graphics.newImage("assets/menus/button_active.png")
    AssetPauseMenu = love.graphics.newImage("assets/menus/pause_menu.png")
    AssetEnding = love.graphics.newImage("assets/ending/ending.png")
    AssetEndingSad = love.graphics.newImage("assets/ending/ending_sad.png")
    AssetEndingWeird = love.graphics.newImage("assets/ending/ending_weird.png")
    AssetTimerUI = love.graphics.newImage("assets/ui/timer_ui.png")

    -- Music
    Music = love.audio.newSource("audio/Ty_Simon-The_Thing_Is_3.mp3", "stream")
    MusicSpeed = love.audio.newSource("audio/Ofer_Koren-Sax Party.mp3", "stream")
    CurrentMusic = Music
    MusicShift = false

    -- Sounds
    FrogDying1 = love.audio.newSource("audio/frog_dying_deflate.mp3", "stream")
    FrogDying2 = love.audio.newSource("audio/frog_dying_splat.mp3", "stream")
    FireflyOn = love.audio.newSource("audio/firefly.mp3", "stream")

    -- Fonts
    BerlinSans = love.graphics.newFont("assets/fonts/BRLNSDB.TTF", 30)
    love.graphics.setFont(BerlinSans)

    CreateMap()
    CreatePlayer(World)
end

function love.update(dt)
    if SpeedrunMode == true or Map.currentLevel == 0 then
        if MusicShift == true then
            love.audio.stop(CurrentMusic)
            MusicShift = false
        end
        CurrentMusic = MusicSpeed
    else
        if MusicShift == true then
            love.audio.stop(CurrentMusic)
            MusicShift = false
        end
        CurrentMusic = Music
    end
    -- FPS control (this exists to prevent the user's PC to cap the FPS and make the game laggy)
    local sleepTime = targetDeltaTime - dt
    if sleepTime > 0 then
        love.timer.sleep(sleepTime)
    end

    -- Pausing and Unpausing
    if GameState == StateGameplay then
        if Player.finish == false and Player.lose == false then
            if Player.alive == true then
                SpeedrunTimer = SpeedrunTimer + dt
            end
            World:update(dt)
            UpdateMap()
            UpdatePlayer(dt)
            UpdateCamera(dt)
            UpdateMovingPlatforms(dt)
            UpdateEnemies(dt)
            UpdateCheckpoint(dt)
            if Player.alive == false then
                PlayerRespawn(dt)
            end
        end
        if Player.lose == true or (Player.win == true and FilthyCheater == true and SpeedrunMode == true) then
            love.audio.stop(CurrentMusic)
        else
            CurrentMusic:setVolume(0.2 * Volume)
            love.audio.play(CurrentMusic)
        end
    elseif GameState == StatePaused or GameState == StatePausedOptions then -- If the game is paused the volume decreases, unless the Volume option is selected, which allows the player to hear the real volume
        if GameState == StatePausedOptions and PauseOptions.currentSelection == 1 then
            CurrentMusic:setVolume(0.2 * Volume)
            love.audio.play(CurrentMusic)
        else
            CurrentMusic:setVolume(0.075 * Volume)
            love.audio.play(CurrentMusic)
        end
    else
        CurrentMusic:setVolume(0.2 * Volume)
        love.audio.play(CurrentMusic)
    end
end

function love.draw()
    if GameState == StateMainMenu then
        MenuDraw()
    elseif GameState == StateOptions then
        OptionsDraw()
    elseif GameState == StateGameplay or GameState == StatePaused or GameState == StatePausedOptions then
        -- Timer Calculations
        local integer = math.floor(SpeedrunTimer)
        local tens = math.floor(integer/10)
        local units = 0
        if tens > 0 then
            units = math.floor( integer - tens * 10 )
        else
            units = integer
        end
        if SpeedrunTimer >= 59 then
            SpeedrunTimer = 0
            Minutes = Minutes + 1
        end
        local decimal = math.max(math.floor((SpeedrunTimer - integer) * 10), 0)
        if Player.lose == true then -- Weird Ending (???)
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(AssetEndingWeird)
            love.graphics.setColor(0, 0, 0)
            PrintText("Weird", Minutes, integer, decimal, 900, 300)
        else
            if Player.finish == true then
                if SpeedrunMode == true then
                    if FilthyCheater == true then -- Cheater Ending (only happens if speedrun mode is on)
                        love.graphics.setColor(1, 1, 1)
                        love.graphics.draw(AssetEndingSad)
                        love.graphics.setColor(0, 0, 0)
                        PrintText("FilthyCheater", Minutes, integer, decimal, 750, 50)
                    else
                        if Minutes < 4 then -- Speedster Ending (beat the game under 4 minutes)
                            love.graphics.setColor(1, 1, 1)
                            love.graphics.draw(AssetEnding)
                            love.graphics.setColor(0, 0, 0)
                            PrintText("Speedster", Minutes, integer, decimal, 750, 50)
                        else -- Normal Ending (beat the game)
                            love.graphics.setColor(1, 1, 1)
                            love.graphics.draw(AssetEnding)
                            love.graphics.setColor(0, 0, 0)
                            PrintText("NormalTimer", Minutes, integer, decimal, 750, 50)
                        end
                    end
                else -- Normal Ending (beat the game)
                    love.graphics.setColor(1, 1, 1)
                    love.graphics.draw(AssetEnding)
                    love.graphics.setColor(0, 0, 0)
                    PrintText("Normal", Minutes, integer, decimal, 750, 50)
                end
            else
                -- Normal Gameplay
                if Map.currentLevel == 0 then
                    local CameraPosition = GetCameraPosition()
                    love.graphics.setBackgroundColor(0.6, 0.6, 0.5)
                    love.graphics.setColor(0.4, 0.4, 0.3)
                    Map.level:draw(-Camera.position.x + love.graphics.getWidth() / 2 - 12.5, -Camera.position.y)
                    DrawCamera()
                    DrawCheckpoint()
                    DrawMovingPlatforms()
                    DrawEnemies()
                    DrawPlayer()
                    if SpeedrunMode == true then
                        local timerPosition = vector2.new(CameraPosition.x + love.graphics.getWidth() / 4  , CameraPosition.y + 50)
                        love.graphics.draw(AssetTimerUI, timerPosition.x, timerPosition.y)
                        local textX = timerPosition.x + 22
                        local textY = timerPosition.y + 25
                        love.graphics.setColor(1, 1, 1)
                        love.graphics.print("Timer", textX, textY)
                        if Minutes < 10 then
                            love.graphics.printf("0"..Minutes, textX - 80, textY, 200, "right")
                        else
                            love.graphics.printf(Minutes, textX - 80, textY, 200, "right")
                        end
                        love.graphics.print(":", textX + 120, textY)
                        love.graphics.printf(tens, textX + 38, textY, 200, "center")
                        love.graphics.printf(units, textX + 57, textY, 200, "center")
                        love.graphics.print("." .. decimal, textX + 165, textY)
                    end
                else
                    local CameraPosition = GetCameraPosition()
                    love.graphics.setColor(1, 1, 1)
                    DrawMap(-Camera.position.x + love.graphics.getWidth() / 2 - 12.5, -Camera.position.y)
                    Map.level:draw(-Camera.position.x + love.graphics.getWidth() / 2 - 12.5, -Camera.position.y)
                    DrawCamera()
                    DrawCheckpoint()
                    DrawMovingPlatforms()
                    DrawEnemies()
                    DrawPlayer()
                    if SpeedrunMode == true then
                        local timerPosition = vector2.new(CameraPosition.x + love.graphics.getWidth() / 4  , CameraPosition.y + 50)
                        love.graphics.draw(AssetTimerUI, timerPosition.x, timerPosition.y)
                        local textX = timerPosition.x + 22
                        local textY = timerPosition.y + 25
                        love.graphics.setColor(1, 1, 1)
                        love.graphics.print("Timer", textX, textY)
                        if Minutes < 10 then
                            love.graphics.printf("0"..Minutes, textX - 80, textY, 200, "right")
                        else
                            love.graphics.printf(Minutes, textX - 80, textY, 200, "right")
                        end
                        love.graphics.print(":", textX + 120, textY)
                        love.graphics.printf(tens, textX + 38, textY, 200, "center")
                        love.graphics.printf(units, textX + 57, textY, 200, "center")
                        love.graphics.print("." .. decimal, textX + 165, textY)
                    end
                end
                if GameState == StatePaused then
                    PausedDraw()
                elseif GameState == StatePausedOptions then
                    PauseOptionsDraw()
                end
            end
        end
    end
end

function love.keypressed(key)
    if GameState == StateMainMenu then
        MenuKeyPressed(key)
    elseif GameState == StateOptions then
        OptionsKeyPressed(key)
    elseif GameState == StateGameplay then
        PlayerKeyPressed(key)
        SelectMap(key)
        if key == "escape" or key == "return" or key == "c" or key == "p" then
            if Player.finish == true or Player.lose == true then
                GameState = StateMainMenu
                FilthyCheater = false
            else
                GameState = StatePaused
            end
        elseif key == "r" then
            if love.keyboard.isDown("lshift") then
                StartGameplay()
            end
            if Player.finish == true then
                Map.currentLevel = 1
                Player.checkpoint = false
                ResetMap()
                SpeedrunTimer = 0
                Minutes = 0
                Player.win = false
                Player.finish = false
                if SpeedrunMode == false then
                    FilthyCheater = false
                end
            else
                Player.alive = false
                Player.reset = true
                ResetMap()
            end
        end
    elseif GameState == StatePaused then
        PausedKeyPressed(key)
    elseif GameState == StatePausedOptions then
        PauseOptionsKeyPressed(key)
    end
    if key == "m" then
        if Volume > 0 then
            Volume = 0
        else
            Volume = 1
        end
    end
end

function BeginContact(fixtureA, fixtureB, contact)
    PlayerBeginContact(fixtureA, fixtureB, contact)
end

function EndContact(fixtureA, fixtureB, contact)
    PlayerEndContact(fixtureA, fixtureB, contact)
end

function StartGameplay()
    if Map.currentLevel == 0 then
        Map.currentLevel = 0
    else
        Map.currentLevel = 1
    end
    Player.checkpoint = false
    Player.alive = true
    ResetMap()
    SpeedrunTimer = 0
    Minutes = 0
    Player.win = false
    Player.finish = false
    FilthyCheater = false
    Player.lose = false
    GameState = StateGameplay
end