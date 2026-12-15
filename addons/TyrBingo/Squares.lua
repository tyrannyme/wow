local addonName, ns = ...

-- Every square that can appear on a card. `goal` defaults to 1. `money`
-- squares count copper and show their progress as coins.
-- Each card takes `ns.dealCounts[category]` squares from each category.
ns.squares = {
	-- Everyday play
	{ id = "loot_green", category = "everyday", text = "Loot a green item", desc = "Loot an item of uncommon (green) quality or better." },
	{ id = "quest_1", category = "everyday", text = "Turn in a quest", desc = "Complete any quest." },
	{ id = "quest_5", category = "everyday", text = "Turn in 5 quests", desc = "Complete five quests.", goal = 5 },
	{ id = "level_up", category = "everyday", text = "Ding!", desc = "Gain a level." },
	{ id = "hearth", category = "everyday", text = "Hearth home", desc = "Use your Hearthstone." },
	{ id = "flight", category = "everyday", text = "Take a flight", desc = "Fly somewhere with a flight master." },
	{ id = "earn_gold", category = "everyday", text = "Earn 1 gold", desc = "Earn 1 gold from any source. Spending doesn't count against you.", goal = 10000, money = true },
	{ id = "vendor", category = "everyday", text = "Visit a vendor", desc = "Open a vendor's window." },
	{ id = "repair", category = "everyday", text = "Repair your gear", desc = "Repair all your gear at a vendor." },
	{ id = "learn_spell", category = "everyday", text = "Learn something new", desc = "Learn a new spell, ability or recipe." },
	{ id = "rest", category = "everyday", text = "Rest up", desc = "Enter an inn or a capital city." },
	{ id = "campfire", category = "everyday", text = "Rest at a campfire", desc = "Get Camp Benefits from resting at a camp." },

	-- Silly mishaps
	{ id = "err_facing", category = "mishap", text = "Wrong way!", desc = "Get the \"facing the wrong way\" error." },
	{ id = "err_range", category = "mishap", text = "Out of range", desc = "Get an \"out of range\" error." },
	{ id = "err_bags", category = "mishap", text = "Bags are full", desc = "Try to pick something up with full bags." },
	{ id = "err_power", category = "mishap", text = "Not enough mana", desc = "Run out of mana, rage or energy for an ability." },
	{ id = "err_moving", category = "mishap", text = "Can't while moving", desc = "Try to cast something while moving." },
	{ id = "err_sight", category = "mishap", text = "Not in line of sight", desc = "Get a \"not in line of sight\" error." },
	{ id = "die", category = "mishap", text = "Die", desc = "Die. It happens." },
	{ id = "fall_death", category = "mishap", text = "Die from falling", desc = "Fall to your death." },
	{ id = "long_fall", category = "mishap", text = "Big drop", desc = "Fall for 3 seconds and live." },
	{ id = "breath", category = "mishap", text = "Hold your breath", desc = "Stay underwater long enough for the breath bar to show." },
	{ id = "fatigue", category = "mishap", text = "Too far out", desc = "Swim into deep water until the fatigue bar shows." },
	{ id = "ghost", category = "mishap", text = "Back from the dead", desc = "Come back to life after running as a ghost." },

	-- Exploration and social
	{ id = "subzones", category = "explore", text = "Visit 5 places", desc = "Visit 5 different subzones.", goal = 5 },
	{ id = "zones", category = "explore", text = "Visit 3 zones", desc = "Visit 3 different zones.", goal = 3 },
	{ id = "swim", category = "explore", text = "Go for a swim", desc = "Swim in any water." },
	{ id = "dance", category = "explore", text = "/dance", desc = "Dance." },
	{ id = "emotes", category = "explore", text = "5 emotes", desc = "Use 5 different emotes.", goal = 5 },
	{ id = "whisper", category = "explore", text = "Get a whisper", desc = "Receive a whisper from another player." },
	{ id = "group", category = "explore", text = "Join a group", desc = "Join a party or raid." },
	{ id = "duel", category = "explore", text = "Duel", desc = "Finish a duel, win or lose." },
	{ id = "buff_player", category = "explore", text = "Buff a player", desc = "Cast a buff on another player out in the world (not in a dungeon). Target them first." },
	{ id = "trade", category = "explore", text = "Trade", desc = "Open a trade window with another player." },
	{ id = "jump", category = "explore", text = "Jump 100 times", desc = "Jump 100 times.", goal = 100 },

	-- Fishing
	{ id = "fish_1", category = "fishing", text = "Catch a fish", desc = "Catch anything while fishing." },
	{ id = "fish_10", category = "fishing", text = "Catch 10 fish", desc = "Catch 10 times while fishing.", goal = 10 },
	{ id = "fish_junk", category = "fishing", text = "Fish up junk", desc = "Catch a grey item while fishing." },
	{ id = "fish_zones", category = "fishing", text = "Fish in 2 zones", desc = "Catch something in 2 different zones.", goal = 2 },
	{ id = "fish_night", category = "fishing", text = "Night fishing", desc = "Catch something between 9 PM and 5 AM server time." },
}

ns.dealCounts = { everyday = 5, mishap = 4, explore = 4, fishing = 3 }

ns.squaresByID = {}
for _, square in ipairs(ns.squares) do
	square.goal = square.goal or 1
	ns.squaresByID[square.id] = square
end
