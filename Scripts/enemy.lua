local Enemy = {}

Enemy.sheet = nil
--Enemy Data
--If ever add new enemy, add to table below and to Combat.chart in combat.lua
--stored as string for rooms
--slime sprite not in sheet so it needs to be added and also then given the values for where to draw from
Enemy.types = {
    slime   = {
        name = "Slime", 
        health = 25, 
        damage = 3, 
        dropChance = 0.20,
        quadX = 164,
        quadY = 35,
        quadW = 80,
        quadH = 115,
     },
    balloon = {
        name = "Balloon",
        health = 15, 
        damage = 7, 
        dropChance = 0.20,
        quadX = 0,
        quadY = 0,
        quadW = 82,
        quadH = 128,
     },
    skeleton = {
        name = "Skeleton", 
        health = 20, 
        damage = 5, 
        dropChance = 0.20, 
        quadX = 83,
        quadY = 35,
        quadW = 80,
        quadH = 115,
    },
}

--cuts out the sprites for each enemy
function Enemy.loadSprites(sheetPath)
    Enemy.sheet = love.graphics.newImage(sheetPath or "assets/assets.png")
    local sheetW, sheetH = Enemy.sheet:getDimensions()

    for _, stats in pairs(Enemy.types) do
        stats.quad = love.graphics.newQuad(
            stats.quadX,
            stats.quadY,
            stats.quadW,
            stats.quadH,
            sheetW,
            sheetH
        )
    end
end

--makes a new enemy from a type name. This lets each enemy have its own health and damage values
function Enemy.new(typeName)
    local stats = Enemy.types[typeName]
    return {
        type = typeName,
        name = stats.name,
        health = stats.health,
        damage = stats.damage,
        dropChance = stats.dropChance,
        quad = stats.quad,
        -- screen position and clickable box size
        drawX = 0,
        drawY = 0,
        w = 64,
        h = 64,
    }
end

--random enemy
function Enemy.RandomEnemy()
    local names = {}
    for name, _ in pairs(Enemy.types) do
        table. insert(names, name)
    end
    return names [love.math.random(#names)]
end



return Enemy