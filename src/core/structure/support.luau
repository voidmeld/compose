--!strict
--!native

local Active = require "../ownership/active"
local Children = require "../runtime/children"
local Host = require "../host"
local Owner = require "../ownership/owner"
local Types = require "../reactive/types"
local cellModule = require "../reactive/cell"

local errorsModule: typeof(require "./support-errors")? = nil

local function errors(): typeof(require "./support-errors")
	local loaded = errorsModule or require "./support-errors"
	errorsModule = loaded
	return loaded
end

local function ownerFor(primitive: string): Owner.Owner
	local owner = Active.current()
	if owner == nil then
		return errors().noOwner(primitive)
	end
	return owner
end

local function mountPointOf(mountPoint: Children.MountPoint, primitive: string): Children.MountPoint
	if type(mountPoint) == "table" and mountPoint.insert ~= nil then
		return mountPoint
	end
	return errors().noMountPoint(mountPoint, primitive)
end

local function writableOf<T>(value: Types.Value<T>, primitive: string, field: string): Types.Value<T>
	if type(value) == "table" and type(value.set) == "function" then
		return value
	end
	return errors().notWritable(value, primitive, field)
end

local function sourceOf<T>(value: Types.Source<T>, primitive: string, field: string): Types.Body<T>
	if type(value) == "function" then
		return value
	end
	if cellModule.isValue(value) then
		local readable = value
		return function(use: Types.Use): T
			return use(readable)
		end
	end
	return errors().notReadable(value, primitive, field)
end

local function builderOf<F>(value: F, primitive: string, field: string): F
	local original = value
	if type(value) == "function" then
		return original
	end
	return errors().notABuilder(value, primitive, field)
end

local function mountBuilder(
	mountPoint: Children.MountPoint,
	parent: Owner.Owner,
	builder: () -> Host.Node | Children.Directive,
	primitive: string
): Types.Dispose
	local owner = Owner.createChild(parent)
	local ok, produced = pcall(Active.withOwner, owner, builder)
	if not ok then
		Owner.dispose(owner)
		error(produced, 0)
	end

	if type(produced) == "function" then
		local mounted, err: unknown = pcall(Active.runWith, owner, produced, mountPoint)
		if not mounted then
			Owner.dispose(owner)
			error(err, 0)
		end
		return Owner.disposer(owner)
	end

	local kind = type(produced)
	if kind ~= "table" and kind ~= "userdata" then
		Owner.dispose(owner)
		return errors().notABranch(produced, primitive)
	end

	local inserted, err: unknown = pcall(mountPoint.insert, produced, 1)
	if not inserted then
		Owner.dispose(owner)
		error(err, 0)
	end
	Owner.own(owner, function()
		mountPoint.remove(produced)
	end)
	return Owner.disposer(owner)
end

local function optionsOf<T>(value: T, primitive: string, fields: string): T
	if cellModule.isValue(value) then
		return errors().sourceAsOptions(primitive, fields)
	end
	if type(value) == "table" then
		return value
	end
	return errors().notOptions(value, primitive, fields)
end

local function noUnknownFields(options: unknown, primitive: string, known: { [string]: true })
	assert(type(options) == "table")
	for field in options do
		if type(field) ~= "string" or known[field] == nil then
			errors().unknownOption(field, primitive, known)
		end
	end
end

return {
	ownerFor = ownerFor,
	mountPointOf = mountPointOf,
	writableOf = writableOf,
	mountBuilder = mountBuilder,
	sourceOf = sourceOf,
	builderOf = builderOf,
	optionsOf = optionsOf,
	noUnknownFields = noUnknownFields,
}
