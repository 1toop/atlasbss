return function()
	return {
		["Paper Planter"] = 1,
		["Ticket Planter"] = 2,
		["Sticker Planter"] = 3,
		["Festive Planter"] = 4,
		["Plastic Planter"] = 2,
		["Candy Planter"] = 4,
		["Red Clay Planter"] = 6,
		["Blue Clay Planter"] = 6,
		["Tacky Planter"] = 8,
		["Pesticide Planter"] = 10,
		["Hydroponic Planter"] = 12,
		["Heat-Treated Planter"] = 12,
		["Petal Planter"] = 14,
		["The Planter Of Plenty"] = 16,
		comforting = { "Pine Tree Forest", "Bamboo Field", "Dandelion Field" },
		invigorating = { "Pepper Patch", "Mountain Top Field", "Cactus Field", "Clover Field" },
		refreshing = { "Coconut Field", "Strawberry Field", "Blue Flower Field" },
		satisfying = { "Pumpkin Patch", "Pineapple Patch", "Sunflower Field" },
		motivating = { "Rose Field", "Spider Field", "Stump Field", "Mushroom Field" },
		timers = {},
		planters = {
			["Plastic Planter"] = {
				GrowthFields = {},
				NectarTypes = { satisfying = 1, comforting = 1, invigorating = 1, refreshing = 1, motivating = 1 },
			},
			["Ticket Planter"] = {
				GrowthFields = {},
				NectarTypes = { satisfying = 2, comforting = 2, invigorating = 2, refreshing = 2, motivating = 2 },
			},
			["Sticker Planter"] = {
				GrowthFields = {},
				NectarTypes = { satisfying = 2, comforting = 2, invigorating = 2, refreshing = 2, motivating = 2 },
			},
			["Festive Planter"] = {
				GrowthFields = {},
				NectarTypes = { satisfying = 3, comforting = 3, invigorating = 3, refreshing = 3, motivating = 3 },
			},
			["Candy Planter"] = {
				GrowthFields = { ["Coconut Field"] = 1.25, ["Strawberry Field"] = 1.25, ["Pineapple Patch"] = 1.25 },
				NectarTypes = { motivating = 1.2 },
			},
			["Red Clay Planter"] = {
				GrowthFields = {
					["Pepper Patch"] = 1.25,
					["Rose Field"] = 1.25,
					["Strawberry Field"] = 1.25,
					["Mushroom Field"] = 1.25,
				},
				NectarTypes = { invigorating = 1.2, satisfying = 1.2 },
			},
			["Blue Clay Planter"] = {
				GrowthFields = {
					["Blue Flower Field"] = 1.25,
					["Pine Tree Forest"] = 1.25,
					["Stump Field"] = 1.25,
					["Bamboo Field"] = 1.25,
				},
				NectarTypes = { refreshing = 1.2, comforting = 1.2 },
			},
			["Tacky Planter"] = {
				GrowthFields = {
					["Sunflower Field"] = 1.25,
					["Mushroom Field"] = 1.25,
					["Dandelion Field"] = 1.25,
					["Clover Field"] = 1.25,
					["Blue Flower Field"] = 1.25,
				},
				NectarTypes = { satisfying = 1.25, comforting = 1.25 },
			},
			["Pesticide Planter"] = {
				GrowthFields = { ["Strawberry Field"] = 1.3, ["Spider Field"] = 1.3, ["Bamboo Field"] = 1.3 },
				NectarTypes = { motivating = 1.3, satisfying = 1.3 },
			},
			["Hydroponic Planter"] = {
				GrowthFields = {
					["Blue Flower Field"] = 1.5,
					["Pine Tree Forest"] = 1.5,
					["Stump Field"] = 1.5,
					["Bamboo Field"] = 1.5,
				},
				NectarTypes = { refreshing = 1.4, comforting = 1.4 },
			},
			["Heat-Treated Planter"] = {
				GrowthFields = {
					["Pepper Patch"] = 1.5,
					["Rose Field"] = 1.5,
					["Strawberry Field"] = 1.5,
					["Mushroom Field"] = 1.5,
				},
				NectarTypes = { invigorating = 1.4, motivating = 1.4 },
			},
			["Petal Planter"] = {
				GrowthFields = {
					["Sunflower Field"] = 1.5,
					["Dandelion Field"] = 1.5,
					["Spider Field"] = 1.5,
					["Pineapple Patch"] = 1.5,
					["Coconut Field"] = 1.5,
				},
				NectarTypes = { satisfying = 1.5, comforting = 1.5 },
			},
			["The Planter Of Plenty"] = {
				GrowthFields = {
					["Mountain Top Field"] = 1.5,
					["Coconut Field"] = 1.5,
					["Pepper Patch"] = 1.5,
					["Stump Field"] = 1.5,
				},
				NectarTypes = {
					satisfying = 1.5,
					comforting = 1.5,
					invigorating = 1.5,
					refreshing = 1.5,
					motivating = 1.5,
				},
			},
		},
		swirled = {
			["Plastic Planter"] = { field = "Coconut Field", cooldown = 2628000 },
			["Candy Planter"] = { field = "Cactus Field", cooldown = 3110400 },
			["Red Clay Planter"] = { field = "Sunflower Field", cooldown = 2628000 },
			["Blue Clay Planter"] = { field = "Spider Field", cooldown = 2628000 },
			["Tacky Planter"] = { field = "Pumpkin Patch", cooldown = 2628000 },
			["Pesticide Planter"] = { field = "Strawberry Field", cooldown = 3110400 },
			["Heat-Treated Planter"] = { field = "Blue Flower Field", cooldown = 3110400 },
			["Hydroponic Planter"] = { field = "Mushroom Field", cooldown = 3110400 },
			["Petal Planter"] = { field = "Strawberry Field", cooldown = 2628000 },
		},
		caustic = {
			["Plastic Planter"] = { field = "Rose Field", cooldown = 2628000 },
			["Candy Planter"] = { field = "Mountain Top Field", cooldown = 3110400 },
			["Red Clay Planter"] = { field = "Clover Field", cooldown = 2628000 },
			["Blue Clay Planter"] = { field = "Clover Field", cooldown = 2628000 },
			["Tacky Planter"] = { field = "Bamboo Field", cooldown = 2628000 },
			["Heat-Treated Planter"] = { field = "Coconut Field", cooldown = 3110400 },
			["Hydroponic Planter"] = { field = "Coconut Field", cooldown = 3110400 },
			["Petal Planter"] = { field = "Dandelion Field", cooldown = 2628000 },
		},
	}
end
