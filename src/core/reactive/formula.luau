--!strict
--!native

local Dynamic = require "../dynamic"
local Graph = require "./graph"
local Nodes = Graph.nodes
local Types = require "./types"
local Owner = require "../ownership/owner"
local diagnostics = require "../raise"

type Node = Types.Node

local DIRTY = Graph.DIRTY
local RELEASED = 4
local refresh = Graph.refresh
local releaseReactive = require("./watch").releaseReactive

local FORMULA = {}
FORMULA.__index = FORMULA
FORMULA.kind = 1
FORMULA.groupReactor = false
FORMULA.refresh = refresh

function FORMULA.peek(self: Node): unknown
	if self.state ~= Graph.CLEAN then
		refresh(self)
		if self.state == RELEASED then
			Graph.disposed()
		end
	end
	return self.value
end

local function readOnly(_self: unknown): ()
	return diagnostics().raise("reactive/read-only", "a formula cannot be set", {
		contract = "a formula derives its value from what it reads",
		fix = "set a cell the formula reads, or use a cell instead",
	})
end

FORMULA.set = readOnly
FORMULA.update = readOnly

Nodes.adopt(FORMULA)

local function dispose(self: Node)
	local owner = self.owner
	if owner ~= nil then
		self.owner = nil
		Owner.unholdSubject(owner, self)
	end
	local ver = self.version
	if ver ~= nil and ver >= 0 then
		self.version = -1 - ver
	end
	Graph.release(self)
	self.value = nil
	self.equals = nil
end

local function cutoff(self: Node)
	local node = self
	if self.state == RELEASED or self.first == nil then
		return
	end
	local ver = self.version or 0
	local before = if ver < 0 then -1 - ver else ver
	local ok = pcall(refresh, node)
	if not ok or self.version ~= before then
		Graph.markStale(self, Graph.DIRTY)
	end
end

function FORMULA.dispose(self: Node)
	dispose(self)
end

function FORMULA.drop(self: Node)
	if self.state ~= RELEASED then
		self.owner = nil
		dispose(self)
	end
end

local function formula(body: (use: Types.NodeUse) -> unknown, equals: unknown, owner: Owner.Owner?): Node
	local node: Node = {
		nil,
		nil,
		version = -1,
		state = DIRTY,
		body = body,
		value = nil,
		ver1 = nil,
	}
	if equals ~= nil then
		node.equals = equals
		node.cutoff = cutoff
		node.kind = 2
	end
	setmetatable(node, FORMULA)
	if owner ~= nil then
		node.owner = owner
		Owner.holdSubject(owner, releaseReactive, node)
	end
	return node
end

return Dynamic.formula(formula)
