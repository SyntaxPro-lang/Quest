local Quest = {}
Quest.__index = Quest

function Quest.new(player, data)
	local self = setmetatable({}, Quest)
	self.Player = player
	self.ID = data.ID
	self.Name = data.Name
	self.Goal = data.Goal
	self.Reward = data.Reward
	self.Type = data.Type
	self.Progress = 0
	self.Completed = false

	return self
end

function Quest.fromProfile(player, definition, savedData)
	local self = setmetatable({}, Quest)

	self.Player = player
	self.ID = definition.ID
	self.Name = definition.Name
	self.Goal = definition.Goal
	self.Type = definition.Type

	self.Progress = savedData.Progress or 0
	self.Completed = savedData.Completed or false

	return self
end

function Quest:AddProgress(amount: number)
	if self.Completed then
		return
	end
	self.Progress += amount
	if self.Progress >= self.Goal then
		self:Complete()
	end
end

function Quest:Complete()
	self.Completed = true
end

function Quest:Serialize()
    return {
        ID = self.ID,
        Progress = self.Progress,
        Completed = self.Completed
    }
end

return Quest
