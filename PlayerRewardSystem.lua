-- PlayerRewardSystem.lua
-- Author: (your name)
-- Description: Gives players random rewards over time and saves progress.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local rewardStore = DataStoreService:GetDataStore("PlayerRewardData")

-- CONFIGURATION
local REWARD_INTERVAL = 10 -- seconds
local REWARD_AMOUNT = {min = 10, max = 50}

-- Utility function
local function randomReward()
	return math.random(REWARD_AMOUNT.min, REWARD_AMOUNT.max)
end

-- Function to safely load player data
local function loadData(player)
	local success, data = pcall(function()
		return rewardStore:GetAsync(player.UserId)
	end)
	if success and data then
		return data
	else
		return {Coins = 0}
	end
end

-- Function to save player data
local function saveData(player, data)
	pcall(function()
		rewardStore:SetAsync(player.UserId, data)
	end)
end

-- Handle player join
Players.PlayerAdded:Connect(function(player)
	local data = loadData(player)

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = data.Coins
	coins.Parent = leaderstats

	print("[✅] Loaded data for " .. player.Name)

	-- Start giving rewards
	task.spawn(function()
		while player and player.Parent == Players do
			task.wait(REWARD_INTERVAL)
			local reward = randomReward()
			coins.Value += reward
			print(string.format("[💰] %s received %d coins! Total: %d", player.Name, reward, coins.Value))
		end
	end)
end)

-- Handle player leaving
Players.PlayerRemoving:Connect(function(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local coins = leaderstats:FindFirstChild("Coins")
		if coins then
			saveData(player, {Coins = coins.Value})
			print("[💾] Saved data for " .. player.Name)
		end
	end
end)

print("[⚙️] Pla
