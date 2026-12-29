--!strict

local Dense = require "@self/dense"
local EntityLabels = require "@self/entity-labels"
local Helpers = require "@self/../helpers"
local Mixed = require "@self/mixed"
local Spatial = require "@self/spatial"
local Scene2d = require "@self/scene-2d"
local Virtual = require "@self/virtual"

local all: { Helpers.Scenario } = {
	Dense,
	Scene2d,
	EntityLabels.full,
	EntityLabels.sparse,
	Virtual.filteredList,
	Virtual.grid,
	Mixed.animatedNavigation,
	Mixed.sessionCycle,
	Mixed.inspector,
	Spatial,
}

return all
