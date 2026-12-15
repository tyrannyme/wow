local addonName, ns = ...

local CELL_SIZE, GAP = 60, 3
local PADDING = 8
local TITLE_HEIGHT = 26
local FOOTER_HEIGHT = 22

local COLORS = {
	empty = { 0.08, 0.08, 0.1, 0.9 },
	done = { 0.12, 0.38, 0.14, 0.95 },
	line = { 0.55, 0.42, 0.05, 0.95 },
}

local frame
local cells = {}

local function progressText(square, progress)
	if square.money then
		return GetMoneyString(progress, true) .. " / " .. GetMoneyString(square.goal, true)
	end
	return progress .. " / " .. square.goal
end

local function cellInCompletedLine(index)
	for lineIndex in pairs(ns.card.lines) do
		for _, cell in ipairs(ns.lines[lineIndex]) do
			if cell == index then
				return true
			end
		end
	end
	return false
end

local function onCellEnter(cell)
	local square = ns.squaresByID[ns.card.squares[cell.index]]
	GameTooltip:SetOwner(cell, "ANCHOR_RIGHT")
	GameTooltip:AddLine(square.text, 1, 1, 1)
	GameTooltip:AddLine(square.desc, nil, nil, nil, true)
	if ns.card.done[square.id] then
		GameTooltip:AddLine("Done!", 0.3, 1, 0.3)
	elseif square.goal > 1 then
		GameTooltip:AddLine(progressText(square, ns.card.progress[square.id] or 0), 0.8, 0.8, 0.8)
	end
	GameTooltip:Show()
end

local function createCell(index)
	local cell = CreateFrame("Frame", nil, frame)
	cell.index = index
	cell:SetSize(CELL_SIZE, CELL_SIZE)
	local row = math.floor((index - 1) / ns.SIZE)
	local column = (index - 1) % ns.SIZE
	cell:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING + column * (CELL_SIZE + GAP), -TITLE_HEIGHT - row * (CELL_SIZE + GAP))

	cell.bg = cell:CreateTexture(nil, "BACKGROUND")
	cell.bg:SetAllPoints()

	cell.text = cell:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	cell.text:SetPoint("TOPLEFT", 3, -3)
	cell.text:SetPoint("BOTTOMRIGHT", -3, 12)
	cell.text:SetWordWrap(true)

	cell.progress = cell:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	cell.progress:SetPoint("BOTTOM", 0, 3)

	cell.stamp = cell:CreateTexture(nil, "OVERLAY")
	cell.stamp:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
	cell.stamp:SetSize(16, 16)
	cell.stamp:SetPoint("TOPRIGHT", 1, 1)

	cell:SetScript("OnEnter", onCellEnter)
	cell:SetScript("OnLeave", GameTooltip_Hide)
	return cell
end

local function createFrame()
	local gridSize = ns.SIZE * CELL_SIZE + (ns.SIZE - 1) * GAP

	frame = CreateFrame("Frame", nil, UIParent, "BasicFrameTemplateWithInset")
	frame:SetSize(gridSize + PADDING * 2, TITLE_HEIGHT + gridSize + FOOTER_HEIGHT)
	frame:SetFrameStrata("DIALOG")
	frame:SetClampedToScreen(true)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local point, _, relativePoint, x, y = self:GetPoint()
		ns.db.position = { point, relativePoint, x, y }
	end)
	frame:SetScript("OnShow", ns.refreshUI)
	frame:Hide()

	---@type [FramePoint, FramePoint, number, number]?
	local position = ns.db.position
	if position then
		frame:SetPoint(position[1], UIParent, position[2], position[3], position[4])
	else
		frame:SetPoint("CENTER")
	end

	frame.TitleText:SetText("TyrBingo")

	local gear = CreateFrame("Button", nil, frame)
	gear:SetSize(16, 16)
	gear:SetPoint("TOPLEFT", 6, -3)
	gear:SetNormalTexture("Interface\\WorldMap\\GEAR_64GREY")
	gear:SetHighlightTexture("Interface\\WorldMap\\GEAR_64GREY", "ADD")
	gear:SetScript("OnClick", function()
		ns.toggleSettings(frame)
	end)
	gear:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine("Settings", 1, 1, 1)
		GameTooltip:Show()
	end)
	gear:SetScript("OnLeave", GameTooltip_Hide)

	frame.status = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	frame.status:SetPoint("BOTTOM", 0, 8)

	for index = 1, ns.SIZE * ns.SIZE do
		cells[index] = createCell(index)
	end
end

function ns.refreshUI()
	if not frame or not frame:IsShown() or not ns.card then
		return
	end
	local filled = 0
	for index, cell in ipairs(cells) do
		local square = ns.squaresByID[ns.card.squares[index]]
		local done = ns.card.done[square.id]
		if done then
			filled = filled + 1
		end
		local color = (done and cellInCompletedLine(index) and COLORS.line) or (done and COLORS.done) or COLORS.empty
		cell.bg:SetColorTexture(unpack(color))
		cell.text:SetText(square.text)
		cell.stamp:SetShown(done)
		if square.goal > 1 and not done then
			cell.progress:SetText(progressText(square, ns.card.progress[square.id] or 0))
		else
			cell.progress:SetText("")
		end
	end

	if ns.card.blackout then
		frame.status:SetText("BLACKOUT! Every square filled.")
	else
		frame.status:SetText(("%d / %d squares   ·   %d / %d lines"):format(filled, #cells, ns.lineCount(), #ns.lines))
	end
end

function ns.toggleUI()
	if not frame then
		createFrame()
	end
	frame:SetShown(not frame:IsShown())
end

function ns.showUI()
	if not frame then
		createFrame()
	end
	frame:Show()
end

-- Celebration banner ---------------------------------------------------------

local banner

local function createBanner()
	banner = CreateFrame("Frame", nil, UIParent)
	banner:SetSize(600, 100)
	banner:SetPoint("TOP", UIParent, "TOP", 0, -180)
	banner:SetFrameStrata("HIGH")
	banner:Hide()

	banner.title = banner:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge3")
	banner.title:SetPoint("TOP")

	banner.subtitle = banner:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
	banner.subtitle:SetPoint("TOP", banner.title, "BOTTOM", 0, -6)

	local anim = banner:CreateAnimationGroup()
	local grow = anim:CreateAnimation("Scale")
	grow:SetScaleFrom(1.8, 1.8)
	grow:SetScaleTo(1, 1)
	grow:SetDuration(0.25)
	grow:SetSmoothing("OUT")
	local fadeIn = anim:CreateAnimation("Alpha")
	fadeIn:SetFromAlpha(0)
	fadeIn:SetToAlpha(1)
	fadeIn:SetDuration(0.2)
	local fadeOut = anim:CreateAnimation("Alpha")
	fadeOut:SetFromAlpha(1)
	fadeOut:SetToAlpha(0)
	fadeOut:SetStartDelay(2.5)
	fadeOut:SetDuration(0.6)
	anim:SetScript("OnFinished", function()
		banner:Hide()
	end)
	banner.anim = anim
end

local function showBanner(title, subtitle, r, g, b)
	if not banner then
		createBanner()
	end
	banner.title:SetText(title)
	banner.title:SetTextColor(r, g, b)
	banner.subtitle:SetText(subtitle)
	banner.anim:Stop()
	banner:Show()
	banner.anim:Play()
end

local function playSound(name)
	local soundKit = SOUNDKIT[name]
	if soundKit then
		PlaySound(soundKit)
	end
end

local function announce(title, subtitle, color, sound, chatText)
	if ns.db.banners then
		showBanner(title, subtitle, unpack(color))
	end
	if ns.db.sounds then
		playSound(sound)
	end
	if ns.db.chat then
		ns.say(chatText)
	end
end

-- kind is "square" (detail = square text), "line" (detail = new line count)
-- or "blackout".
function ns.celebrate(kind, detail)
	if kind == "square" then
		announce("Bingo square!", detail, { 0.4, 1, 0.4 }, "IG_QUEST_LIST_COMPLETE", "Square filled: " .. detail .. ".")
	elseif kind == "line" then
		local subtitle = detail > 1 and (detail .. " lines at once!") or "Line complete!"
		announce("BINGO!", subtitle, { 1, 0.82, 0 }, "UI_EPICLOOT_TOAST",
			"BINGO! " .. subtitle .. " You have " .. ns.lineCount() .. " of " .. #ns.lines .. " lines.")
	elseif kind == "blackout" then
		announce("BLACKOUT!", "You filled the whole card!", { 1, 0.5, 0.1 }, "UI_RAID_BOSS_DEFEATED",
			"BLACKOUT! You filled the whole card.")
	end
end
