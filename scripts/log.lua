-- Prints DevLogDB from a !DevLog SavedVariables file. Run through scripts/log.
local path = arg[1]
local all, addon = false, nil
for i = 2, #arg do
	if arg[i] == "--all" then
		all = true
	else
		addon = arg[i]
	end
end

-- The file is plain data, but load it with no globals anyway.
local env = {}
local chunk = assert(loadfile(path))
setfenv(chunk, env)
chunk()

local db = env.DevLogDB or {}
local session = db.session or 0
local shown = 0
for _, entry in ipairs(db.entries or {}) do
	if (all or entry.session == session) and (not addon or entry.source == addon) then
		shown = shown + 1
		local count = entry.count > 1 and (" x" .. entry.count) or ""
		local source = entry.source and (" " .. entry.source) or ""
		print(("#%d %s %s%s%s"):format(entry.session, os.date("%H:%M:%S", entry.time), entry.kind, count, source))
		print("  " .. entry.message:gsub("\n", "\n  "))
		if entry.stack and entry.stack ~= "" then
			print("  " .. entry.stack:gsub("\n$", ""):gsub("\n", "\n  "))
		end
	end
end
if shown == 0 then
	print(("Nothing recorded%s in %s."):format(addon and (" for " .. addon) or "", all and "any session" or ("session " .. session)))
end
