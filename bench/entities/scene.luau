--!strict

local Environment = require "../cost-model"

local AUTHORED_PARTS = 12

local function authored(Instance: Environment.InstanceFactory, name: string): Environment.Instance
	local model = Instance.new "Model"
	model.Name = name
	for index = 1, AUTHORED_PARTS do
		local part = Instance.new "MeshPart"
		part.Name = ("Piece%d"):format(index)
		part.Position = index * 3
		part.Transparency = 0
		part.Parent = model
	end
	return model
end

local function drawsMesh(tier: number): boolean
	return tier ~= 3
end

local function transparencyFor(tier: number): number
	return if tier == 1 then 0 elseif tier == 2 then 0.25 else 0.75
end

export type LogEntry = { id: number, text: string }

local function logLine(id: number, tick: number, source: number, amount: number): LogEntry
	return { id = id, text = ("%d: %d changed by %d"):format(tick, source, amount) }
end

return {
	SUMMARY_ROWS = 40,
	BURST_LOG_LINES = 16,
	LOG_WINDOW = 32,
	FLOATING_TEXT_SLOTS = 24,
	METERS = 6,
	EFFECT_SLOTS = 16,
	authored = authored,
	drawsMesh = drawsMesh,
	transparencyFor = transparencyFor,
	logLine = logLine,
}
