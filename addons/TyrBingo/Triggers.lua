local addonName, ns = ...

local HEARTHSTONE_SPELL = 8690
-- Forever's camp buff. The UI source has no camp API, so match the buff name.
local CAMP_BUFF_NAME = "Camp Benefits"
local LONG_FALL_SECONDS = 3
-- A death this soon after landing counts as a death from falling.
local FALL_DEATH_WINDOW = 1.5

-- An error fills a square when its name from GetGameMessageInfo (e.g.
-- "ERR_OUT_OF_RANGE") contains one of `patterns`, or its text matches one of
-- the game's `strings`. Spell failures often arrive under a generic name, so
-- they're matched by text.
local ERROR_SQUARES = {
	{ id = "err_facing", patterns = { "FACING", "INFRONT" }, strings = { "ERR_BADATTACKFACING", "SPELL_FAILED_UNIT_NOT_INFRONT" } },
	{ id = "err_range", patterns = { "OUT_OF_RANGE" }, strings = { "ERR_OUT_OF_RANGE", "SPELL_FAILED_OUT_OF_RANGE" } },
	{ id = "err_bags", patterns = { "INV_FULL" }, strings = { "ERR_INV_FULL" } },
	{ id = "err_power", patterns = { "OUT_OF_MANA", "OUT_OF_RAGE", "OUT_OF_ENERGY", "NO_POWER" }, strings = { "ERR_OUT_OF_MANA", "ERR_OUT_OF_RAGE", "ERR_OUT_OF_ENERGY", "SPELL_FAILED_NO_POWER" } },
	{ id = "err_moving", patterns = { "MOVING" }, strings = { "SPELL_FAILED_MOVING" } },
	{ id = "err_sight", patterns = { "LINE_OF_SIGHT" }, strings = { "SPELL_FAILED_LINE_OF_SIGHT" } },
}

---@param entry table
---@param errorName string?
---@param message string?
---@return boolean
local function errorMatches(entry, errorName, message)
	for _, pattern in ipairs(entry.patterns) do
		if errorName and errorName:find(pattern, 1, true) then
			return true
		end
	end
	for _, key in ipairs(entry.strings) do
		if message and message == _G[key] then
			return true
		end
	end
	return false
end

local events = {}
local frame = CreateFrame("Frame")

local lastMoney
local catchCounted = false
local fallStart, lastLanding, lastFallDuration = nil, 0, 0

local function isNight()
	local hour = GetGameTime()
	return hour >= 21 or hour < 5
end

local function onFishingLoot()
	ns.advance("fish_1")
	ns.advance("fish_10")
	ns.addDistinct("fish_zones", GetZoneText())
	if isNight() then
		ns.advance("fish_night")
	end
end

function events.LOOT_READY()
	local fishing = IsFishingLoot()
	-- LOOT_READY can fire more than once for the same loot.
	if fishing and not catchCounted then
		catchCounted = true
		onFishingLoot()
	end
	for slot = 1, GetNumLootItems() do
		local _, _, _, _, quality = GetLootSlotInfo(slot)
		if quality then
			if quality >= Enum.ItemQuality.Uncommon then
				ns.advance("loot_green")
			elseif fishing and quality == Enum.ItemQuality.Poor then
				ns.advance("fish_junk")
			end
		end
	end
end

function events.LOOT_CLOSED()
	catchCounted = false
end

function events.QUEST_TURNED_IN()
	ns.advance("quest_1")
	ns.advance("quest_5")
end

function events.PLAYER_LEVEL_UP()
	ns.advance("level_up")
end

-- Unit checks can return secrets in restricted areas; treat those as "no".
local function targetIsOtherFriendlyPlayer()
	if not UnitExists("target") then
		return false
	end
	local isSelf = UnitIsUnit("target", "player")
	if not canaccessvalue(isSelf) or isSelf then
		return false
	end
	local isPlayer = UnitIsPlayer("target")
	if not canaccessvalue(isPlayer) or not isPlayer then
		return false
	end
	local isFriend = UnitIsFriend("player", "target")
	return canaccessvalue(isFriend) and isFriend == true
end

-- A buff on another player shows up as an aura from the same spell on them.
-- Heals and other spells leave no aura, so they don't count.
local function checkBuffOnTarget(spellID)
	if IsInInstance() or not ns.isOnCard("buff_player") or not targetIsOtherFriendlyPlayer() then
		return
	end
	-- Give the aura a moment to appear on the target.
	C_Timer.After(0.3, function()
		if not targetIsOtherFriendlyPlayer() then
			return
		end
		local aura = C_UnitAuras.GetUnitAuraBySpellID("target", spellID)
		if aura then
			ns.log("buffed a player", spellID)
			ns.advance("buff_player")
		end
	end)
end

function events.UNIT_SPELLCAST_SUCCEEDED(_, _, spellID)
	if issecretvalue(spellID) then
		return
	end
	if spellID == HEARTHSTONE_SPELL then
		ns.advance("hearth")
	end
	checkBuffOnTarget(spellID)
end

function events.PLAYER_CONTROL_LOST()
	-- The taxi takes a moment to start after control is lost.
	C_Timer.After(1, function()
		if UnitOnTaxi("player") then
			ns.advance("flight")
		end
	end)
end

function events.PLAYER_MONEY()
	local money = GetMoney()
	if lastMoney and money > lastMoney then
		ns.advance("earn_gold", money - lastMoney)
	end
	lastMoney = money
end

function events.MERCHANT_SHOW()
	ns.advance("vendor")
end

function events.LEARNED_SPELL_IN_SKILL_LINE()
	ns.advance("learn_spell")
end

function events.PLAYER_UPDATE_RESTING()
	if IsResting() then
		ns.advance("rest")
	end
end

function events.UI_ERROR_MESSAGE(errorType, message)
	if issecretvalue(errorType) or issecretvalue(message) then
		return
	end
	local errorName = GetGameMessageInfo(errorType)
	ns.log("error", errorType, errorName, message)
	for _, entry in ipairs(ERROR_SQUARES) do
		if errorMatches(entry, errorName, message) then
			ns.advance(entry.id)
		end
	end
end

function events.PLAYER_DEAD()
	ns.advance("die")
	if fallStart or (GetTime() - lastLanding < FALL_DEATH_WINDOW and lastFallDuration > 1) then
		ns.advance("fall_death")
	end
end

function events.PLAYER_UNGHOST()
	ns.advance("ghost")
end

function events.UNIT_AURA(_, updateInfo)
	-- In combat the whole list is secret. You can't rest at a camp then anyway.
	local added = updateInfo and updateInfo.addedAuras
	if not added or not canaccesstable(added) then
		return
	end
	for _, aura in ipairs(added) do
		if not issecretvalue(aura.name) and aura.name == CAMP_BUFF_NAME then
			ns.log("camp benefits", aura.spellId)
			ns.advance("campfire")
		end
	end
end

function events.MIRROR_TIMER_START(timerName)
	if timerName == "BREATH" then
		ns.advance("breath")
	elseif timerName == "EXHAUSTION" then
		ns.advance("fatigue")
	end
end

local function onZoneChanged()
	ns.addDistinct("subzones", GetSubZoneText())
	ns.addDistinct("zones", GetZoneText())
end
events.ZONE_CHANGED = onZoneChanged
events.ZONE_CHANGED_INDOORS = onZoneChanged
events.ZONE_CHANGED_NEW_AREA = onZoneChanged

function events.PLAYER_ENTERING_WORLD(isInitialLogin)
	lastMoney = GetMoney()
	onZoneChanged()
	if isInitialLogin and ns.db.showOnLogin then
		ns.showUI()
	end
end

function events.CHAT_MSG_WHISPER()
	ns.advance("whisper")
end

function events.GROUP_JOINED()
	ns.advance("group")
end

function events.DUEL_FINISHED()
	ns.advance("duel")
end

function events.TRADE_SHOW()
	ns.advance("trade")
end

local function land()
	local now = GetTime()
	lastFallDuration = now - fallStart
	lastLanding = now
	fallStart = nil
	if lastFallDuration >= LONG_FALL_SECONDS then
		ns.log("long fall", lastFallDuration)
		C_Timer.After(FALL_DEATH_WINDOW + 0.5, function()
			if not UnitIsDeadOrGhost("player") then
				ns.advance("long_fall")
			end
		end)
	end
end

-- Falling has no events, so check every frame. Checking less often can miss
-- the moment between two jumps and add them up into one long fall.
local function pollFalling()
	if IsFalling() then
		fallStart = fallStart or GetTime()
	elseif fallStart then
		land()
	end
end

local function onJump()
	-- A jump that starts on the ground ends any fall we haven't seen land.
	if fallStart and not IsFalling() then
		land()
	end
	ns.advance("jump")
end

local function pollSwimming()
	if IsSwimming() then
		ns.advance("swim")
	end
end

local function onEmote(emote)
	if type(emote) ~= "string" or issecretvalue(emote) then
		return
	end
	emote = emote:upper()
	if emote == "DANCE" then
		ns.advance("dance")
	end
	ns.addDistinct("emotes", emote)
end

function ns.startTriggers()
	for event in pairs(events) do
		if event == "UNIT_SPELLCAST_SUCCEEDED" or event == "UNIT_AURA" then
			frame:RegisterUnitEvent(event, "player")
		else
			frame:RegisterEvent(event)
		end
	end
	frame:SetScript("OnEvent", function(_, event, ...)
		events[event](...)
	end)

	hooksecurefunc("JumpOrAscendStart", onJump)
	hooksecurefunc(C_ChatInfo, "PerformEmote", onEmote)
	hooksecurefunc("RepairAllItems", function()
		ns.advance("repair")
	end)

	frame:SetScript("OnUpdate", pollFalling)
	C_Timer.NewTicker(0.5, pollSwimming)
end
