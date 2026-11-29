local DungeonRoom = {}
DungeonRoom.__index = DungeonRoom

function DungeonRoom.new(x,y,isBossRoom)
	local self = setmetatable({}, DungeonRoom)
	self.x = x
	self.y = y
	self.isBossRoom = isBossRoom or false
	return self
end

function DungeonRoom:getColor()
	if self.isBossRoom then
		return 1, 0.2, 0.1
	else
		return 0.25, 0.25, 0.25
	end
end

return DungeonRoom