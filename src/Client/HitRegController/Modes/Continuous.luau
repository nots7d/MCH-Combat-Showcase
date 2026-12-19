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

-- Continuous;
local Continuous = {}

function Continuous.Close(job: HitJob)
	job.Active = false
end

function Continuous.Start(job: HitJob, EvaluateConditions: () -> boolean)
	local registrationConfig = job.Config.Registration
	local Registrator = HitRegistrator[registrationConfig.Type]
	
	local modeConfig = job.Config.Mode
	local interval: number = modeConfig.Interval
	local duration: number = modeConfig.Duration
	
	if not Registrator then
		warn(`Failed to handle hit registration: {registrationConfig.Type} is invalid.`)
		return
	end
	
	job.Active = true
	
	local elapsed = 0
	while task.wait(interval) do
		if not job.Active then break end
		if elapsed >= duration then break end
		
		EvaluateConditions()
		elapsed += interval
		
		local opponentHit, opponent = Registrator(job.Character, registrationConfig)
		if not opponentHit then continue end
		
		Dispatcher.OpponentHit:Fire(opponent, job)
		if modeConfig.BreakOnHit then break end
	end
end

return Continuous