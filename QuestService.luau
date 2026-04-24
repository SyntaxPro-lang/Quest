local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local QuestService = {}

local Networking = require(ReplicatedStorage.Packages.Networking)
local QuestClass = require(ServerScriptService.Server.Classes.QuestClass)
local Data = require(ServerScriptService.Server.Data)
local QuestsData = require(ReplicatedStorage.Shared.QuestsData)

local ActiveQuests = {}

function QuestService:LoadPlayer(player)
	local profile = Data.Get(player)
	local savedQuests = profile.Data.DailyQuests

	ActiveQuests[player] = {}

	for questID, savedData in pairs(savedQuests) do
		local definition = QuestsData[questID]
		local quest = QuestClass.new(player, definition)

		quest.Progress = savedData.Progress
		quest.Completed = savedData.Completed

		ActiveQuests[player][questID] = quest
	end
end

function QuestService:Cleanup(player: Player)
	if ActiveQuests[player] then
		ActiveQuests[player] = nil
	end
end

function QuestService:CreateQuest(player, questID)
	local profile = Data.Get(player)

	profile.Data.DailyQuests = profile.Data.DailyQuests or {}

	if profile.Data.DailyQuests[questID] then
		return
	end

	local definition = QuestsData[questID]
	local quest = QuestClass.new(player, definition)

	ActiveQuests[player] = ActiveQuests[player] or {}
	ActiveQuests[player][questID] = quest

	profile.Data.DailyQuests[questID] = quest:Serialize()

	return quest
end

function QuestService:RefreshDailyQuests(player)
	local profile = Data.Get(player)
	if not profile then
		return
	end

	profile.Data.DailyQuests = {}
	ActiveQuests[player] = {}
	Networking.server:Send(player, "DataUpdate", profile.Data)

	self:CreateQuest(player, 2)
	self:CreateQuest(player, 1)

	profile.Data.dailyTasksTime = os.time()

	Networking.server:Send(player, "DataUpdate", profile.Data)
end

function QuestService:GetQuest(player, questID: number)
	local profile = Data.Get(player)
	return profile.Data.DailyQuests[questID]
end

function QuestService:AddProgress(player, questType, amount)
	local playerQuests = ActiveQuests[player]
	if not playerQuests then
		return false
	end

	for questID, questObject in pairs(playerQuests) do
		if questObject.Type == questType then
			questObject:AddProgress(amount)

			local profile = Data.Get(player)
			profile.Data.DailyQuests[questID] = questObject:Serialize()
		end
	end

	Networking.server:Send(player, "DataUpdate", Data.Get(player).Data)
	return true
end

return QuestService
