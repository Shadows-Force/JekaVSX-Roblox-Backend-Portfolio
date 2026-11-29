local module = {}

local maxLevel = 200

function module.getMaxValue()
	return maxLevel
end

function module:Set(parentFunct)
	self.amount = math.max(1, self.amount)
	return parentFunct()
end

function module:Decrement(parentFunct)
	self.amount = math.min(self.amount, self.cv - 1)

	if self.amount <= 0 then
		return false
	end

	return parentFunct()
end

return module
