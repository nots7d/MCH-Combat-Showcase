local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Path to modules;
local modules = ReplicatedStorage:WaitForChild("Modules")
local dataModules = modules:WaitForChild("Data")

-- Modules;
local Types = require(dataModules:WaitForChild("Types"))

-- Types;
type HitJob = Types.HitJob

-- Marker;
local Marker = {}

function Marker.Start(job: HitJob, activeJobs: {}, Callback: () -> ()?)
	local revision = job.Revision
	activeJobs[revision] = activeJobs[revision] or {}
	
	table.insert(activeJobs[revision], {
		Job = job,
		Callback = Callback
	})
end

return Marker