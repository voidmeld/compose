--!strict

local Inspect = require "./inspect"
local Host = require "../host"
local Nodes = require "./nodes"
local Owner = require "./owner"

export type OwnerReport = Inspect.OwnerReport
export type NodeReport = Inspect.NodeReport
export type Report = Inspect.Report
export type OwnedCounts = Nodes.OwnedCounts
export type Data = Inspect.Data

local EMPTY: Report = {
	active = false,
	mounts = {},
	detached = {},
	outstandingMounts = 0,
	trackedNodes = 0,
	pending = 0,
	droppedOwners = 0,
	droppedNodes = 0,
}

local function describe(
	records: { [Owner.Owner]: Inspect.Record },
	owner: Owner.Owner,
	seen: { [unknown]: true }
): OwnerReport
	local record = records[owner]
	local report: OwnerReport = {
		id = record.id,
		label = record.label,
		holding = 0,
		disposed = false,
		owned = 0,
		adopted = 0,
		borrowed = 0,
		watches = 0,
		cleanups = 0,
		children = {},
		totalHolding = 0,
		totalOwned = 0,
		totalAdopted = 0,
		totalBorrowed = 0,
		totalWatches = 0,
		totalCleanups = 0,
		descendants = 0,
		unclassified = 0,
	}
	if seen[owner] then
		return report
	end
	seen[owner] = true

	local ok = pcall(function()
		report.holding = Owner.size(owner)
		report.disposed = Owner.isDisposed(owner)
	end)
	if not ok then
		report.holding = 0
	end
	report.owned, report.totalOwned = record.owned, record.owned
	report.adopted, report.totalAdopted = record.adopted, record.adopted
	report.borrowed, report.totalBorrowed = record.borrowed, record.borrowed
	report.watches, report.totalWatches = record.watches, record.watches
	report.cleanups, report.totalCleanups = record.cleanups, record.cleanups
	report.totalHolding = report.holding
	local classified = record.owned
		+ record.adopted
		+ record.borrowed
		+ record.watches
		+ record.cleanups
		+ record.childCount
	report.unclassified = math.max(0, report.holding - classified)

	local sorted: { Owner.Owner } = {}
	for candidate in record.children do
		if records[candidate] ~= nil then
			table.insert(sorted, candidate)
		end
	end
	table.sort(sorted, function(left: Owner.Owner, right: Owner.Owner): boolean
		return records[left].id < records[right].id
	end)
	report.descendants = #sorted
	for index, candidate in sorted do
		local child = describe(records, candidate, seen)
		report.children[index] = child
		report.totalHolding += child.totalHolding
		report.totalOwned += child.totalOwned
		report.totalAdopted += child.totalAdopted
		report.totalBorrowed += child.totalBorrowed
		report.totalWatches += child.totalWatches
		report.totalCleanups += child.totalCleanups
		report.descendants += child.descendants
	end
	return report
end

local function snapshot(): Report
	local held = Inspect.__state()
	if held == nil then
		return EMPTY
	end

	local mounts: { OwnerReport } = {}
	local detached: { OwnerReport } = {}
	local seen: { [unknown]: true } = {}
	for index = 1, held.orderedCount do
		local owner = held.ordered[index]
		if owner == nil then
			continue
		end
		local record = held.records[owner]
		if record == nil or seen[owner] then
			continue
		end
		if record.isMount then
			table.insert(mounts, describe(held.records, owner, seen))
		elseif not record.isChild then
			table.insert(detached, describe(held.records, owner, seen))
		end
	end

	return {
		active = true,
		mounts = mounts,
		detached = detached,
		outstandingMounts = Owner.rootSize(),
		trackedNodes = Nodes.trackedCount(),
		pending = 0,
		droppedOwners = held.droppedOwners,
		droppedNodes = held.droppedNodes,
	}
end

local function node(subject: Host.Node): NodeReport
	local custody = Nodes.custodyOf(subject)
	local label = Nodes.labelOf(subject)
	local held = Inspect.__state()
	local record = if held ~= nil then held.nodeOwner[subject] else nil

	local because: string
	if custody == "borrowed" then
		local name = if label ~= nil then ("%q"):format(label) else "this node"
		because = ("Compose will never destroy %s: it is borrowed. Whatever created it "):format(name)
			.. "is what has to end it."
	elseif record == nil then
		because = ("Compose will destroy this node when its owner is disposed (custody %q), but "):format(custody)
			.. "which owner holds it was not recorded -- the inspector was not running when it was taken on."
	else
		local name = record.label or ("owner#%d"):format(record.id)
		because = ("Compose will destroy this node when %s is disposed (custody %q). It is alive "):format(
			name,
			custody
		) .. "because that owner is."
	end
	return {
		custody = custody,
		label = label,
		ownerId = if record ~= nil then record.id else nil,
		ownerLabel = if record ~= nil then record.label else nil,
		because = because,
	}
end

local function owner(subject: Owner.Owner): OwnerReport?
	local held = Inspect.__state()
	if held == nil or held.records[subject] == nil then
		return nil
	end
	return describe(held.records, subject, {})
end

local function owned(subject: Owner.Owner): OwnedCounts?
	if Inspect.__state() == nil then
		return nil
	end
	return Nodes.ownedCounts(subject)
end

local function amount(count: number, noun: string, suffix: string?): string
	return ("%d %s%s"):format(count, noun, if count == 1 then "" else suffix or "s")
end

local function renderOwner(out: { string }, entry: OwnerReport, depth: number)
	local indent = string.rep("  ", depth)
	local name = entry.label or ("owner#%d"):format(entry.id)
	local ended = if entry.disposed then "  (disposed)" else ""
	table.insert(out, ("%s%s  holding %d%s"):format(indent, name, entry.holding, ended))

	if depth == 1 and entry.descendants > 0 then
		table.insert(
			out,
			("%s  tree: %s owned, %d adopted, %d borrowed, %s, %s, %s"):format(
				indent,
				amount(entry.totalOwned, "node"),
				entry.totalAdopted,
				entry.totalBorrowed,
				amount(entry.totalWatches, "watch", "es"),
				amount(entry.totalCleanups, "cleanup"),
				amount(entry.descendants, "owner")
			)
		)
	end

	local parts: { string } = {}
	local function part(count: number, text: string)
		if count > 0 then
			table.insert(parts, text)
		end
	end
	part(entry.owned, amount(entry.owned, "owned node"))
	part(entry.adopted, ("%d adopted"):format(entry.adopted))
	part(entry.borrowed, ("%d borrowed"):format(entry.borrowed))
	part(entry.watches, amount(entry.watches, "watch", "es"))
	part(entry.cleanups, amount(entry.cleanups, "cleanup"))
	part(#entry.children, amount(#entry.children, "child owner"))
	if #parts > 0 then
		table.insert(out, ("%s  %s"):format(indent, table.concat(parts, ", ")))
	end
	if entry.unclassified > 0 then
		table.insert(
			out,
			("%s  %d unclassified -- registered before the inspector started, or a kind it does not track"):format(
				indent,
				entry.unclassified
			)
		)
	end

	for _, subject in entry.children do
		renderOwner(out, subject, depth + 1)
	end
end

local function format(report: Report): string
	if not report.active then
		return "compose inspect: not running\n"
	end

	local out: { string } = {
		("compose inspect: %d outstanding mount(s), %d node(s) with recorded custody, %d pending"):format(
			report.outstandingMounts,
			report.trackedNodes,
			report.pending
		),
	}
	if report.droppedOwners > 0 or report.droppedNodes > 0 then
		table.insert(
			out,
			("  capture dropped at the cap: %d owner(s), %d node(s); counts below are incomplete"):format(
				report.droppedOwners,
				report.droppedNodes
			)
		)
	end
	table.insert(out, "")
	table.insert(out, if #report.mounts == 0 then "mounts: none" else "mounts:")
	for _, entry in report.mounts do
		renderOwner(out, entry, 1)
	end
	if #report.detached > 0 then
		table.insert(out, "")
		table.insert(out, "owners held outside any mount:")
		for _, entry in report.detached do
			renderOwner(out, entry, 1)
		end
	end

	return table.concat(out, "\n") .. "\n"
end

local function copyOwners(entries: { OwnerReport }): { OwnerReport }
	local copies: { OwnerReport } = {}
	for index, entry in entries do
		local copy = table.clone(entry)
		copy.children = copyOwners(entry.children)
		copies[index] = copy
	end
	return copies
end

local function data(report: Report): Data
	return {
		schemaVersion = 1,
		active = report.active,
		outstandingMounts = report.outstandingMounts,
		trackedNodes = report.trackedNodes,
		pending = report.pending,
		droppedOwners = report.droppedOwners,
		droppedNodes = report.droppedNodes,
		mounts = copyOwners(report.mounts),
		detached = copyOwners(report.detached),
	}
end

return {
	snapshot = snapshot,
	node = node,
	owner = owner,
	owned = owned,
	format = format,
	data = data,
}
