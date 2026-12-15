local addonName = ...

-- Shows up in scripts/log when !DevLog is installed; does nothing otherwise.
local function log(...)
	if DevLog then
		DevLog(addonName, ...)
	end
end

local function say(text)
	print("TyrVendor: " .. text)
end

local function money(amount)
	return GetMoneyString(amount, true)
end

-- Sells every grey item in the backpack and bags. Returns how many stacks
-- were sold and what the vendor pays for them.
local function sellGreys()
	local count, total = 0, 0
	for bag = BACKPACK_CONTAINER, NUM_BAG_SLOTS do
		for slot = 1, C_Container.GetContainerNumSlots(bag) do
			local info = C_Container.GetContainerItemInfo(bag, slot)
			if info and info.quality == Enum.ItemQuality.Poor and not info.hasNoValue and not info.isLocked then
				local sellPrice = select(11, C_Item.GetItemInfo(info.itemID)) or 0
				C_Container.UseContainerItem(bag, slot)
				count = count + 1
				total = total + sellPrice * info.stackCount
				log("sold", info.hyperlink, info.stackCount, sellPrice)
			end
		end
	end
	return count, total
end

local frame = CreateFrame("Frame")

-- Repairs all gear. `expectedMoney` is what the player will have once the
-- vendor has paid for everything just sold, which takes a moment.
local function repair(expectedMoney)
	if not CanMerchantRepair() then
		return
	end
	local cost, canRepair = GetRepairAllCost()
	if not canRepair or cost == 0 then
		return
	end
	if GetMoney() >= cost then
		RepairAllItems()
		say("Repaired your gear for " .. money(cost) .. ".")
	elseif expectedMoney >= cost then
		log("repair waits for the sale money", GetMoney(), expectedMoney, cost)
		frame:RegisterEvent("PLAYER_MONEY")
	else
		say(("Repairs cost %s, but you only have %s."):format(money(cost), money(expectedMoney)))
	end
end

local events = {}
local expectedMoney = 0

function events.MERCHANT_SHOW()
	local moneyBefore = GetMoney()
	local count, total = sellGreys()
	local cost, canRepair = GetRepairAllCost()
	log("merchant", "sold", count, total, "can repair here", CanMerchantRepair(), "repair cost", cost, canRepair)
	if count > 0 then
		say(("Sold %d grey %s for %s."):format(count, count == 1 and "item" or "items", money(total)))
	end
	expectedMoney = moneyBefore + total
	repair(expectedMoney)
end

-- Only registered while a repair waits for the sale money.
function events.PLAYER_MONEY()
	frame:UnregisterEvent("PLAYER_MONEY")
	repair(expectedMoney)
end

function events.MERCHANT_CLOSED()
	frame:UnregisterEvent("PLAYER_MONEY")
end

frame:SetScript("OnEvent", function(_, event)
	events[event]()
end)
frame:RegisterEvent("MERCHANT_SHOW")
frame:RegisterEvent("MERCHANT_CLOSED")
