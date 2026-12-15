local addonName, ns = ...

ns.SIZE = 4

-- Rows, columns and both diagonals, as lists of cell indexes (1..16).
ns.lines = {}
do
	local size = ns.SIZE
	local diagonal, antiDiagonal = {}, {}
	for i = 1, size do
		local row, column = {}, {}
		for j = 1, size do
			row[j] = (i - 1) * size + j
			column[j] = (j - 1) * size + i
		end
		table.insert(ns.lines, row)
		table.insert(ns.lines, column)
		diagonal[i] = (i - 1) * size + i
		antiDiagonal[i] = (i - 1) * size + (size - i + 1)
	end
	table.insert(ns.lines, diagonal)
	table.insert(ns.lines, antiDiagonal)
end

local function today()
	return date("%Y-%m-%d")
end

local function shuffle(list)
	for i = #list, 2, -1 do
		local j = math.random(i)
		list[i], list[j] = list[j], list[i]
	end
	return list
end

function ns.dealCard()
	local byCategory = {}
	for _, square in ipairs(ns.squares) do
		byCategory[square.category] = byCategory[square.category] or {}
		table.insert(byCategory[square.category], square.id)
	end

	local picked = {}
	for category, count in pairs(ns.dealCounts) do
		local pool = shuffle(byCategory[category])
		for i = 1, count do
			table.insert(picked, pool[i])
		end
	end

	ns.card = {
		date = today(),
		squares = shuffle(picked),
		progress = {},
		done = {},
		sets = {},
		lines = {},
	}
	TyrBingoCardDB.card = ns.card
	ns.log("dealt card", table.concat(ns.card.squares, ", "))
	ns.refreshUI()
end

local function cardIsValid(card)
	if not card or type(card.squares) ~= "table" or #card.squares ~= ns.SIZE * ns.SIZE then
		return false
	end
	for _, id in ipairs(card.squares) do
		if not ns.squaresByID[id] then
			return false
		end
	end
	return true
end

-- Loads the saved card, or deals a new one if it's missing, out of date, or
-- the daily card is from another day.
function ns.loadCard()
	local card = TyrBingoCardDB.card
	if not cardIsValid(card) or (ns.db.daily and card.date ~= today()) then
		ns.dealCard()
		if ns.db.daily then
			ns.say("A new bingo card for today is ready. Type /tbingo to see it.")
		end
		return
	end
	ns.card = card
end

-- Starts a new day's card if one is due. Checked whenever progress is made,
-- so playing past midnight rolls over to the new card.
local function rolloverIfDue()
	if ns.db.daily and ns.card.date ~= today() then
		ns.loadCard()
	end
end

local function cellOf(id)
	for index, cellID in ipairs(ns.card.squares) do
		if cellID == id then
			return index
		end
	end
end

local function isCellDone(index)
	return ns.card.done[ns.card.squares[index]] == true
end

local function checkLines()
	local newLines = 0
	for lineIndex, line in ipairs(ns.lines) do
		if not ns.card.lines[lineIndex] then
			local complete = true
			for _, cell in ipairs(line) do
				if not isCellDone(cell) then
					complete = false
					break
				end
			end
			if complete then
				ns.card.lines[lineIndex] = true
				newLines = newLines + 1
			end
		end
	end

	local filled = 0
	for _ in pairs(ns.card.done) do
		filled = filled + 1
	end
	if filled == ns.SIZE * ns.SIZE and not ns.card.blackout then
		ns.card.blackout = true
		ns.celebrate("blackout")
	elseif newLines > 0 then
		ns.celebrate("line", newLines)
	end
end

local function complete(id)
	ns.card.done[id] = true
	local square = ns.squaresByID[id]
	ns.log("square done", id)
	ns.celebrate("square", square.text)
	checkLines()
end

function ns.isOnCard(id)
	return ns.card ~= nil and cellOf(id) ~= nil and not ns.card.done[id]
end

-- Adds to a square's counter. Does nothing for squares that aren't on the
-- card or are already done.
function ns.advance(id, amount)
	if not ns.card then
		return
	end
	rolloverIfDue()
	if not ns.isOnCard(id) then
		return
	end
	local square = ns.squaresByID[id]
	local progress = math.min((ns.card.progress[id] or 0) + (amount or 1), square.goal)
	ns.card.progress[id] = progress
	if progress >= square.goal then
		complete(id)
	end
	ns.refreshUI()
end

-- Counts distinct values, such as zone names, toward a square.
function ns.addDistinct(id, value)
	if not ns.card or value == nil or value == "" then
		return
	end
	rolloverIfDue()
	if not ns.isOnCard(id) then
		return
	end
	local set = ns.card.sets[id] or {}
	ns.card.sets[id] = set
	if not set[value] then
		set[value] = true
		ns.advance(id, 1)
	end
end

function ns.lineCount()
	local count = 0
	for _ in pairs(ns.card.lines) do
		count = count + 1
	end
	return count
end
