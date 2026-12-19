local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")

-- Path to modules;
local _dataModules = ServerStorage:WaitForChild("Data")

-- Modules;
local PrivateTypes = require(_dataModules:WaitForChild("PrivateTypes"))

-- Types;
type CombatAction = PrivateTypes.CombatAction

-- Constants;
const BASE_HIT_GRACE = 0.02
const MAX_HIT_GRACE = 0.15
const HIT_GRACE_MULTIPLIER = 0.25

-- Validator;
local HitValidator = {}

-- // Helper functions \\ --

-- Gets the hit grace period (latency compensation)
local function GetHitGrace(player: Player): number
	if not player then return 0 end
	local ping = player:GetNetworkPing()
	
	return math.clamp(
		BASE_HIT_GRACE + ping * 0.25,
		BASE_HIT_GRACE,
		MAX_HIT_GRACE
	)
end

-- // Module functions \\ --

-- Goes through the general hit validation checks
-- and returns the result of the validation (passed?, and reason)
function HitValidator.Validate(
	player: Player,
	action: CombatAction,
	opponent: Model
): (boolean, string)
	
	local now = workspace:GetServerTimeNow()
	local grace = GetHitGrace(player)
	
	if now > (action.ExpiresAt + grace) then
		return false, "ActionExpired"
	end 
	
	return true, ""
end

return HitValidator