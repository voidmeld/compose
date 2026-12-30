--!strict

local Active = require "./ownership/active"
local Evaluation = require "./reactive/evaluation"
local Tracking = require "./reactive/tracking"
local Watch = require "./reactive/watch"
local Dynamic = Evaluation.dynamic
local loadDiagnostics = Evaluation.diagnostics

local function cleanup(value: unknown): Evaluation.Dispose
	local teardown: Evaluation.Dispose
	if type(value) == "function" then
		teardown = Dynamic.teardown(value)
	elseif type(value) == "table" then
		local object = value
		if type(Dynamic.read(object, "destroy")) == "function" then
			teardown = function()
				Dynamic.invoke(Dynamic.read(object, "destroy"), object)
			end
		elseif type(Dynamic.read(object, "dispose")) == "function" then
			teardown = function()
				Dynamic.invoke(Dynamic.read(object, "dispose"), object)
			end
		else
			return loadDiagnostics().raise("owner/uncleanable", "cleanup was given a table it cannot tear down", {
				actual = "table with neither destroy nor dispose",
				expected = "a function, or a table with a destroy or dispose method",
			})
		end
	else
		local diag = loadDiagnostics()
		return diag.raise("owner/uncleanable", "cleanup was given something it cannot tear down", {
			actual = diag.describe(value),
			expected = "a function, or a table with a destroy or dispose method",
		})
	end
	local holder = Active.current()
	if holder ~= nil and Evaluation.inspecting.active then
		(require "./ownership/inspect").cleanup(holder)
	end
	return Active.own(teardown, "cleanup")
end

local function sampleRead<T>(node: Evaluation.ReadOnlyValue<T>): T
	if Evaluation.nodes.isNode(node) then
		return node:peek()
	end
	return Tracking.notANode("the reader Compose.sample passes to a body", node)
end

local function sample<T>(source: Evaluation.Source<T>): T
	if type(source) ~= "function" then
		if Evaluation.nodes.isNode(source) then
			return source:peek()
		end
		local diag = loadDiagnostics()
		local actual = diag.describe(source)
		return diag.raise("reactive/not-a-source", ("Compose.sample was given a %s it cannot read"):format(actual), {
			actual = actual,
			expected = "a cell, a formula, or a function taking `use`",
			contract = "sample reads a source's current value once, without recording a dependency",
			fix = "pass the cell or formula itself, or a body that reads one",
		})
	end
	local body = source
	return Watch.sample(function(): T
		return body(sampleRead)
	end)
end

local function bindOwner<Args..., Rets...>(body: (Args...) -> Rets...): (Args...) -> Rets...
	if type(body) ~= "function" then
		local diag = loadDiagnostics()
		return diag.raise("owner/bind-body-not-a-function", "bindOwner expects the function to bind", {
			actual = diag.describe(body),
			expected = "a function to run later under the owner active now",
			contract = "bindOwner exists to carry one callback back into its owner; there is nothing else to bind",
		})
	end
	local owner = Active.current()
	if owner == nil then
		return loadDiagnostics().raise("owner/no-active-owner", "bindOwner has no owner to bind to", {
			contract = "a bound callback re-enters the owner that created it, so there has to be one to capture",
			fix = "call Compose.bindOwner inside the component or mount whose owner the callback belongs to",
		})
	end
	return Active.bind(owner, body)
end

return {
	cleanup = cleanup,
	sample = sample,
	bindOwner = bindOwner,
}
