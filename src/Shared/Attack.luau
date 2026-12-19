-- The ground combat state

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Path to modules;
local modules = ReplicatedStorage:WaitForChild("Modules")
local dataModules = modules:WaitForChild("Data")
local utilityModules = modules:WaitForChild("Utility")

-- Modules;
local Types = require(dataModules:WaitForChild("Types"))
local Handlers = require(script:WaitForChild("Handlers"))
local Dispatcher = require(utilityModules:WaitForChild("Dispatcher"))
local AttemptHandlers = require(script:WaitForChild("AttemptHandlers"))

-- Types;
type AttackState = Types.AttackState

-- Attack;
local Attack = {}
local BlockField = {
	GracePeriod = "GracePeriodBlocked",
	PerfectStrike = "PerfectStrikeBlocked",
}

-- Creates a new attack state
function Attack.Create(): AttackState
	return {
		Revision = 0,
		Phase = "Idle",

		Light = 0,
		Finisher = 0,
		PerfectStrike = 0,

		PendingPeriod = nil,

		GracePeriodBlocked = false,
		PerfectStrikeBlocked = false,
	}
end

-- Resets the attack state
function Attack.Reset(state: AttackState)
	state.Revision += 1
	state.Phase = "Idle"

	state.Light = 0
	state.Finisher = 0
	state.PerfectStrike = 0

	state.CurrentAttack = nil
	state.PendingPeriod = nil

	state.GracePeriodBlocked = false
	state.PerfectStrikeBlocked = false
	
	--print(`Attack state reset: `)
	--print(state)
end

-- Gets the attack animation name from the attack state
function Attack.GetAttackName(state: AttackState): string
	return `Attack_{state.Light}_{state.Finisher}_{state.PerfectStrike}`
end

-- Sets the attack phase
function Attack.SetPhase(state: AttackState, phase: string)
	state.Phase = phase
	Dispatcher.PhaseChanged:Fire(phase, state)
	--print(`Attack phase set to: {phase}`)
end

function Attack.Begin(state, attackName: string, periodData)
	state.Revision += 1

	state.CurrentAttack = attackName
	state.Phase = "Attacking"

	state.PendingPeriod = if periodData then periodData.Type else nil
	state.GracePeriodBlocked = false
	state.PerfectStrikeBlocked = false

	return state.Revision
end

-- Clears pending period and enters recovery phase
function Attack.Finish(state: AttackState)
	state.PendingPeriod = nil
	Attack.SetPhase(state, "Recovery")
end

-- Name says everything
function Attack.GetNextAttackName(state, actionName: string)
	local actionHandlers = Handlers[actionName]
	if not actionHandlers then return nil end

	local Handler = actionHandlers[state.Phase]
	if not Handler then return nil end

	local preview = table.clone(state)

	Handler(preview)
	return Attack.GetAttackName(preview)
end

-- Attempts to open the marker period (e.g. GracePeriod)
function Attack.OpenPeriod(state, period: string)
	if state.PendingPeriod ~= period then return "Unexpected" end

	state.PendingPeriod = nil
	local blockField = BlockField[period]
	
	-- if the state is blocked, then period isn't allowed to open
	if blockField and state[blockField] then
		return "Blocked"
	end

	Attack.SetPhase(state, period)

	return "Opened"
end

-- Handles the attack state based on the given phase,
-- returning a boolean indicating if the action was processed or not
function Attack.Handle(state: AttackState, action: string)
	local actionHandlers = Handlers[action]
	if not actionHandlers then return false end
	
	local Handler = actionHandlers[state.Phase]
	if not Handler then return end
	
	Handler(state)
	
	return true
end

-- Handles the attack based on the given reason as to why the
-- attack didn't go through (wasn't validated by ActionValidator)
function Attack.HandleAttempt(state: AttackState, actionName: string, reason: string)
	local actionHandlers = AttemptHandlers[actionName]
	if not actionHandlers then return false end

	local Handler = actionHandlers[reason]
	if not Handler then return false end

	return Handler(state)
end

return Attack