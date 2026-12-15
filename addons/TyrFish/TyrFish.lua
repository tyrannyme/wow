local addonName, ns = ...

-- Shows up in scripts/log when !DevLog is installed; does nothing otherwise.
local function log(...)
	if DevLog then
		DevLog(addonName, ...)
	end
end

local DEFAULT_KEY = "F"
-- Fishing's spell ID in Classic (rank 1) and in retail. We only need its name:
-- casting by name picks the highest rank the player knows.
local FISHING_SPELL_IDS = { 7620, 131474 }
-- How far soft-interact looks for the bobber while a pole is equipped.
local INTERACT_RANGE = "20"

-- Owns our override bindings, so ClearOverrideBindings only touches ours.
local owner = CreateFrame("Frame")

-- SetOverrideBindingClick needs the button's global name.
local castButton = CreateFrame("Button", "TyrFishCastButton", UIParent, "SecureActionButtonTemplate")
castButton:RegisterForClicks("AnyUp", "AnyDown")
castButton:SetAttribute("type", "spell")
castButton:Hide()

local fishingName
local isFishing = false
local mode = "off" -- "off", "cast" or "reel"
local pendingUpdate = false

local function getFishingName()
	if not fishingName then
		for _, spellID in ipairs(FISHING_SPELL_IDS) do
			fishingName = C_Spell.GetSpellName(spellID)
			if fishingName then
				log("fishing spell", spellID, fishingName)
				break
			end
		end
	end
	return fishingName
end

local function hasPoleEquipped()
	local itemID = GetInventoryItemID("player", INVSLOT_MAINHAND)
	if not itemID then
		return false
	end
	local _, _, _, _, _, classID, subClassID = C_Item.GetItemInfoInstant(itemID)
	return classID == Enum.ItemClass.Weapon and subClassID == Enum.ItemWeaponSubclass.Fishingpole
end

local function setMode(newMode)
	if newMode == mode then
		return
	end
	if InCombatLockdown() then
		-- Bindings can't change in combat; catch up when it ends.
		pendingUpdate = true
		log("mode change waits for combat to end", mode, "->", newMode)
		return
	end

	local key = ns.db.key
	ClearOverrideBindings(owner)
	if newMode == "cast" then
		castButton:SetAttribute("spell", getFishingName())
		SetOverrideBindingClick(owner, true, key, castButton:GetName(), "LeftButton")
	elseif newMode == "reel" then
		SetOverrideBinding(owner, true, key, "INTERACTTARGET")
	end

	if newMode == "off" then
		C_CVar.RemoveTempCVar("SoftTargetInteract")
		C_CVar.RemoveTempCVar("SoftTargetInteractRange")
	elseif mode == "off" then
		C_CVar.SetTempCVar("SoftTargetInteract", tostring(Enum.SoftTargetEnableFlags.Any))
		C_CVar.SetTempCVar("SoftTargetInteractRange", INTERACT_RANGE)
	end

	log("mode", mode, "->", newMode, "key", key)
	mode = newMode
end

local function update()
	if not hasPoleEquipped() then
		setMode("off")
	elseif isFishing then
		setMode("reel")
	else
		setMode("cast")
	end
end

local function isFishingSpell(spellID)
	if issecretvalue(spellID) then
		return false
	end
	return C_Spell.GetSpellName(spellID) == getFishingName()
end

local function lootAll()
	for slot = GetNumLootItems(), 1, -1 do
		LootSlot(slot)
	end
end

local events = {}

function events.PLAYER_ENTERING_WORLD()
	update()
end

function events.PLAYER_EQUIPMENT_CHANGED(slot)
	if slot == INVSLOT_MAINHAND then
		update()
	end
end

function events.PLAYER_REGEN_ENABLED()
	if pendingUpdate then
		pendingUpdate = false
		update()
	end
end

function events.UNIT_SPELLCAST_CHANNEL_START(_, _, spellID)
	if isFishingSpell(spellID) then
		isFishing = true
		update()
	end
end

function events.UNIT_SPELLCAST_CHANNEL_STOP()
	-- Only one channel runs at a time, so any stop while fishing ends fishing.
	-- That also covers a secret spellID in combat.
	if isFishing then
		isFishing = false
		update()
	end
end

function events.LOOT_READY(autoLoot)
	log("loot ready", "mode", mode, "game autoloot", autoLoot, "fishing loot", IsFishingLoot())
	if mode ~= "off" and not autoLoot and IsFishingLoot() then
		log("looting", GetNumLootItems(), "items")
		lootAll()
	end
end

function events.PLAYER_SOFT_INTERACT_CHANGED()
	if isFishing then
		local name = UnitName("softinteract")
		log("soft interact target", issecretvalue(name) and "<secret>" or name or "none")
	end
end

owner:SetScript("OnEvent", function(_, event, ...)
	events[event](...)
end)

local function printStatus()
	print(("TyrFish: %s casts and reels in while a fishing pole is equipped. Change it with /tfish key <key>."):format(ns.db.key))
end

SLASH_TYRFISH1 = "/tfish"
SlashCmdList.TYRFISH = function(msg)
	local command, arg = msg:match("^(%S*)%s*(.-)%s*$")
	if command:lower() == "key" and arg ~= "" then
		if InCombatLockdown() then
			print("TyrFish: you can't change the key in combat.")
			return
		end
		ns.db.key = arg:upper()
		local oldMode = mode
		setMode("off")
		update()
		log("key set", ns.db.key, "was in mode", oldMode)
	end
	printStatus()
end

EventUtil.ContinueOnAddOnLoaded(addonName, function()
	TyrFishDB = TyrFishDB or {}
	ns.db = TyrFishDB
	ns.db.key = ns.db.key or DEFAULT_KEY

	for event in pairs(events) do
		if event == "UNIT_SPELLCAST_CHANNEL_START" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
			owner:RegisterUnitEvent(event, "player")
		else
			owner:RegisterEvent(event)
		end
	end
	log("loaded", "key", ns.db.key)
end)
