local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Player variables;
local player = Players.LocalPlayer

-- Path to system;
local systems = ReplicatedStorage:WaitForChild("Systems")
local combatSystem = systems:WaitForChild("Combat")

-- Path to remotes;
local combatRemotes = combatSystem:WaitForChild("Remotes")

-- Path to modules;
local modules = ReplicatedStorage:WaitForChild("Modules")
local dataModules = modules:WaitForChild("Data")
local utilityModules = modules:WaitForChild("Utility")
local registries = utilityModules:WaitForChild("Registries")
local sharedModules = combatSystem:WaitForChild("Shared")

local triggerModules = script:WaitForChild("Triggers")
local conditionModules = script:WaitForChild("Conditions")
local modeModules = script:WaitForChild("Modes")

-- Modules;
local Dispatcher = require(utilityModules:WaitForChild("Dispatcher"))
local StyleRegistry = require(registries:WaitForChild("StyleRegistry"))
local Types = require(dataModules:WaitForChild("Types"))
local ActionRegistry = require(registries:WaitForChild("ActionRegistry"))
local CombatUtility = require(sharedModules:WaitForChild("CombatUtility"))

-- Types;
type HitJob = Types.HitJob

-- Tables;
local Triggers = {
	Marker = require(triggerModules:WaitForChild("Marker")),
	Signal = require(triggerModules:WaitForChild("Signal"))
}

local Conditions = {
	
}

local Modes = {
	Once = require(modeModules:WaitForChild("Once")),
	Continuous = require(modeModules:WaitForChild("Continuous"))
}

-- Controller;
local HitRegController = {
	Connections = {},
	ActiveJobs = {}
}

-- // Helper functions \\ --
local function GetHitRegs(s: string, t: string, a: string)
	local actionData = StyleRegistry.GetFightingTypeAction(s, t, a)
	if not actionData then return nil end
	
	return actionData.HitRegs
end

local function GetAbilityHitRegs(action: string)
	local actionData = ActionRegistry.GetActionConfig(action)
	if not actionData then return nil end
	
	return actionData.HitRegs
end

-- Runs the HitJob's given conditions
-- And returns a boolean if they all passed
local function RunConditions(job: HitJob)
	local modeData = job.Config.Mode
	local conditions = modeData.While

	if not conditions then return true end

	for _, condition in conditions do
		local Condition = Conditions[condition.Type]
		if not Condition then
			warn(`Failed to run condition {condition.Type} - No condition handler`)
			continue
		end

		local passed = Condition.Start(job)
		if not passed then return false end
	end

	return true
end

-- Runs the given hit mode
local function RunMode(job: HitJob)
	local modeData = job.Config.Mode
	
	local Mode = Modes[modeData.Type]
	if not Mode then
		warn(`Unknown mode: {modeData.Type}`)
		return
	end
	
	Mode.Start(
		job,
		function()
			return RunConditions(job)
		end
	)
end

-- Runs the given hit job
local function RunJob(job: HitJob)
	local triggerData = job.Config.Trigger
	
	local Trigger = Triggers[triggerData.Type]
	if not Trigger then
		warn(`Unknown hit trigger {triggerData.Type}`)
		return
	end
	
	Trigger.Start(
		job,
		HitRegController.ActiveJobs,
		function()
			RunMode(job)
		end
	)
end

-- // Module functions \\ --

-- Starts the controller
function HitRegController.Start()
	--listen to actions being fired and create hitjobs
	table.insert(HitRegController.Connections,
		Dispatcher.CombatActionFired:Connect(function(
			style: string, fType: string,
			actionName: string, actionType: string, context: string, revision: number
		)
			local hitRegs = GetHitRegs(style, fType, actionName)
			if not hitRegs then return end
			
			-- create a job for each hitreg and run it
			for _, reg in hitRegs do
				RunJob({
					Character = player.Character,
					Style = style,
					FightingType = fType,
					
					Action = actionName,
					Context = context,
					
					Revision = revision,
					Config = reg
				})
			end
		end)
	)
	
	-- register hit jobs when an ability is approved
	table.insert(HitRegController.Connections,
		Dispatcher.AbilityActivated:Connect(function(
			actionName: string, context: string, revision: number
		)
			local hitRegs = GetAbilityHitRegs(actionName)
			if not hitRegs then return end

			for _, reg in hitRegs do
				RunJob({
					Character = player.Character,
					Style = CombatUtility.GetFightingStyle(player.Character),
					FightingType = CombatUtility.GetFightingType(player.Character),

					Action = actionName,
					Context = context,
					
					Revision = revision,
					Config = reg
				})
			end
		end)
	)
	
	-- listen for hit registration signals
	table.insert(HitRegController.Connections,
		Dispatcher.HitRegSignal:Connect(function(
			actionName: string, revision: number, signalName: string
		)
			local jobs = HitRegController.ActiveJobs[revision]
			if not jobs then return end
			
			-- go through each job and run its hit registration
			-- if possible
			for i = #jobs, 1, -1 do
				local activeJob = jobs[i]
				local job = activeJob.Job
				local trigger = job.Config.Trigger

				if job.Action ~= actionName then continue end
				if trigger.Type ~= "Signal" then continue end
				if trigger.Name ~= signalName then continue end

				table.remove(jobs, i)
				activeJob.Callback()
			end
			
			-- clear from memory if no jobs left
			if #jobs == 0 then
				HitRegController.ActiveJobs[revision] = nil
			end
		end)
	)
	
	-- handle markers on marker reached
	table.insert(HitRegController.Connections,
		Dispatcher.ActionAnimationMarkerReached:Connect(function(
			marker: string, anim: string, revision: number
		)
			local jobs = HitRegController.ActiveJobs[revision]
			if not jobs then return end
			
			-- go through each active job in the revision
			-- and run their callback if the marker matches
			for i = #jobs, 1, -1 do
				local activeJob = jobs[i]
				local job = activeJob.Job
				
				local triggerData = job.Config.Trigger
				
				if triggerData.Type ~= "Marker" then continue end
				if triggerData.Marker ~= marker then continue end
				if job.Action ~= anim then continue end
				
				-- run the callback and clear the job
				activeJob.Callback()
				table.remove(jobs, i)
			end
			
			-- clear from memory completely if no jobs left
			if #HitRegController.ActiveJobs[revision] == 0 then
				HitRegController.ActiveJobs[revision] = nil
			end
		end)
	)
	
	-- handle the opponent hit signal
	table.insert(HitRegController.Connections,
		Dispatcher.OpponentHit:Connect(function(opponent: Model, job: HitJob)
			print(`Opponent hit: {opponent.Name}`)
			print(job)
			
			combatRemotes.OpponentHit:FireServer(opponent, job)
		end)
	)
end

function HitRegController.Terminate()
	for _, connection in HitRegController.Connections do
		connection:Disconnect()
	end
	
	table.clear(HitRegController.Connections)
end

return HitRegController