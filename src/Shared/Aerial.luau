local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Path to modules;
local modules = ReplicatedStorage:WaitForChild("Modules")
local dataModules = modules:WaitForChild("Data")
local utilityModules = modules:WaitForChild("Utility")

-- Modules;
local Types = require(dataModules:WaitForChild("Types"))
local Dispatcher = require(utilityModules:WaitForChild("Dispatcher"))
local Handlers = require(script:WaitForChild("Handlers"))
local AttemptHandlers = require(script:WaitForChild("AttemptHandlers"))

-- Modules;
local Types = require(dataModules:WaitForChild("Types"))

-- Types;
type AerialState = Types.AerialState

-- Aerial state;
local Aerial = {}

-- Creates and returns a new AerialState
function Aerial.Create(): AerialState
	return {
		Active = false,
		Phase = "Grounded",
		Revision = 0,
		
		Entry = nil,
		Move = nil,
		
		Light = 0,
		PerfectStrike = 0,
		
		JumpCount = 0,
		CurrentAction = nil,
		ActivePeriod = nil,
		PendingPeriod = nil,
		
		ActionWindowBlocked = false
	}
end

-- Enters the state and returns the revision
function Aerial.Enter(state: AerialState)
	state.Revision += 1
	
	state.Active = true
	state.Phase = "Startup"
	
	state.Entry = nil
	state.Move = nil
	
	state.Light = 0
	state.PerfectStrike = 0
	
	state.CurrentAction = nil
	state.ActivePeriod = nil
	state.PendingPeriod = nil
	
	state.ActionWindowBlocked = false
	
	return state.Revision
end

-- Attempts to open the action window, returning a boolean
-- if it was sucessful
function Aerial.OpenActionWindow(state: AerialState)
	if not state.Active then return "Inactive" end
	if state.ActionWindowBlocked then return "Blocked" end
	
	state.Phase = "ActionWindow"
	Dispatcher.AirborneActionOpened:Fire()
	
	return "Opened"
end

-- Begins the passed action and returns the revision
function Aerial.BeginAction(state: AerialState, actionName: string, periodData)
	state.Revision += 1 
	
	state.CurrentAction = actionName
	state.Phase = "Action"
	
	state.PendingPeriod = if periodData then periodData.Type else nil
	return state.Revision
end

-- Gets the action name
function Aerial.GetActionName(state: AerialState)
	local name = state.Entry
	
	if state.Move then
		name ..= `_{state.Move}`
	end
	
	name ..= `_{state.Light}_{state.PerfectStrike}`
	
	return name
end

-- Attempts to open the period and returns the result
function Aerial.OpenPeriod(state: AerialState, periodName: string, actionData: {}?)
	if state.PendingPeriod ~= periodName then
		return "Unexpected"
	end

	state.PendingPeriod = nil
	state.ActivePeriod = actionData.Period
	state.Phase = periodName
	
	Dispatcher.AirbornePeriodOpened:Fire(periodName, actionData)
	return "Opened"
end

-- Resets the state
function Aerial.Reset(state: AerialState)
	state.Revision += 1

	state.Active = false
	state.Phase = "Grounded"

	state.JumpCount = 0

	state.CurrentAction = nil
	state.PendingPeriod = nil
	state.ActionWindowBlocked = false
end

-- Handles the aerial state based on the action
-- returning a boolean indicating if the action was processed or not
function Aerial.Handle(state: AerialState, actionName: string)
	local actionHandlers = Handlers[actionName]
	if not actionHandlers then warn(`No handlers for {actionName}`) return false end

	local Handler = actionHandlers[state.Phase]
	if not Handler then warn(`No handler for {state.Phase}`) return false end
	
	local result = Handler(state)
	if result == false then return false end

	return true
end

-- Handles the aerial action based on the given reason as to why the
-- action didn't go through (wasn't validated by ActionValidator)
function Aerial.HandleAttempt(state: AerialState, actionName: string, reason: string)
	local actionHandlers = AttemptHandlers[actionName]
	if not actionHandlers then return false end

	local Handler = actionHandlers[reason]
	if not Handler then return false end

	return Handler(state)
end

return Aerial