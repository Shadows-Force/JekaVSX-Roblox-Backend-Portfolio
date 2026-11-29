local module = {}

local RS = game:GetService("ReplicatedStorage")
local src = RS[".cealshell"].src
local PlayerState = require(src.PlayerState.PlayerStateServer)

function module.getMaxValue(plr)
	local level = PlayerState.GetPath(plr, "progress.level")
	return math.floor(100 * level ^ 1.5)
end

function module:Increment(parentFunct)
	local reside = math.max(0, self.cv + self.amount - self.mv)
	self.reside += reside
	return parentFunct()
end

return module
