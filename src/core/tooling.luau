--!strict

local geometryModule: typeof(require "./geometry")? = nil
local cubicBezierModule: typeof(require "./animation/cubic-bezier")? = nil
local springModule: typeof(require "./animation/spring")? = nil
local reportModule: typeof(require "./ownership/report")? = nil
local inspectModule: typeof(require "./ownership/inspect")? = nil
local profileModule: typeof(require "./reactive/profile")? = nil

local CoreTypes = require "./types"
local HostProtocol = require "./host"
local OwnerModule = require "./ownership/owner"
local Types = require "./reactive/types"
local nodes = require "./ownership/nodes"

local geometry = table.freeze {
	safeArea = function(
		viewport: Types.GeometrySize,
		insets: Types.GeometryInsets?,
		margin: number?
	): Types.GeometryFrame
		local loaded = geometryModule or require "./geometry"
		geometryModule = loaded
		return loaded.safeArea(viewport, insets, margin)
	end,
	fit = function(
		available: Types.GeometryBounds,
		desired: Types.GeometrySize,
		options: Types.GeometryFitOptions?
	): Types.GeometryFrame
		local loaded = geometryModule or require "./geometry"
		geometryModule = loaded
		return loaded.fit(available, desired, options)
	end,
	overlaps = function(a: Types.GeometryBounds, b: Types.GeometryBounds): boolean
		local loaded = geometryModule or require "./geometry"
		geometryModule = loaded
		return loaded.overlaps(a, b)
	end,
	contains = function(outer: Types.GeometryBounds, inner: Types.GeometryBounds): boolean
		local loaded = geometryModule or require "./geometry"
		geometryModule = loaded
		return loaded.contains(outer, inner)
	end,
	firstClear = function<T, R>(candidates: { T }, options: Types.GeometryClearOptions<R>?): (T?, number?)
		local loaded = geometryModule or require "./geometry"
		geometryModule = loaded
		return loaded.firstClear(candidates, options)
	end,
}

local function cubicBezier(x1: number, y1: number, x2: number, y2: number): CoreTypes.Easing
	local loaded = cubicBezierModule or require "./animation/cubic-bezier"
	cubicBezierModule = loaded
	return loaded(x1, y1, x2, y2)
end

local function createSpringState(position: { number }, arity: number): CoreTypes.SpringState
	local loaded = springModule or require "./animation/spring"
	springModule = loaded
	return loaded.createState(position, arity)
end

local function stepSpring(
	state: CoreTypes.SpringState,
	target: { number },
	delta: number,
	period: number,
	damping: number
): number
	local loaded = springModule or require "./animation/spring"
	springModule = loaded
	return loaded.step(state, target, delta, period, damping)
end

local function springAtRest(
	state: CoreTypes.SpringState,
	target: { number },
	reference: { number },
	tolerance: number
): boolean
	local loaded = springModule or require "./animation/spring"
	springModule = loaded
	return loaded.atRest(state, target, reference, tolerance)
end

local function springCoefficients(period: number, damping: number): (number, number)
	local loaded = springModule or require "./animation/spring"
	springModule = loaded
	return loaded.coefficients(period, damping)
end

local function inspectSnapshot(): Types.InspectReport
	local loaded = reportModule or require "./ownership/report"
	reportModule = loaded
	return loaded.snapshot()
end

local function inspectOwner(subject: OwnerModule.Owner): Types.InspectOwnerReport?
	local loaded = reportModule or require "./ownership/report"
	reportModule = loaded
	return loaded.owner(subject)
end

local function inspectOwned(subject: OwnerModule.Owner): nodes.OwnedCounts?
	local loaded = reportModule or require "./ownership/report"
	reportModule = loaded
	return loaded.owned(subject)
end

local function inspectNode(subject: HostProtocol.Node): Types.InspectNodeReport
	local loaded = reportModule or require "./ownership/report"
	reportModule = loaded
	return loaded.node(subject)
end

local function inspectFormat(report: Types.InspectReport): string
	local loaded = reportModule or require "./ownership/report"
	reportModule = loaded
	return loaded.format(report)
end

local function inspectData(report: Types.InspectReport): Types.InspectData
	local loaded = reportModule or require "./ownership/report"
	reportModule = loaded
	return loaded.data(report)
end

local inspect = {
	start = function(options: Types.InspectOptions?)
		local loaded = inspectModule or require "./ownership/inspect"
		inspectModule = loaded
		loaded.start(options)
	end,
	stop = function()
		local loaded = inspectModule or require "./ownership/inspect"
		inspectModule = loaded
		loaded.stop()
	end,
	active = function(): boolean
		return nodes.inspecting.active
	end,
	label = function(owner: OwnerModule.Owner, name: string)
		local loaded = inspectModule or require "./ownership/inspect"
		inspectModule = loaded
		loaded.label(owner, name)
	end,
	snapshot = inspectSnapshot,
	owner = inspectOwner,
	owned = inspectOwned,
	node = inspectNode,
	format = inspectFormat,
	data = inspectData,
}

local profile = {
	start = function(now: () -> number, options: Types.ProfileOptions?)
		local loaded = profileModule or require "./reactive/profile"
		profileModule = loaded
		loaded.start(now, options)
	end,
	stop = function(): Types.ProfileReport
		local loaded = profileModule or require "./reactive/profile"
		profileModule = loaded
		return loaded.stop()
	end,
	label = function(node: unknown, name: string)
		local loaded = profileModule or require "./reactive/profile"
		profileModule = loaded
		loaded.label(node, name)
	end,
	active = function(): boolean
		local loaded = profileModule or require "./reactive/profile"
		profileModule = loaded
		return loaded.isActive()
	end,
	format = function(report: Types.ProfileReport, limit: number?): string
		local loaded = profileModule or require "./reactive/profile"
		profileModule = loaded
		return loaded.format(report, limit)
	end,
	data = function(report: Types.ProfileReport): Types.ProfileData
		local loaded = profileModule or require "./reactive/profile"
		profileModule = loaded
		return loaded.data(report)
	end,
}

return {
	geometry = geometry,
	cubicBezier = cubicBezier,
	createSpringState = createSpringState,
	stepSpring = stepSpring,
	springAtRest = springAtRest,
	springCoefficients = springCoefficients,
	inspect = inspect,
	profile = profile,
}
