local addonName, ns = ...

-- Shows up in scripts/log when !DevLog is installed; does nothing otherwise.
local function log(...)
	if DevLog then
		DevLog(addonName, ...)
	end
end
ns.log = log

EventUtil.ContinueOnAddOnLoaded(addonName, function()
	__NAME__DB = __NAME__DB or {}
	ns.db = __NAME__DB
	log("loaded")
end)
