--!strict
local StringUtils = {}

local condensedCutoffs: {[string]: number} = {
	K = 1e3,
	M = 1e6,
	B = 1e9,
	T = 1e12,
	Qa = 1e15,
	Qi = 1e18,
	Sx = 1e21,
	Sp = 1e24,
	Oc = 1e27,
	N = 1e30,
}

-- change amount to condensed amount using suffix and 1 decimal after
function StringUtils.GetCondensedAmount(Amount: number): string
	local suffix = ''
	local min = 1

	for key, cutoff in pairs(condensedCutoffs) do
		if Amount >= cutoff and min < cutoff then
			min = cutoff
			suffix = key
		end
	end

	local newAmount = Amount / min
	local newText = StringUtils.TruncateToThreeDigits(newAmount)..suffix

	return newText
end

-- turn to uncondensed
function StringUtils.GetUncondensedAmount(Amount: string): number
	local amount = tonumber(Amount)
	
	if not amount then
		local suffix = Amount:sub(-1)
		local multiple = condensedCutoffs[suffix]
		
		if not multiple then
			suffix = Amount:sub(-2, -1)
			multiple = condensedCutoffs[suffix]
			
			amount = tonumber(Amount:sub(1, -3)) :: number
			amount *= multiple
		else
			amount = tonumber(Amount:sub(1, -2)) :: number
			amount *= multiple
		end
	end
	
	return amount :: number
end

-- turn amount to 3 digits
function StringUtils.TruncateToThreeDigits(Amount: number): string
	local str = tostring(Amount)
	local digitCount = 0
	local endPosition = 0

	-- Loop through the string character by character
	for i = 1, #str do
		local char = string.sub(str, i, i)
		endPosition = i

		-- Check if the character is a digit
		if string.match(char, "%d") then
			digitCount = digitCount + 1
		end

		-- Stop once we have captured exactly 3 digits
		if digitCount == 3 then
			break
		end
	end

	-- Cut the string up to the 3rd digit and convert it back to a number
	return string.sub(str, 1, endPosition)
end

return StringUtils
