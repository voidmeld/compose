--!strict

local ERROR: "error" = "error"
local NAME = "compose_boundaries"
local classes: { [string]: string } = {}
for name in
	([[
	ScreenGui SurfaceGui BillboardGui Frame CanvasGroup ScrollingFrame ViewportFrame VideoFrame
	ImageLabel ImageButton TextLabel TextButton TextBox
	UIAspectRatioConstraint UICorner UIFlexItem UIGradient UIGridLayout UIListLayout UIPadding
	UIPageLayout UIScale UISizeConstraint UIStroke UITableLayout UITextSizeConstraint
]]):gmatch "%w+"
do
	classes[name] = "UI"
end
for name in
	([[
	Model WorldModel Camera Part MeshPart WedgePart CornerWedgePart TrussPart UnionOperation
	Seat VehicleSeat SpawnLocation Accessory Tool Attachment Bone SpecialMesh BlockMesh CylinderMesh Weld WeldConstraint
	Decal Texture SurfaceAppearance MaterialVariant Shirt Pants ShirtGraphic BodyColors CharacterMesh
	PointLight SpotLight SurfaceLight Beam Trail ParticleEmitter Fire Smoke Sparkles Highlight
	BoxHandleAdornment ConeHandleAdornment CylinderHandleAdornment ImageHandleAdornment
	LineHandleAdornment SphereHandleAdornment SelectionBox SelectionSphere SurfaceSelection
	Sky Clouds Atmosphere BloomEffect BlurEffect ColorCorrectionEffect DepthOfFieldEffect SunRaysEffect
]]):gmatch "%w+"
do
	classes[name] = "3D"
end

local path = require "@std/path"
local syntax = require "@std/syntax"
local visitor = require "@std/syntax/visitor"

type Finding = {
	lintname: string,
	category: string,
	sourcepath: path.Path?,
	location: syntax.Span,
	message: string,
	severity: "error",
}

local function nameOf(expr: syntax.CstExpr): string?
	if expr.tag == "global" then
		return expr.name.text
	elseif expr.tag == "local" then
		return expr.token.text
	elseif expr.tag == "indexname" then
		return expr.index.text
	elseif expr.tag == "index" and expr.index.tag == "string" then
		return expr.index.value.text
	elseif expr.tag == "group" then
		return nameOf(expr.expression)
	end
	return nil
end

local function toSlashes(value: string): string
	local normalized = string.gsub(value, "\\", "/")
	local trimmed = string.gsub(normalized, "^%./", "")
	return trimmed
end

local function matchesPattern(actual: string, entry: string): boolean
	local wanted = toSlashes(entry)
	if wanted == "" then
		return false
	end
	if string.sub(wanted, -3) == "/**" then
		local prefix = string.sub(wanted, 1, -3)
		return string.sub(actual, 1, #prefix) == prefix or string.find(actual, "/" .. prefix, 1, true) ~= nil
	end
	if string.sub(wanted, -1) == "/" then
		return string.sub(actual, 1, #wanted) == wanted or string.find(actual, "/" .. wanted, 1, true) ~= nil
	end
	if string.find(wanted, "[%*%?]") ~= nil then
		local escaped = string.gsub(wanted, "([%^%$%(%)%%%.%[%]%+%-])", "%%%1")
		local withDouble = string.gsub(escaped, "%*%*", "\0")
		local withSingle = string.gsub(withDouble, "%*", "[^/]*")
		local withAny = string.gsub(withSingle, "%?", "[^/]")
		local pattern = string.gsub(withAny, "%z", ".*")
		return string.match(actual, "^" .. pattern .. "$") ~= nil or string.match(actual, "/" .. pattern .. "$") ~= nil
	end
	return actual == wanted or string.sub(actual, -(#wanted + 1)) == "/" .. wanted
end

local function isAllowed(file: path.Path?, context: unknown?): boolean
	if file == nil or type(context) ~= "table" then
		return false
	end
	local options: unknown = nil
	for key, value in context do
		if key == "options" then
			options = value
			break
		end
	end
	if type(options) ~= "table" then
		return false
	end
	local allow: unknown = nil
	for key, value in options do
		if key == "allow" then
			allow = value
			break
		end
	end
	if type(allow) ~= "table" then
		return false
	end
	local actual = toSlashes(tostring(file))
	for _, entry in allow do
		if type(entry) == "string" and matchesPattern(actual, entry) then
			return true
		end
	end
	return false
end

local function lint(root: syntax.CstStatBlock, file: path.Path?, context: unknown?): { Finding }
	if isAllowed(file, context) then
		return {}
	end
	local findings: { Finding } = {}
	local function report(location: syntax.Span, category: string, message: string)
		table.insert(findings, {
			lintname = NAME,
			category = category,
			sourcepath = file,
			location = location,
			message = message,
			severity = ERROR,
		})
	end
	local walk = visitor.create()
	walk.visitTypeTypeof = function()
		return false
	end
	local aliases: { [syntax.CstLocal]: boolean } = {}
	local function isHost(expr: syntax.CstExpr): boolean
		if expr.tag == "local" then
			local binding = expr["local"]
			local annotation = binding.annotation
			if
				aliases[binding]
				or (annotation and annotation.tag == "reference" and annotation.name.text == "Constructors")
			then
				return true
			end
		end
		local name = nameOf(expr)
		return name == "Host"
			or name == "host"
			or name == "constructors"
			or name == "engineConstructors"
			or name == "activeHost"
	end
	local function declaration(node: syntax.CstStatLocal | syntax.CstStatConst): boolean
		for index, binding in node.variables do
			local value = node.values[index]
			if value and isHost(value) then
				aliases[binding] = true
			end
		end
		return true
	end
	walk.visitStatLocalDeclaration = declaration
	walk.visitStatConstDeclaration = declaration
	local function add(kind: string?, location: syntax.Span)
		if kind and classes[kind] then
			local category = classes[kind]
			local target = if category == "UI"
				then "Facet controls in a Compose Design document"
				else "a Compose Design document (Design.document)"
			report(location, category, "Move hand-built " .. kind .. " to " .. target .. ".")
		end
	end
	local function frame(key: string?, location: syntax.Span)
		if key == "BindToRenderStep" or key == "Heartbeat" or key == "RenderStepped" or key == "PreRender" then
			report(
				location,
				"frame",
				"Use runtime.onFrame(listener), runtime.scheduler(owner) or runtime.motion(codec) for presentation."
			)
		elseif key == "TweenService" then
			report(location, "tween", "Use runtime.tween or runtime.motion(codec).tween.")
		end
	end
	walk.visitExprCall = function(call: syntax.CstExprCall): boolean
		local func = call.func
		local first = call.arguments[1]
		local method = nameOf(func)
		if func.tag == "indexname" or func.tag == "index" then
			local receiver = nameOf(func.expression)
			local runtime = receiver and receiver:match "[Rr]untime$"
			if first and first.tag == "string" then
				if (receiver == "Instance" and method == "new") or (runtime and method == "create") then
					add(first.value.text, call.location)
				elseif method == "GetService" or method == "FindService" then
					frame(first.value.text, call.location)
				end
			end
			if
				method == "createRuntime"
				or method == "createRootOwner"
				or method == "withRootOwner"
				or (runtime and (method == "mount" or method == "mountFragment"))
				or ((receiver == "Compose" or receiver == "compose") and (method == "createOwner" or method == "root"))
			then
				report(
					call.location,
					"root",
					"Reuse the side's Compose runtime and mount through its root. Use Compose.owner.createChild for nested work."
				)
			end
		end
		local signal = call.arguments[2]
		if (method == "connect" or method == "on") and signal and signal.tag == "string" then
			frame(signal.value.text, signal.location)
		end
		return true
	end
	local function member(node: syntax.CstExprIndexName | syntax.CstExprIndexExpr): boolean
		local key = nameOf(node)
		if isHost(node.expression) then
			add(key, node.location)
		end
		frame(key, node.location)
		return true
	end
	walk.visitExprIndexName = member
	walk.visitExprIndexExpr = member
	walk.visitExprGlobal = function(node: syntax.CstExprGlobal): boolean
		frame(node.name.text, node.location)
		return true
	end
	visitor.visitBlock(root, walk)
	return findings
end

return table.freeze { name = NAME, lint = lint }
