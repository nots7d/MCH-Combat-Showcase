local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Path to system;
local systems = ReplicatedStorage:WaitForChild("Systems")
local combatSystem = systems:WaitForChild("Combat")

-- Path to modules;
local modules = ReplicatedStorage:WaitForChild("Modules")
local dataModules = modules:WaitForChild("Data")
local sharedModules = combatSystem:WaitForChild("Shared")
local utilityModules = modules:WaitForChild("Utility")

-- Modules;
local Types = require(dataModules:WaitForChild("Types"))
local HitRegistrator = require(sharedModules:WaitForChild("HitRegistrator"))
local Dispatcher = require(utilityModules:WaitForChild("Dispatcher"))

-- Types;
type HitJob = Types.HitJob

-- Once;
local Once = {}

function Once.Start(job: HitJob)
	--print("HIT", job.Action)
	--print(job.Config)
	
	local registrationConfig = job.Config.Registration
	local Registrator = HitRegistrator[registrationConfig.Type]
	if not Registrator then
		warn(`Failed to handle hit registration: {registrationConfig.Type} is invalid.`)
		return
	end
	
	local opponentHit, opponent = Registrator(job.Character, registrationConfig)
	if not opponentHit then return end
	
	Dispatcher.OpponentHit:Fire(opponent, job)
end

return Once