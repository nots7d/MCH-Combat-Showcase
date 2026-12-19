local ServerStorage = game:GetService("ServerStorage")

-- Path to modules;
local _dataModules = ServerStorage:WaitForChild("Data")

-- Modules;
local PrivateTypes = require(_dataModules:WaitForChild("PrivateTypes"))

-- Types;
type HitResolution = PrivateTypes.HitResolution

-- Resolver;
local HitResolver = {}

-- // Helper functions \\ --

-- Creates and returns a new HitResolution
local function MakeResolution(outcome: string, applyEffects: boolean, attackerReaction: string, targetReaction: string): HitResolution
	return {
		Type = outcome,
		ApplyHitEffects = applyEffects,
		
		AttackerReaction = attackerReaction,
		TargetReaction = targetReaction
	}
end

-- // Module functions \\ --
function HitResolver.Resolve(actionData: {}, defense, now: number): HitResolution
	local interaction = actionData.Interaction or {}
	local guard = interaction.Guard or "Block"
	local deflectable = interaction.Deflectable ~= false

	-- invuln takes priority so it's checked first
	if (defense.InvulnerableUntil or 0) > now then
		return MakeResolution("Evaded", false, "Evade", nil)
	end

	-- target isn't defending at all
	if not defense.Blocking then return MakeResolution("Hit", true, nil, nil) end

	-- target has a perfect guard active
	if (defense.PerfectGuardUntil or 0) > now and deflectable then
		return MakeResolution("Deflected", false, "PerfectGuard", "Recoil")
	end

	-- bypass ordinary guard
	if guard == "Ignore" then
		return MakeResolution("Hit", true, nil, nil)
	end

	-- guard-break
	if guard == "Break" then
		return MakeResolution("GuardBroken", true, "GuardBreak", nil)
	end

	-- regular block
	return MakeResolution("Blocked", false, "Block", nil)
end

return HitResolver