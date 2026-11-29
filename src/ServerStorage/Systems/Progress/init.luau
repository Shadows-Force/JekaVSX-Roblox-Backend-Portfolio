local module = {}

local registered = {}

local RS = game:GetService("ReplicatedStorage")
local PlayerState = require(RS[".cealshell"].src.PlayerState.PlayerStateServer)

local validateList = {
	["OnChange"] = function(func)
		if typeof(func) ~= "function" then
			warn("[Progress] OnChange must be a function")
			return false
		end
	end,
}

type ChangeCallback = (new: number, old: number) -> ()

local function getMethods(name)
	return require(script.Methods[name])
end

local function call(new, old, callbacks)
	for _, callback in callbacks do
		task.defer(callback, new, old)
	end
end

-- Default methods

function module:Set()
	self.amount = math.min(self.amount, self.mv)

	if not PlayerState.SetPath(self.plr, `progress.{self.path}`, self.amount) then
		return false
	end
	
	call(self.amount, self.cv, self.callbacks)
	
	return true
end

function module:Increment()
	assert(self.amount > 0, `{self.id} only accepts minimum 1 or more values`)

	local reside = math.max(0, self.cv + self.amount - self.mv)
	self.amount -= reside

	if self.amount <= 0 then
		return false
	end

	if not PlayerState.Increment(self.plr, `progress.{self.path}`, self.amount) then
		return false
	end

	call(self.cv + self.amount, self.cv, self.callbacks)
	
	return true
end

function module:Decrement()
	assert(self.amount > 0, `{self.name} only accepts minimum 1 or more values`)

	if self.cv <= 0 then
		return false
	end

	self.amount = math.min(self.amount, self.cv)

	if not PlayerState.Decrement(self.plr, `progress.{self.path}`, self.amount) then
		return false
	end
	
	call(self.cv - self.amount, self.cv, self.callbacks)
	
	return true
end

function module:OnChange(func: ChangeCallback)
	table.insert(self.callbacks, func)
end

-- Registration

function module.Register(plr, id, path)
	local methods = getMethods(id)

	local instance = {
		plr = plr,
		path = path,
		id = id,

		reside = 0,
		cv = 0,
		mv = 0,
		amount = 0,
		
		callbacks = {},
	}

	local metatable = setmetatable(instance, {
		__index = function(instance, key)
			local custom = methods[key]
			local default = module[key]

			return function(first, second)
				local amount = first == instance and second or first
				
				if validateList[key] then
					validateList[key](amount)
				else
					assert(
						type(amount) == "number" and amount >= 0,
						`{id} only accepts non-negative values`
					)
					instance.cv = PlayerState.GetPath(plr, `progress.{path}`) or 0
					instance.mv = methods.getMaxValue and methods.getMaxValue(plr) or math.huge
					instance.amount = amount
				end

				local parent = function()
					return default(instance, amount or nil)
				end

				if custom then
					return custom(instance, parent)
				end

				return parent()
			end
		end,
	})

	registered[plr] = registered[plr] or {}
	registered[plr][id] = metatable

	return metatable
end

-- Get registered instance

function module.Get(plr, id)
	return registered[plr] and registered[plr][id]
end

function module.GetList(plr)
	return registered[plr]
end

function module.Remove(plr, id)
	if not registered[plr] then return end
	registered[plr][id] = nil
end

function module.RemoveAll(plr)
	registered[plr] = nil
end

return module
