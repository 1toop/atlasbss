return function(planterName, fieldName, itemName)
	if
		(
			itemName ~= "Gumdrops"
			or not (
				planterName == "The Planter Of Plenty"
				or planterName == "Candy Planter"
				or fieldName == "Stump Field"
			)
		)
		and (itemName ~= "Blueberry" or not (fieldName == "Blue Flower Field" or fieldName == "Bamboo Field" or fieldName == "Stump Field" or fieldName == "Pine Tree Forest"))
		and (itemName ~= "Strawberry" or not (fieldName == "Mushroom Field" or fieldName == "Strawberry Field" or fieldName == "Rose Field" or fieldName == "Pepper Patch"))
		and (itemName ~= "Pineapple" or fieldName ~= "Pineapple Patch")
		and (itemName ~= "SunflowerSeed" or not (planterName == "Tacky Planter" or fieldName == "Sunflower Field"))
		and (itemName ~= "Honeysuckle" or not (planterName == "Blue Clay Planter" or fieldName == "Sunflower Field" or fieldName == "Blue Flower Field" or fieldName == "Rose Field"))
		and (itemName ~= "Stinger" or (planterName ~= "Heat-Treated Planter" or fieldName ~= "Cactus Field") and not (fieldName == "Cactus Field" or fieldName == "Rose Field"))
		and (itemName ~= "Whirligig" or fieldName ~= "Pine Tree Forest")
		and (itemName ~= "Micro-Converter" or not (planterName == "The Planter Of Plenty" or not (planterName ~= "Blue Clay Planter" or fieldName ~= "Spider Field")))
		and (itemName ~= "JellyBeans" or not (planterName == "The Planter Of Plenty" or planterName == "Petal Planter" or planterName == "Candy Planter"))
		and (itemName ~= "BlueExtract" or planterName ~= "Hydroponic Planter")
		and (itemName ~= "RedExtract" or not (planterName == "Heat-Treated Planter" or planterName == "Red Clay Planter"))
		and (itemName ~= "Glue" or planterName ~= "Candy Planter" or fieldName ~= "Stump Field")
		and (itemName ~= "Oil" or not (planterName == "Hydroponic Planter" or fieldName == "Sunflower Field"))
		and (itemName ~= "Enzymes" or not (planterName == "Heat-Treated Planter" or fieldName == "Pineapple Patch"))
		and (
			itemName ~= "Neonberry"
			or not (planterName == "The Planter Of Plenty" or planterName == "Pesticide Planter")
		)
	then
		return
	end
	return true
end
