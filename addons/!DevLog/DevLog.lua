-- Development only. Records Lua errors, blocked actions, Lua warnings and DevLog() calls
-- into the DevLogDB SavedVariable, which the game writes on /reload, logout or exit.
-- scripts/log reads it. The "!" in the folder name makes it load before other addons.

local MAX_ENTRIES = 1000

DevLogDB = DevLogDB or {}
local db = DevLogDB
db.entries = db.entries or {}
db.session = (db.session or 0) + 1

local session = db.session
local entries = db.entries
local seen = {}

-- Secret values can't be stored or inspected, so they're replaced by a marker.
local function text(value)
	if issecretvalue(value) then
		return "<secret>"
	end
	return tostring(value)
end

-- Repeats of the same entry in a session only bump its count.
local function record(kind, source, message, stack)
	local key = kind .. "\0" .. (source or "") .. "\0" .. message
	local entry = seen[key]
	if entry then
		entry.count = entry.count + 1
		return
	end
	entry = {
		key = key,
		session = session,
		time = time(),
		kind = kind,
		source = source,
		message = message,
		stack = stack,
		count = 1,
	}
	seen[key] = entry
	entries[#entries + 1] = entry
	if #entries > MAX_ENTRIES then
		local dropped = table.remove(entries, 1)
		if dropped.session == session then
			seen[dropped.key] = nil
		end
	end
end

local function addonOf(message)
	return message:match("AddOns[/\\]([^/\\]+)")
end

local previousHandler = geterrorhandler()
seterrorhandler(function(message, ...)
	-- The stack level where the error happened, computed the way Blizzard_ScriptErrors does.
	local errorHeight = GetErrorCallstackHeight()
	local level = GetCallstackHeight() - (errorHeight and errorHeight - 1 or 0)
	local stack = debugstack(level)
	pcall(function()
		local msg = text(message)
		record("error", addonOf(msg), msg, text(stack))
	end)
	if previousHandler then
		return previousHandler(message, ...)
	end
end)

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_ACTION_BLOCKED")
frame:RegisterEvent("ADDON_ACTION_FORBIDDEN")
frame:RegisterEvent("LUA_WARNING")
frame:SetScript("OnEvent", function(_, event, ...)
	if event == "LUA_WARNING" then
		local msg = text((...))
		record("warning", addonOf(msg), msg, nil)
	else
		local addon, func = ...
		record("blocked", text(addon), event .. ": " .. text(func), text(debugstack(2)))
	end
end)

--- Log a line for scripts/log. Addons call it through their own log() helper.
---@param source string addon name
---@param ... any
function DevLog(source, ...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = text((select(i, ...)))
	end
	record("log", text(source), table.concat(parts, " "), nil)
end

SLASH_DEVLOG1 = "/devlog"
SlashCmdList.DEVLOG = function(arg)
	if arg == "clear" then
		wipe(entries)
		wipe(seen)
		print("DevLog: cleared.")
	else
		print(("DevLog: session %d, %d entries. /devlog clear empties it."):format(session, #entries))
	end
end
