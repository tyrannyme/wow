local addonName, ns = ...

-- Shows up in scripts/log when !DevLog is installed; does nothing otherwise.
local function log(...)
	if DevLog then
		DevLog(addonName, ...)
	end
end
ns.log = log

function ns.say(text)
	print("TyrBingo: " .. text)
end

local HELP = {
	"/tbingo - show or hide your card",
	"/tbingo new - deal a new card now",
	"/tbingo daily - get a new card every day (default)",
	"/tbingo manual - keep your card until you ask for a new one",
}

SLASH_TYRBINGO1 = "/tbingo"
SlashCmdList.TYRBINGO = function(msg)
	local command = msg:match("^%s*(%S*)"):lower()
	if command == "" then
		ns.toggleUI()
	elseif command == "new" then
		ns.dealCard()
		ns.say("Dealt a new card.")
	elseif command == "daily" then
		ns.db.daily = true
		ns.say("You'll get a new card every day.")
		ns.refreshSettings()
	elseif command == "manual" then
		ns.db.daily = false
		ns.say("You'll keep this card until you type /tbingo new.")
		ns.refreshSettings()
	else
		for _, line in ipairs(HELP) do
			ns.say(line)
		end
	end
end

EventUtil.ContinueOnAddOnLoaded(addonName, function()
	TyrBingoDB = TyrBingoDB or {}
	TyrBingoCardDB = TyrBingoCardDB or {}
	ns.db = TyrBingoDB
	for key, value in pairs(ns.defaults) do
		if ns.db[key] == nil then
			ns.db[key] = value
		end
	end
	ns.loadCard()
	ns.startTriggers()
	log("loaded", "daily", ns.db.daily, "card", ns.card.date)
end)
