local addonName, ns = ...

ns.defaults = {
	showOnLogin = true,
	daily = true,
	banners = true,
	sounds = true,
	chat = true,
}

local CHECKBOXES = {
	{ key = "showOnLogin", label = "Show card on login", hint = "Open your card when you log in. It stays closed on /reload." },
	{ key = "daily", label = "New card every day", hint = "When off, you keep your card until you deal a new one." },
	{ key = "banners", label = "Show banners", hint = "Big text on screen when you fill a square or a line." },
	{ key = "sounds", label = "Play sounds" },
	{ key = "chat", label = "Chat messages", hint = "A line in chat for each square and line you fill." },
}

local CONFIRM_SECONDS = 3

local settings

local function createCheckbox(parent, option, anchor)
	local checkbox = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
	checkbox:SetSize(24, 24)
	checkbox:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -4)
	checkbox.Text:SetText(option.label)
	checkbox.Text:SetFontObject("GameFontHighlight")
	checkbox:SetScript("OnClick", function(self)
		ns.db[option.key] = self:GetChecked()
		ns.log("setting", option.key, ns.db[option.key])
		ns.refreshUI()
	end)
	if option.hint then
		checkbox:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(option.label, 1, 1, 1)
			GameTooltip:AddLine(option.hint, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		checkbox:SetScript("OnLeave", GameTooltip_Hide)
	end
	checkbox.key = option.key
	return checkbox
end

-- Dealing a new card throws away the current one, so it takes two clicks.
local function createNewCardButton(parent)
	local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	button:SetSize(150, 24)
	button:SetPoint("BOTTOM", 0, 12)
	button:SetText("Deal a new card")

	local confirmUntil = 0
	button:SetScript("OnClick", function(self)
		if GetTime() < confirmUntil then
			confirmUntil = 0
			self:SetText("Deal a new card")
			ns.dealCard()
			ns.say("Dealt a new card.")
		else
			confirmUntil = GetTime() + CONFIRM_SECONDS
			self:SetText("Click again to confirm")
			C_Timer.After(CONFIRM_SECONDS, function()
				if GetTime() >= confirmUntil then
					self:SetText("Deal a new card")
				end
			end)
		end
	end)
	return button
end

function ns.refreshSettings()
	if not settings then
		return
	end
	for _, checkbox in ipairs(settings.checkboxes) do
		checkbox:SetChecked(ns.db[checkbox.key])
	end
end

local function createSettings(cardFrame)
	settings = CreateFrame("Frame", nil, cardFrame, "BasicFrameTemplateWithInset")
	settings:SetSize(200, 214)
	settings:SetPoint("TOPLEFT", cardFrame, "TOPRIGHT", 2, 0)
	settings:EnableMouse(true)
	settings.TitleText:SetText("Settings")

	local anchor = CreateFrame("Frame", nil, settings)
	anchor:SetSize(1, 1)
	anchor:SetPoint("TOPLEFT", 10, -26)

	settings.checkboxes = {}
	for _, option in ipairs(CHECKBOXES) do
		local checkbox = createCheckbox(settings, option, anchor)
		table.insert(settings.checkboxes, checkbox)
		anchor = checkbox
	end

	createNewCardButton(settings)

	settings:SetScript("OnShow", ns.refreshSettings)
	settings:Hide()
end

function ns.toggleSettings(cardFrame)
	if not settings then
		createSettings(cardFrame)
	end
	settings:SetShown(not settings:IsShown())
end
