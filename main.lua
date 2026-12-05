local Enemy = require("scripts.enemy")
local Player = require("scripts.player")
local Combat = require("scripts.combat")
local Dungeon = require("scripts.dungeon")
local DungeonRoom = require("scripts.dungeonroom")
local Screens = require("scripts.screens")
local roomfiller = require("scripts.roomfiller")


local tempMessage = "" --temporary message displayed to player
local player   -- player table


--game state. Theres "map" which is outside of battle, and "combat" which is inside battle

local state = "title"
local map = "map"
local combatphase = "action"

local tileSize = 9
local gridOffsetX = 265
local gridOffsetY = -60

local roomOffsetX = 0
local roomOffsetY = 80

local attackbutton
local healbutton
local startButton
local retryButton
local weaponSwitchButton

local doorUpperLeftButton
local doorUpperRightButton
local doorLowerLeftButton
local doorLowerRightButton
local goldPileButton

local goldPileX = 70 - 25 + 30 + 119
local goldPileY = 225 + 103 - 50 - 40 + 24

local doorUpperLeftX = 70 - 25 + 30
local doorUpperLeftY = 225 + 103

local doorUpperRightX = 225 - 25 + 96
local doorUpperRightY = 225 + 103

local doorLowerLeftX = 45 - 25 + 41
local doorLowerLeftY = 295 + 111

local doorLowerRightX = 250 - 25 + 85
local doorLowerRightY = 295 + 111

local playerDrawX, playerDrawY
local playerVelocityX, playerVelocityY
local playerTargetDrawX, playerTargetDrawY

local previousX, previousY
local roomPosX, roomPosY

local function makeButtons()
    local w, h = love.graphics.getWidth(), love.graphics.getHeight()
    attackbutton = {x = w / 2 - (130 / 2), y = (h / 2) - 150, w = 130, h = 45, label = "Attack"}
    healbutton = {x = 26, y = 851 - 100, w = 376, h = 80, label = ""}
    startButton = {x = w / 2 - 75, y = h / 2 + 20, w = 150, h = 50, label = "Start"}
    retryButton = {x = w / 2 - 75, y = h / 2 + 40, w = 150, h = 50, label = "Play Again"}

    doorUpperLeftButton = {x = roomOffsetX + 107 + 37, y = roomOffsetY + 154 + 50, w = 42 * 2, h = 106 * 2, label = ""}
    doorUpperRightButton = {x = roomOffsetX + 319 + 105, y = roomOffsetY + 154 + 50, w = 42 * 2, h = 106 * 2, label = ""}
    doorLowerLeftButton = {x = roomOffsetX + 40 + 37 - 24, y = roomOffsetY + 376 + 122, w = 89 * 2, h = 62 * 2, label = ""}
    doorLowerRightButton = {x = roomOffsetX + 317 + 105, y = roomOffsetY + 376 + 122, w = 89 * 2, h = 62 * 2, label = ""}

    goldPileButton = {x = roomOffsetX + 317 + 105 - 195, y = roomOffsetY + 376 + 122 - 121, w = 103 * 2, h = 71 * 2, label = ""}
    weaponSwitchButton = {x = 487, y = 783 - 100, w = 137, h = 152, label = ""}
end

local function inButton(btn, x, y)
    return x >= btn.x and x <= btn.x + btn.w and y >= btn.y and y <= btn.y + btn.h
end

function lerp(a, b, t)
    return a + (b - a) * t
end

local function drawButton(btn, enabled)
    if enabled then
        love.graphics.setColor(0, 150, 0)
        local mx, my = love.mouse.getPosition()
        if inButton(btn, mx, my) then
            love.graphics.setColor(0.988235, 0.729412, 0.011765)
        else
            love.graphics.setColor(0, 150, 0)
        end
    else
        love.graphics.setColor(0.5, 0.5, 0.5)
    end
    love.graphics.rectangle("line", btn.x, btn.y, btn.w, btn.h)
    love.graphics.printf(btn.label, btn.x, btn.y + btn.h / 2 - 7, btn.w, "center")
    love.graphics.setColor(1, 1, 1)
end

local currentEnemy -- self explanatory, the current enemy
local selectedEnemy = nil

local function isPointInEnemy(x, y, enemy)
    if not enemy or enemy.health <= 0 then
        return false
    end
    return x >= enemy.drawX and x <= enemy.drawX + enemy.w
       and y >= enemy.drawY and y <= enemy.drawY + enemy.h
end

local playerPos = { x = 11, y = 11 }

local function startCombat(enemyOrType)
    if type(enemyOrType) == "table" then
        currentEnemy = enemyOrType
    else
        currentEnemy = Enemy.new(enemyOrType)
    end
    tempMessage = "Here's a real high-class bout!"
    state = "combat"
    combatphase = "message"
end

local function lerpPlayerColor(t)
    t = math.max(0, math.min(1, t))

    return lerp(1, 0, t), lerp(0, 1, t), lerp(0, 0, t)
end

--this loads at boot (also for restarting)
function love.load()
    local w, h = love.graphics.getWidth(), love.graphics.getHeight()
    love.graphics.setBackgroundColor(0.05882352941, 0.05882352941, 0.05882352941, 1)

    love.graphics.setDefaultFilter("nearest", "nearest", 1)
    Screens.load()
    math.randomseed(os.time())
    Dungeon.generate(20)
    Enemy.loadSprites("Assets/Assets.png")
    roomfiller.populateDungeon(Dungeon, 11, 11)

    local startingRoom = Dungeon.getRoom(11, 11)
    playerPos = { x = 11, y = 11 }
    
    previousX = playerPos.x
    previousY = playerPos.y
    roomPosX = 0
    roomPosY = 0

    playerDrawX = 125 + 67
    playerDrawY = 230 + 56 + 50

    playerVelocityX = 0
    playerVelocityY = 0

    playerTargetDrawX = 125 + 67
    playerTargetDrawY = 230 + 56 + 50

    player = Player.new()
    currentEnemy = nil
    tempMessage = ""
    state = "title"
    titleImage = love.graphics.newImage("Assets/titlescreen.png")
    
    combatphase = "action"
    makeButtons()

    roomSprite = love.graphics.newImage("Assets/RoomSprite.png")
    doorUpperLeft = love.graphics.newImage("Assets/Door_UpperLeft.png")
    doorUpperRight = love.graphics.newImage("Assets/Door_UpperRight.png")
    doorLowerLeft = love.graphics.newImage("Assets/Door_LowerLeft.png")
    doorLowerRight = love.graphics.newImage("Assets/Door_LowerRight.png")
    doorUpperLeftLocked = love.graphics.newImage("Assets/Door_UpperLeft_Locked.png")
    doorUpperRightLocked = love.graphics.newImage("Assets/Door_UpperRight_Locked.png")
    doorLowerLeftLocked = love.graphics.newImage("Assets/Door_LowerLeft_Locked.png")
    doorLowerRightLocked = love.graphics.newImage("Assets/Door_LowerRight_Locked.png")
    playerSprite = love.graphics.newImage("Assets/player.png")
    playerSprite_UpperLeft = love.graphics.newImage("Assets/player_upper_left.png")
    playerSprite_UpperRight = love.graphics.newImage("Assets/player_upper_right.png")
    playerSprite_LowerLeft = love.graphics.newImage("Assets/player_lower_left.png")
    playerSprite_LowerRight = love.graphics.newImage("Assets/player_lower_right.png")
    playerSprite_GoldPile = love.graphics.newImage("Assets/player_goldpile.png")

    goldPile = love.graphics.newImage("Assets/GoldPile.png")

    cornerDecal_Upper = love.graphics.newImage("Assets/cornerDecal_Upper.png")
    cornerDecal_Lower = love.graphics.newImage("Assets/cornerDecal_Lower.png")
    
    healToken = love.graphics.newImage("Assets/heal_token.png")
    healthBar = love.graphics.newImage("Assets/health_bar.png")
    weaponIcon_Sword = love.graphics.newImage("Assets/weapon_icon_sword.png")
    weaponIcon_Spear = love.graphics.newImage("Assets/weapon_icon_spear.png")
    weaponIcon_Mace = love.graphics.newImage("Assets/weapon_icon_mace.png")

    playerState = "default"
    visualPlayerState = "default"

end

--this is for any animations or timers later on
function love.update(dt)
    local t = 1 - math.exp(-50 * dt)
    playerDrawX = lerp(playerDrawX, playerTargetDrawX, t)
    playerDrawY = lerp(playerDrawY, playerTargetDrawY, t)

    local currentRoom = Dungeon.getRoom(playerPos.x, playerPos.y)
    if currentRoom and currentRoom.enemies then
        for _, enemy in ipairs(currentRoom.enemies) do
            if enemy.shakeIntensity > 0 then
                enemy.shakeIntensity = enemy.shakeIntensity - 0.05
                if enemy.shakeIntensity < 0 then
                    enemy.shakeIntensity = 0
                end
            end
        end
    end

end

function love.draw()

    local w, h = love.graphics.getWidth(), love.graphics.getHeight()
    --this code clears any previous frames for when new frames are loaded.
    love.graphics.clear(0.05882352941, 0.05882352941, 0.05882352941, 1)
    love.graphics.setColor(1, 1, 1)

    if state == "title" then
        Screens.drawTitle(startButton, drawButton)
    elseif state == "gameover" then
        Screens.drawGameOver(tempMessage, retryButton, drawButton)
    else
        --love.graphics.setColor(0.2, 0.6, 0.1)
        love.graphics.setColor(1, 1, 1)
        --love.graphics.print("Doodle Dungeon", 1, 1)
        --love.graphics.print("Player HP: " .. player.health, 20, 20)
        --love.graphics.print("Weapon: " .. player.weapon.name, 20, 40)
        --love.graphics.print("Potions: ".. player.potions, 20, 60)
        --love.graphics.setColor(0, 150, 0)
        
        love.graphics.draw(roomSprite, roomOffsetX, roomOffsetY, 0, 2, 2)
        
        local roomUpperLeft = Dungeon.getRoom(playerPos.x - 1, playerPos.y)
        local roomUpperRight = Dungeon.getRoom(playerPos.x, playerPos.y - 1)
        local roomLowerLeft = Dungeon.getRoom(playerPos.x, playerPos.y + 1)
        local roomLowerRight = Dungeon.getRoom(playerPos.x + 1, playerPos.y)
        
        local mx, my = love.mouse.getPosition()
        
        love.graphics.draw(cornerDecal_Upper, 0, 0, 0, 2, 2)
        love.graphics.draw(cornerDecal_Lower, w - 20 * 2, h - 20 * 2, 0, 2, 2)

        
        love.graphics.setColor(1, 0, 0.18823529411)
        love.graphics.rectangle("fill", 23 + 80, (h - 20 - 45 * 2) + 38, player.health * 6, 26)
        
        love.graphics.setColor(1, 1, 1)

        local roomForWinTest = Dungeon.getRoom(playerPos.x, playerPos.y)
        local currentRoom = Dungeon.getRoom(playerPos.x, playerPos.y)
        if roomForWinTest then
            if roomForWinTest.isBossRoom then
                if inButton(goldPileButton, mx, my) and state == "map" then
                    love.graphics.setColor(0.988235, 0.729412, 0.011765)
                    playerState = "goldPile"
                    visualPlayerState = "goldPile"
                    playerTargetDrawX = goldPileX
                    playerTargetDrawY = goldPileY
                else
                    love.graphics.setColor(1, 1, 1)
                end
                love.graphics.draw(goldPile, roomOffsetX, roomOffsetY, 0, 2, 2)
            end
        end

        if roomUpperLeft then
            if inButton(doorUpperLeftButton, mx, my) and state == "map" and (not (roomfiller.hasLivingEnemies(currentRoom) and playerState ~= "lowerRight")) then
                love.graphics.setColor(0.988235, 0.729412, 0.011765)
                playerTargetDrawX = doorUpperLeftX
                playerTargetDrawY = doorUpperLeftY
                if not roomfiller.hasLivingEnemies(currentRoom) then
                    playerState = "upperLeft"
                end
                visualPlayerState = "upperLeft"
            else
                love.graphics.setColor(1, 1, 1)
            end
            if (roomfiller.hasLivingEnemies(currentRoom) and playerState ~= "lowerRight") then
                love.graphics.draw(doorUpperLeftLocked, roomOffsetX, roomOffsetY, 0, 2, 2)
            else
                love.graphics.draw(doorUpperLeft, roomOffsetX, roomOffsetY, 0, 2, 2)
            end
        end
        
        if roomUpperRight then
            if inButton(doorUpperRightButton, mx, my) and state == "map" and (not (roomfiller.hasLivingEnemies(currentRoom) and playerState ~= "lowerLeft")) then
                love.graphics.setColor(0.988235, 0.729412, 0.011765)
                playerTargetDrawX = doorUpperRightX
                playerTargetDrawY = doorUpperRightY
                if not roomfiller.hasLivingEnemies(currentRoom) then
                    playerState = "upperRight"
                end
                visualPlayerState = "upperRight"
            else
                love.graphics.setColor(1, 1, 1)
            end
            if (roomfiller.hasLivingEnemies(currentRoom) and playerState ~= "lowerLeft") then
                love.graphics.draw(doorUpperRightLocked, roomOffsetX, roomOffsetY, 0, 2, 2)
            else
                love.graphics.draw(doorUpperRight, roomOffsetX, roomOffsetY, 0, 2, 2)
            end
        end
        
        if roomLowerLeft then
            if inButton(doorLowerLeftButton, mx, my) and state == "map" and (not (roomfiller.hasLivingEnemies(currentRoom) and playerState ~= "upperRight")) then
                love.graphics.setColor(0.988235, 0.729412, 0.011765)
                playerTargetDrawX = doorLowerLeftX
                playerTargetDrawY = doorLowerLeftY
                if not roomfiller.hasLivingEnemies(currentRoom) then
                    playerState = "lowerLeft"
                end
                visualPlayerState = "lowerLeft"
            else
                love.graphics.setColor(1, 1, 1)
            end
            if (roomfiller.hasLivingEnemies(currentRoom) and playerState ~= "upperRight") then
                love.graphics.draw(doorLowerLeftLocked, roomOffsetX, roomOffsetY, 0, 2, 2)
            else
                love.graphics.draw(doorLowerLeft, roomOffsetX, roomOffsetY, 0, 2, 2)
            end
        end
        
        if roomLowerRight then
            if inButton(doorLowerRightButton, mx, my) and state == "map" and (not (roomfiller.hasLivingEnemies(currentRoom) and playerState ~= "upperLeft")) then
                love.graphics.setColor(0.988235, 0.729412, 0.011765)
                playerTargetDrawX = doorLowerRightX
                playerTargetDrawY = doorLowerRightY
                if not roomfiller.hasLivingEnemies(currentRoom) then
                    playerState = "lowerRight"
                end
                visualPlayerState = "lowerRight"
            else
                love.graphics.setColor(1, 1, 1)
            end
            if (roomfiller.hasLivingEnemies(currentRoom) and playerState ~= "upperLeft") then
                love.graphics.draw(doorLowerRightLocked, roomOffsetX, roomOffsetY, 0, 2, 2)
            else
                love.graphics.draw(doorLowerRight, roomOffsetX, roomOffsetY, 0, 2, 2)
            end
        end

        

        if inButton(healbutton, mx, my) then
            love.graphics.setColor(0.988235, 0.729412, 0.011765)
        else
            love.graphics.setColor(1, 1, 1)
        end
        for i = 0, player.potions - 1 do
            love.graphics.draw(healToken, 23 + 80 + i * 32, h - 20 - 4 - 45 * 2, 0, 2, 2)
        end
        love.graphics.draw(healthBar, 23, h - 20 - 45 * 2, 0, 2, 2)

        if inButton(weaponSwitchButton, mx, my) then
            love.graphics.setColor(0.988235, 0.729412, 0.011765)
        else
            love.graphics.setColor(1, 1, 1)
        end

        if player.weapon.name == "Sword" then
            love.graphics.draw(weaponIcon_Sword, w - 20 - 72 * 2, h - 20 - 74 * 2, 0, 2, 2)
        elseif player.weapon.name == "Mace" then
            love.graphics.draw(weaponIcon_Mace, w - 20 - 72 * 2, h - 20 - 74 * 2, 0, 2, 2)
        else
            love.graphics.draw(weaponIcon_Spear, w - 20 - 72 * 2, h - 20 - 74 * 2, 0, 2, 2)
        end
        
        love.graphics.setColor(1, 1, 1)

        --checks room for if it has enemies inside it.  has fail safe of filling a blank square if enemy sheet does not exist
        
        if currentRoom and currentRoom.enemies then
            for _, enemy in ipairs(currentRoom.enemies) do
                if enemy.health > 0 then
                    if Enemy.sheet and enemy.quad then
                        local _, _, qw, qh = enemy.quad:getViewport()
                        local scale = math.min(enemy.w / qw, enemy.h / qh)
                        if isPointInEnemy(mx, my, enemy) and state == "map" then
                            love.graphics.setColor(0.988235, 0.729412, 0.011765)
                        elseif state == "combat" and currentEnemy == enemy then
                            love.graphics.setColor(1, 0, 0.2)
                        else
                            love.graphics.setColor(1, 1, 1)
                        end
                        enemy.shakeOffsetX = (math.random() * 2 - 1) * enemy.shakeIntensity
                        enemy.shakeOffsetY = (math.random() * 2 - 1) * enemy.shakeIntensity
                        love.graphics.draw(Enemy.sheet, enemy.quad, enemy.drawX + enemy.shakeOffsetX, enemy.drawY + enemy.shakeOffsetY, 0, 2, 2)
                    else
                        love.graphics.setColor(0.85, 0.25, 0.25)
                        love.graphics.rectangle("fill", enemy.drawX, enemy.drawY, enemy.w, enemy.h)
                    end

                    love.graphics.setColor(1, 1, 1)
                    love.graphics.printf(enemy.name .. "\n" .. enemy.health .. " HP", enemy.drawX - 15, enemy.drawY - 28, enemy.w + 30, "center")
                end
            end
        end
        
        love.graphics.setColor(0, 150, 0)

        local pR, pG, pB = lerpPlayerColor(player.health / 50)
        
        love.graphics.setColor(pR, pG, pB)

        if visualPlayerState == "upperLeft" then
            love.graphics.draw(playerSprite_UpperLeft, playerDrawX + roomOffsetY, playerDrawY + roomOffsetY, 0, 2, 2)
        elseif visualPlayerState == "upperRight" then
            love.graphics.draw(playerSprite_UpperRight, playerDrawX + roomOffsetY, playerDrawY + roomOffsetY, 0, 2, 2)
        elseif visualPlayerState == "lowerLeft" then
            love.graphics.draw(playerSprite_LowerLeft, playerDrawX + roomOffsetY, playerDrawY + roomOffsetY, 0, 2, 2)
        elseif visualPlayerState == "lowerRight" then
            love.graphics.draw(playerSprite_LowerRight, playerDrawX + roomOffsetY, playerDrawY + roomOffsetY, 0, 2, 2)
        elseif visualPlayerState == "goldPile" then
            love.graphics.draw(playerSprite_GoldPile, playerDrawX + roomOffsetY, playerDrawY + roomOffsetY, 0, 2, 2)
        else
            love.graphics.draw(playerSprite, playerDrawX + roomOffsetY, playerDrawY + roomOffsetY, 0, 2, 2)
        end
            
        --drawButton(doorLowerLeftButton)
        --drawButton(doorLowerRightButton)
        --drawButton(doorUpperLeftButton)
        --drawButton(doorUpperRightButton)
        --drawButton(goldPileButton)
        --drawButton(weaponSwitchButton)
        --drawButton(healbutton)

        love.graphics.setColor(0, 150, 0)
    
        if state == "map" then

            love.graphics.push()
            love.graphics.translate(gridOffsetX, gridOffsetY)
            love.graphics.scale(1.0, 0.5)
            love.graphics.rotate(math.pi / 4)
            
            love.graphics.setLineWidth(3)

            for x = 1, Dungeon.size do
                for y = 1, Dungeon.size do
                    local room = Dungeon.getRoom(x, y)

                    if room then
                        local rx = gridOffsetX + (x - 1) * tileSize
                        local ry = gridOffsetY + (y - 1) * tileSize

                        local r, g, b = room:getColor()
                        love.graphics.setColor(r, g, b)
                        if (r == 1) then
                            love.graphics.setColor(r, g, b)
                            love.graphics.rectangle("fill", rx, ry, tileSize, tileSize)
                            love.graphics.setColor(0.25, 0.25, 0.25)
                            love.graphics.rectangle("line", rx, ry, tileSize, tileSize)
                        else 
                            love.graphics.rectangle("line", rx, ry, tileSize, tileSize)
                        end
                    end
                end
            end

            
            love.graphics.setColor(0, 1, 0)
            love.graphics.rectangle("fill", gridOffsetX + (playerPos.x - 1) * tileSize, gridOffsetY + (playerPos.y - 1) * tileSize, tileSize, tileSize)
            
            love.graphics.setColor(0.25, 0.25, 0.25)
            love.graphics.rectangle("line", gridOffsetX, gridOffsetY, Dungeon.size * tileSize, Dungeon.size *tileSize)
            
            love.graphics.pop()
        elseif state == "combat" then
            love.graphics.print(currentEnemy.name .. " HP: " .. currentEnemy.health, 20,80)
            local action = combatphase == "action"
            drawButton(attackbutton, action)

            if combatphase == "message" then
                love.graphics.print("Click to continue", 340, attackbutton.y + 18)
            end
        end
        
        --drawButton(healbutton, player.potions > 0)

        love.graphics.setColor(0.2, 0.6, 0.1)
        love.graphics.print (tempMessage, 20, 120)

    end
end

function love.keypressed(key)
end

function love.mousepressed(x, y, button)
    if state == "title" then
        if inButton(startButton, x, y) then
            state = "map"
            tempMessage = ""
        end
    elseif state == "map" then
        local currentRoom = Dungeon.getRoom(playerPos.x, playerPos.y)
        if currentRoom and currentRoom.enemies then
            for _, enemy in ipairs(currentRoom.enemies) do
                if isPointInEnemy(x, y, enemy) then
                    startCombat(enemy)
                    combatphase = "action"
                    tempMessage = ""
                    return
                end
            end
        end
    elseif combatphase == "action" then
        if inButton(attackbutton, x, y) then
            tempMessage = Combat.CycleTurn(player, currentEnemy)
            combatphase = "message"
        elseif inButton(healbutton, x, y) and player.potions > 0 then
            tempMessage = Combat.healTurn(player, currentEnemy)
            combatphase = "message"
        end

        if player.health <= 0 then
            state = "gameover"
        elseif currentEnemy.health <= 0 then
            state = "map"
            tempMessage = ""
        else
            combatphase = "action"
        end

        if inButton(weaponSwitchButton, x, y) then
            if player.weapon.name == "Sword" then
                player.weapon = Player.weapons.mace
            elseif player.weapon.name == "Mace" then
                player.weapon = Player.weapons.spear
            else
                player.weapon = Player.weapons.sword
            end
        end

    elseif state == "gameover" then
        if inButton(retryButton, x, y) then
            love.event.quit("restart")
        end
    end

    local newX, newY = playerPos.x, playerPos.y
    local currentRoom = Dungeon.getRoom(playerPos.x, playerPos.y)
    --if roomfiller.hasLivingEnemies(currentRoom) then
    if false then
        statusMessage = "Defeat all enemies in the room before leaving!"
        return
    else   
        if state == "map" then
            previousX = playerPos.x;
            previousY = playerPos.y;
        
            local w, h = love.graphics.getWidth(), love.graphics.getHeight()
            if inButton(doorUpperLeftButton, x, y) and (not (roomfiller.hasLivingEnemies(currentRoom) and playerState ~= "lowerRight")) then
                newX = newX - 1
                playerDrawX = doorLowerRightX
                playerDrawY = doorLowerRightY
                playerTargetDrawX = doorLowerRightX
                playerTargetDrawY = doorLowerRightY
                love.mouse.setPosition(w / 2, h / 2 + 175)
            elseif inButton(doorUpperRightButton, x, y) and (not (roomfiller.hasLivingEnemies(currentRoom) and playerState ~= "lowerLeft")) then
                newY = newY - 1
                playerDrawX = doorLowerLeftX
                playerDrawY = doorLowerLeftY
                playerTargetDrawX = doorLowerLeftX
                playerTargetDrawY = doorLowerLeftY
                love.mouse.setPosition(w / 2, h / 2 + 175)
            elseif inButton(doorLowerLeftButton, x, y) and (not (roomfiller.hasLivingEnemies(currentRoom) and playerState ~= "upperRight")) then
                newY = newY + 1
                playerDrawX = doorUpperRightX
                playerDrawY = doorUpperRightY
                playerTargetDrawX = doorUpperRightX
                playerTargetDrawY = doorUpperRightY
                love.mouse.setPosition(w / 2, h / 2 + 175)
            elseif inButton(doorLowerRightButton, x, y) and (not (roomfiller.hasLivingEnemies(currentRoom) and playerState ~= "upperLeft")) then
                newX = newX + 1
                playerDrawX = doorUpperLeftX
                playerDrawY = doorUpperLeftY
                playerTargetDrawX = doorUpperLeftX
                playerTargetDrawY = doorUpperLeftY
                love.mouse.setPosition(w / 2, h / 2 + 175)
            end
        
            local targetRoom = Dungeon.getRoom(newX, newY)
            if targetRoom then
                playerPos.x, playerPos.y = newX, newY
            end

            if targetRoom then
                if targetRoom.isBossRoom then
                    if inButton(goldPileButton, x, y) then
                        state = "gameover"
                        tempMessage = "You win!"
                    end
                end
            end

            if inButton(weaponSwitchButton, x, y) then
                if player.weapon.name == "Sword" then
                    player.weapon = Player.weapons.mace
                elseif player.weapon.name == "Mace" then
                    player.weapon = Player.weapons.spear
                else
                    player.weapon = Player.weapons.sword
                end
            end

            if inButton(healbutton, x, y) and player.potions > 0 then
                tempMessage = Combat.usePotion(player)
                combatphase = "message"
            end
        end
    end
end