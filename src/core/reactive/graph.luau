--!strict
--!native

local Edges = require "./edges"
local Effects = require "./effects"
local Listeners = require "./listeners"
local Nodes = require "./node"
local Propagation = require "./propagation"
local Tracking = require "./tracking"

export type PropWrite = Nodes.PropWrite
export type PropRead = Nodes.PropRead

return {
	nodes = Nodes,
	CLEAN = 0,
	CHECK = 1,
	DIRTY = 2,
	RETRY = 3,
	RELEASED = 4,
	clock = Edges.clock,
	nextVersion = Edges.nextVersion,
	observe = Edges.observe,
	coalesce = Edges.coalesce,
	trim = Edges.trim,
	dependencySpan = Edges.dependencySpan,
	markStale = Propagation.markStale,
	settleTouched = Propagation.settleTouched,
	countNotification = Propagation.countNotification,
	markRouterDirty = Tracking.markRouterDirty,
	markRouterClean = Tracking.markRouterClean,
	notANode = Tracking.notANode,
	use = Tracking.use,
	dependenciesMoved = Tracking.dependenciesMoved,
	refresh = Tracking.refresh,
	disposed = Tracking.disposed,
	same = Tracking.same,
	compare = Tracking.compare,
	evaluate = Effects.evaluate,
	runEffect = Effects.runEffect,
	runEffectIn = Effects.runEffectIn,
	release = Effects.release,
	untracked = Effects.untracked,
	listen = Listeners.listen,
	listenProp = Listeners.listenProp,
	listenMapped = Listeners.listenMapped,
}
