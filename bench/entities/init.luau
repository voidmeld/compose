--!strict

local Churn = require "@self/churn"
local Helpers = require "@self/../helpers"
local Integrated = require "@self/integrated"
local Relevance = require "@self/relevance"

local all: { Helpers.Scenario } = {
	Integrated,
	Relevance.sweep,
	Relevance.saturated,
	Churn.churnLight,
	Churn.churn,
	Churn.churnHeavy,
}

return all
