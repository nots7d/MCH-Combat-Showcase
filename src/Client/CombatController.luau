local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Player variables;
local player = Players.LocalPlayer

-- Path to system;
local combatSystem = script.Parent.Parent.Parent
local sharedModules = combatSystem:WaitForChild("Shared")

-- Path to modules;
local modules = ReplicatedStorage:WaitForChild("Modules")
local utilityModules = modules:WaitForChild("Utility")
local styles = script:WaitForChild("Styles")

-- Modules;
local Dispatcher = require(utilityModules:WaitForChild("Dispatcher"))
local ActionValidator = require(sharedModules:WaitForChild("ActionValidator"))
local CombatState = require(sharedModules:WaitForChild("CombatState"))
local ActionRouter = require(script:WaitForChild("ActionRouter"))

local ActionController = require(script.Parent.ActionController)
local AnimationController = require(script.Parent.AnimationController)

-- Types;
type FightingType = "Barehanded" | "Chair"

-- Tables;
const ACTION_BINDINGS = {
	AttackLight = {
		Enum.UserInputType.MouseButton1,
		Enum.KeyCode.ButtonL1,
	},

	AttackHeavy = {
		Enum.UserInputType.MouseButton2,
		Enum.KeyCode.ButtonR1,
	},

	Evasive = {
		Enum.KeyCode.E,
		Enum.KeyCode.ButtonY,
	},

	Defensive = {
		Enum.KeyCode.LeftShift,
		Enum.KeyCode.ButtonX,
	},

	Tactical = {
		Enum.KeyCode.Q,
		Enum.KeyCode.ButtonB,
	},

	Jump = {
		Enum.KeyCode.Space,
		Enum.KeyCode.ButtonA,
	},
}

-- Only these inputs should affect the existing attack/aerial
-- input windows when validation rejects them
const ATTEMPT_ROUTES = {
	Ground = {
		State = "Attack",

		Inputs = {
			AttackLight = true,
			AttackHeavy = true,
		},
	},

	Aerial = {
		State = "Aerial",

		Inputs = {
			AttackLight = true,
			AttackHeavy = true,
			Jump = true,
		},
	},
}

-- Controller;
local CombatController = {
	ActiveType = "Barehanded" :: FightingType,
	ActiveStyle = "Default",

	Started = false,
	Connections = {},
}

-- // Helper functions \\ --

-- Stops an attack animation is one is playing
local function StopAttackAnimation(character)
	local state = CombatState.Get(character)
	local animation = state and state.ActionAnimation

	if animation and animation.Type == "Attack" then
		AnimationController.StopAnimation(animation.Name)
	end
end

-- Loads the active style module,
-- Missing modules are allowed - because the style will then
-- rely on the general action logic
local function LoadStyleModule(styleName: string)
	local module = styles:FindFirstChild(styleName)
	if not module then return true, nil end

	local success, result = pcall(require, module)
	if not success then
		warn(`Failed to load style logic for {styleName}: {result}`)
		return false, nil
	end

	if type(result) ~= "table" then
		warn(`Style logic for {styleName} must return a table`)
		return false, nil
	end

	return true, result
end

local function TerminateStyleModule(styleModule)
	if not styleModule or not styleModule.Terminate then return end

	local success, message = pcall(styleModule.Terminate)
	if not success then
		warn(`Failed to terminate style logic: {message}`)
	end
end

-- Clears all connections of the controller
local function ClearConnections()
	for _, connection in CombatController.Connections do
		connection:Disconnect()
	end

	table.clear(CombatController.Connections)
end

-- Rejected non-attack inputs must not accidentally
-- block an attack's GracePeriod or PerfectStrike window
local function HandleDeniedAttempt(combatState, inputName, request, reason)
	local route = ATTEMPT_ROUTES[request.Context]
	
	-- if the context doesn't have a route, or the input isn't in the route
	-- that means it's not a window input
	if not route or not route.Inputs[inputName] then return end

	local stateModule = CombatState.States[route.State]
	local state = combatState[route.State]

	if stateModule and state then
		stateModule.HandleAttempt(state, request.Action, reason)
	end
end

local function HandleAction(actionName, inputState, inputObject)
	CombatController.HandleInput(actionName, inputState, inputObject)

	return Enum.ContextActionResult.Sink
end

-- // Module functions \\ --

-- Updates the fighting type
function CombatController.SetFightingType(fightingType: FightingType)
	if CombatController.ActiveType == fightingType then return end

	CombatController.ActiveType = fightingType
	Dispatcher.FightingTypeChanged:Fire(fightingType)
end

-- Loads the new style module, terminating the previous one if it exists
function CombatController.SetFightingStyle(styleName: string): boolean
	local success, styleModule = LoadStyleModule(styleName)
	if not success then return false end

	-- set new style and fire signal
	CombatController.ActiveStyle = styleName
	Dispatcher.FightingStyleChanged:Fire(styleName)

	return true
end

-- Handles the passed input
function CombatController.HandleInput(actionName: string, inputState, inputObject)
	if not CombatController.Started then return end

	local character = player.Character
	if not character then return end

	local combatState = CombatState.Get(character)
	if not combatState then return end

	local request = ActionRouter.Resolve(
		character,
		CombatController.ActiveStyle,
		CombatController.ActiveType,
		actionName
	)

	if not request then return end
	
	if inputState == Enum.UserInputState.Begin then
		local allowed, reason = ActionValidator.Validate(character, request)
		if not allowed then
			HandleDeniedAttempt(combatState, actionName, request, reason)
			return
		end
	end

	-- Execution belongs entirely to ActionController
	-- StyleModule may be nil when the style uses general logic
	return ActionController.HandleRequest(request, {
		Character = character,
		CombatState = combatState,

		FightingType = CombatController.ActiveType,
		StyleName = CombatController.ActiveStyle,

		InputName = actionName,
		InputState = inputState,
		InputObject = inputObject,
	})
end

-- Attempts to start the controller
function CombatController.Start(fightingType: FightingType?, fightingStyle: string?): boolean
	local character = player.Character
	if not character then return false end
	
	-- if the controller is already started, then terminate it before starting a new one
	if CombatController.Started then CombatController.Terminate() end
	if not CombatState.Get(character) then CombatState.Create(character) end

	if not CombatController.SetFightingStyle(fightingStyle or CombatController.ActiveStyle) then
		return false
	end

	if fightingType then CombatController.SetFightingType(fightingType) end
	Dispatcher.FightingTypeChanged:Fire(CombatController.ActiveType)

	CombatController.Started = true
	
	-- listen for airborne starting
	table.insert(CombatController.Connections,
		Dispatcher.AirborneStarted:Connect(function()
			if player.Character ~= character then return end
			StopAttackAnimation(character)
		end)
	)
	
	-- listen for any actions being fired
	-- and cancel the current attack animation if the fired action isn't an attack
	table.insert(CombatController.Connections,
		Dispatcher.CombatActionFired:Connect(function(
			style: string, fightType: string, animName: string,
			actionType: string, context: string, revision: number	
		)
			if player.Character ~= character then return end
			if actionType == "Attack" then return end
			StopAttackAnimation(character)
		end)
	)
	
	-- bind the actions
	for actionName, bindings in ACTION_BINDINGS do
		ContextActionService:BindActionAtPriority(
			actionName,
			HandleAction,
			false,
			1,
			table.unpack(bindings)
		)
	end

	return true
end

-- Terminates the controller logic
function CombatController.Terminate()
	CombatController.Started = false

	for actionName in ACTION_BINDINGS do
		ContextActionService:UnbindAction(actionName)
	end

	ClearConnections()
end

return CombatController