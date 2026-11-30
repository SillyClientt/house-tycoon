--!strict
local ChanceUtils = {}

local random = Random.new()

-- pick a key from the pool table
function ChanceUtils.PickKeyFromPool(Pool: {[any]: number}): any
	local weightedTable = {} :: {[any]: {Min: number, Max: number}}
	local totWeight = 0
	for key, weight in pairs(Pool) do
		weightedTable[key] = {
			Min = totWeight,
			Max = 0
		}
		
		totWeight += weight
		weightedTable[key].Max = totWeight
	end

	local rng = random:NextNumber(0, totWeight)
	local chosenKey: string
	for key, minMax in pairs(weightedTable) do
		if rng >= minMax.Min and rng < minMax.Max then
			chosenKey = key
			break
		end
	end

	return chosenKey
end

-- pick a key from the weighted pool table
function ChanceUtils.PickKeyFromPoolWithWeights(Pool: {[any]: {Weight: number, [string]: any}}): any
	local weightedTable = {} :: {[any]: {Min: number, Max: number}}
	local totWeight = 0
	for key, data in pairs(Pool) do
		weightedTable[key] = {
			Min = totWeight,
			Max = 0
		}
		
		totWeight += data.Weight
		weightedTable[key].Max = totWeight
	end

	local rng = random:NextNumber(0, totWeight)
	local chosenKey: string
	for key, minMax in pairs(weightedTable) do
		if rng >= minMax.Min and rng < minMax.Max then
			chosenKey = key
			break
		end
	end

	return chosenKey
end

return ChanceUtils
