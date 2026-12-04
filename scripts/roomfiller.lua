--ai asssisted code.  helped with explanations and iteration

local Enemy = require("scripts.enemy")

local RoomPopulator = {}

-- Returns true if at least one enemy in the room still has health > 0
function RoomPopulator.hasLivingEnemies(room)
    if not room or not room.enemies then
        return false
    end
    for _, enemy in ipairs(room.enemies) do
        if enemy.health > 0 then
            return true
        end
    end
    return false
end

-- Populates a single DungeonRoom with enemies
function RoomPopulator.populateRoom(room, isStartRoom)
    room.enemies = {}
--this part here just stops the starting room from having a monster
    if isStartRoom then
        return
    end

    if not room.isBossRoom then
        -- 75% chance for a room to have enemies 1 or 2 
        if love.math.random() < 0.75 then
            local count = (love.math.random() < 0.35) and 2 or 1
            for i = 1, count do
                local enemy = Enemy.new(Enemy.RandomEnemy())
                --this is the display code for the enemies should be able to be changed
                enemy.drawX = 210 + (i - 1) * 140
                enemy.drawY = 350
                enemy.w = Enemy.types[enemy.type].quadW * 2
                enemy.h = Enemy.types[enemy.type].quadH * 2
                table.insert(room.enemies, enemy)
            end
        end
    end
end

-- loops through every generated room in Dungeon.grid and populates it
function RoomPopulator.populateDungeon(dungeon, startX, startY)
    for x = 1, dungeon.size do
        for y = 1, dungeon.size do
            local room = dungeon.getRoom(x, y)
            if room then
                local isStart = (x == startX and y == startY)
                RoomPopulator.populateRoom(room, isStart)
            end
        end
    end
end

return RoomPopulator