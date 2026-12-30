--!strict

local Types = require "./types"

type Node = Types.Node
type Reactor = Types.Reactor

local function describe(errors: { string }, heading: string): string
	if #errors == 1 then
		return errors[1]
	end
	local parts = { heading:format(#errors) }
	for index, message in errors do
		table.insert(parts, ("  [%d] %s"):format(index, message))
	end
	return table.concat(parts, "\n")
end

local function rearm(node: Node)
	if node.state == 3 or node.state == 4 then
		return
	end
	if node.state == nil then
		local producer = node[1]
		if producer ~= nil and producer.refresh ~= nil then
			rearm(producer)
		end
		return
	end
	node.state = 3
	local kind = node.kind
	if kind == 1 or kind == 2 then
		local version = node.version
		if version >= 0 then
			node.version = -1 - version
		end
	end
	local ver1 = node.ver1
	for slot = 1, if ver1 < 0 then -1 - ver1 else 1 do
		local producer = node[slot]
		if producer ~= nil and producer.refresh ~= nil then
			rearm(producer)
		end
	end
end

local function abandon(reactor: Reactor, resume: (() -> ())?)
	if resume ~= nil then
		resume()
	end
	local queue = reactor.queue
	for index = reactor.cursor + 1, reactor.count do
		rearm(queue[index])
	end
	for index = 1, reactor.count do
		queue[index].queued = false
	end
end

local function settleAll(pending: { Reactor }, settle: (Reactor) -> ())
	local errors: { string } = {}
	for _, reactor in pending do
		local ok, failure: unknown = pcall(settle, reactor)
		if not ok then
			table.insert(errors, tostring(failure))
		end
	end
	if #errors > 0 then
		error(describe(errors, "Compose: %d scheduling domains failed while settling one write:"), 0)
	end
end

return {
	describe = describe,
	abandon = abandon,
	settleAll = settleAll,
}
