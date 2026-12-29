--!strict
--!nolint DeprecatedApi

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Design = require "../../src/design"
local DesignEditor = require "../../design-editor"
local Support = require "./support"

local assertThat = Support.assertThat

local function gap(left: GuiObject, right: GuiObject): (number, number)
	return (left.AbsolutePosition - right.AbsolutePosition).Magnitude,
		(left.AbsoluteSize - right.AbsoluteSize).Magnitude
end

local checks: { Support.Check } = {
	{
		id = "design-editor-edits-and-outlines",
		name = "the Compose Design editor renders, outlines, edits, undoes and round-trips a design",
		requires = { "roblox-engine", "roblox-client" },
		run = function(container: Instance): string
			local screen = Support.playerScreen "ComposeDesignProbe"
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local environment = ComposeRoblox.designEnvironment()
			local RobloxLibrary = DesignEditor.robloxLibrary(runtime, environment)
			local value = Design.document.new("Probe", RobloxLibrary, "Stack")
			local text, button
			value, text = Design.document.insert(value, RobloxLibrary, "n1", "Text")
			value, button = Design.document.insert(value, RobloxLibrary, "n1", "Button")
			local editor = DesignEditor.create(RobloxLibrary, value, screen, {
				runtime = runtime,
				environment = environment,
				stageSize = { X = 480, Y = 320 },
				onExport = function() end,
			})
			local settle = Support.settleFrames
			settle()
			local stage = assert(editor.canvas.current().stage, "a 2D library opens the 2D stage")
			local label = Support.gui(stage.nodes[text])
			assertThat(label:IsA "TextLabel", "the Text layer renders a TextLabel")
			local pressable = Support.gui(stage.nodes[button])
			assertThat(pressable:IsA "TextButton", "the Button layer renders a TextButton")
			editor.session.select(text)
			settle()
			local overlay = stage.overlay
			assert(typeof(overlay) == "Instance")
			local outline = overlay:FindFirstChild "DesignSelected"
			assertThat(outline ~= nil and outline:IsA "GuiObject", "the selection outline exists")
			if outline and outline:IsA "GuiObject" then
				local offset, extent = gap(outline, label)
				assertThat(
					outline.Visible and offset <= 1 and extent <= 1,
					`the outline covers the layer ({offset}, {extent})`
				)
			end
			assertThat(editor.session.change("text", { literal = "Hello" }), "the text edit applies")
			settle()
			local edited = Support.gui(stage.nodes[text])
			assertThat(edited:IsA "TextLabel" and edited.Text == "Hello", "the stage shows the edited text")
			assertThat(editor.session.undo(), "undo applies")
			settle()
			local restored = Support.gui(stage.nodes[text])
			assertThat(restored:IsA "TextLabel" and restored.Text == "Text", "undo restores the text")
			editor.session.select(text)
			stage.zoomTo(2)
			settle()
			local zoomed = Support.gui(stage.nodes[text])
			local zoomedOutline = overlay:FindFirstChild "DesignSelected"
			if zoomedOutline and zoomedOutline:IsA "GuiObject" then
				local offset, extent = gap(zoomedOutline, zoomed)
				assertThat(offset <= 1 and extent <= 1, `the outline follows the layer at 200% ({offset}, {extent})`)
			else
				assertThat(false, "the zoomed layer and outline exist")
			end
			stage.fit()
			assertThat(stage.zoom:peek() <= 1, "fit never enlarges past 100%")
			local root = editor.root
			assert(typeof(root) == "Instance")
			local layers = root:FindFirstChild("DesignLayers", true)
			local rows = 0
			if layers then
				for _, child in layers:GetChildren() do
					if child:IsA "TextButton" then
						rows += 1
					end
				end
			end
			assertThat(rows == 3, `the layers panel lists three layers ({rows})`)
			local exportButton = root:FindFirstChild("Export", true)
			assertThat(exportButton ~= nil, "the toolbar offers Export")
			local source = Design.emit(editor.session.document:peek(), RobloxLibrary)
			local parsed = Design.parse(source, RobloxLibrary)
			assertThat(
				Design.emit(parsed, RobloxLibrary) == source,
				"the exported source parses back to the same design"
			)
			editor.dispose()
			runtime:dispose()
			screen:Destroy()
			return "editor rendered three layers, outlined the selection, edited, undid and round-tripped its source"
		end,
	},
	{
		id = "design-imported-assembly-source-updates",
		name = "imported 3D Designs refresh nested and assembly source within two seconds and keep selection",
		requires = { "roblox-engine", "roblox-client" },
		run = function(_container: Instance): string
			local screen = Support.playerScreen "ComposeAssemblyProbe"
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local environment = ComposeRoblox.designEnvironment()
			local base = DesignEditor.roblox3DLibrary(runtime, environment)
			local function subDesign(name: string, collision: boolean): string
				local value = Design.document.setContract(Design.document.new(name, base, "Model"), base, {
					inputs = {
						{ id = "name", kind = "value", type = "string", required = true },
						{ id = "offset", kind = "value", type = "vector3", required = true, preview = { 0, 0, 0 } },
						{ id = "detail", kind = "value", type = "slot" },
					},
					outputs = {},
				})
				value.root.nameInput = "name"
				value = Design.document.change(value, base, "n1", "position", { input = "offset" })
				value = Design.document.insert(value, base, "n1", "Part")
				value = Design.document.rename(value, base, "n2", "Geometry")
				value = Design.document.change(value, base, "n2", "size", { literal = { 2, 4, 6 } })
				value = Design.document.change(value, base, "n2", "position", { literal = { 1, 2, 3 } })
				value = Design.document.change(value, base, "n2", "canCollide", { literal = collision })
				value = Design.document.insertSlot(value, base, "n1", "detail")
				return Design.emit(value, base)
			end
			local initial: { [string]: string } = { Wall = subDesign("Wall", true), Brace = subDesign("Brace", false) }
			local sources = Compose.cell(initial)
			local function imported(name: string): Design.Import
				return {
					source = Compose.formula(function(use: Compose.Use): string
						return use(sources)[name]
					end),
					call = "Pieces." .. name,
					save = function(expected: string, generated: string): boolean
						if sources:peek()[name] ~= expected then
							return false
						end
						local nextSources = table.clone(sources:peek())
						nextSources[name] = generated
						sources:set(nextSources)
						return true
					end,
				}
			end
			local library = Design.imports(base, { Wall = imported "Wall", Brace = imported "Brace" })
			local value = Design.document.new("Assembly", library, "Model")
			local ids: { string } = {}
			for index, name in { "Wall", "Brace" } do
				local id
				value, id = Design.document.insert(value, library, "n1", name)
				value = Design.document.change(value, library, id, "offset", { literal = { index * 10, 0, 0 } })
				value = Design.document.content(value, library, id, "detail", "Part")
				table.insert(ids, id)
			end
			local code = Design.emit(value, library)
			local notify: (() -> ())? = nil
			local editor = DesignEditor.create(library, value, screen, {
				runtime = runtime,
				environment = environment,
				stageSize = { X = 1280, Y = 720 },
				link = {
					read = function(): string
						return code
					end,
					write = function(): boolean
						return false
					end,
					watch = function(changed: () -> ()): () -> ()
						notify = changed
						return function()
							notify = nil
						end
					end,
				},
			})
			local function model(id: string): Model
				local node = assert(editor.canvas.current().scene).nodes[id]
				assert(typeof(node) == "Instance" and node:IsA "Model")
				return node
			end
			local function geometry(id: string): BasePart
				local part = model(id):FindFirstChild "Geometry"
				assert(part and part:IsA "BasePart")
				return part
			end
			local function withinTwoSeconds(started: number, ready: () -> boolean): number
				repeat
					runtime:settle()
					if ready() then
						local elapsed = os.clock() - started
						assertThat(elapsed < 2, "source refresh exceeds two seconds")
						return elapsed
					end
					task.wait()
				until os.clock() - started >= 2
				error("source did not refresh within two seconds", 0)
			end
			runtime:settle()
			for index, id in ids do
				assertThat(geometry(id).CanCollide == (index == 1), "collision matches the canonical Design")
				assertThat(
					geometry(id).Position == Vector3.new(index * 10 + 1, 2, 3),
					"geometry keeps its local transform"
				)
				assertThat(
					model(id):GetPivot().Position == Vector3.new(index * 10, 0, 0),
					"the imported model keeps its pivot"
				)
				assertThat(#model(id):GetChildren() == 3, "the import adds no wrapper or copied geometry")
			end
			editor.session.select(ids[1])
			assertThat(editor.execute({ action = "OpenDesign" }).ok, "nested Design opens with editable layers")
			local nested = assert(editor.nested())
			nested.session.select "n2"
			local nestedStart = os.clock()
			assertThat(nested.session.change("size", { literal = { 8, 4, 6 } }), "nested source saves")
			local nestedSeconds = withinTwoSeconds(nestedStart, function(): boolean
				return geometry(ids[1]).Size == Vector3.new(8, 4, 6)
			end)
			assertThat(nested.session.selected:peek() == "n2", "the nested selection stays selected")
			assertThat(editor.session.selected:peek() == ids[1], "the assembly selection stays selected")
			editor.execute { action = "CloseDesign" }
			value = Design.document.change(value, library, ids[1], "offset", { literal = { 30, 0, 0 } })
			local assemblyStart = os.clock()
			code = Design.emit(value, library)
			assert(notify)()
			local assemblySeconds = withinTwoSeconds(assemblyStart, function(): boolean
				return model(ids[1]):GetPivot().Position == Vector3.new(30, 0, 0)
			end)
			assertThat(editor.session.selected:peek() == ids[1], "saving the assembly keeps selection")
			assertThat(Design.emit(Design.parse(code, library), library) == code, "assembly source is byte exact")
			for _, source in sources:peek() do
				assertThat(
					Design.emit(Design.parse(source, base), base) == source,
					"nested source is independently byte exact"
				)
			end
			editor.dispose()
			runtime:dispose()
			screen:Destroy()
			return string.format(
				"nested source %.3fs; assembly source %.3fs; native hierarchy, collision, pivots and selections match",
				nestedSeconds,
				assemblySeconds
			)
		end,
	},
	{
		id = "design-scene-renders-picks-and-moves",
		name = "the Compose Design editor opens a 3D library in a scene that renders, picks and moves parts",
		requires = { "roblox-engine", "roblox-client" },
		run = function(container: Instance): string
			local screen = Support.playerScreen "ComposeDesignSceneProbe"
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local environment = ComposeRoblox.designEnvironment()
			local Roblox3D = DesignEditor.roblox3DLibrary(runtime, environment)
			local value = Design.document.new("Probe", Roblox3D, "Model")
			local block
			value, block = Design.document.insert(value, Roblox3D, "n1", "Part")
			value = Design.document.change(value, Roblox3D, block, "size", { literal = { 6, 6, 6 } })
			value = Design.document.change(value, Roblox3D, block, "position", { literal = { 0, 3, 0 } })
			local editor =
				DesignEditor.create(Roblox3D, value, screen, { runtime = runtime, environment = environment })
			local settle = Support.settleFrames
			settle()
			assertThat(editor.canvas.current().stage == nil, "a 3D library does not open the 2D stage")
			local scene = assert(editor.canvas.current().scene, "a 3D library opens the scene")
			local part = scene.nodes[block]
			assert(typeof(part) == "Instance")
			assertThat(part:IsA "BasePart", "the Part layer renders a BasePart")
			scene.fit()
			settle()
			local viewport = scene.viewport
			assert(typeof(viewport) == "Instance" and viewport:IsA "ViewportFrame")
			local center = viewport.AbsolutePosition + viewport.AbsoluteSize / 2
			assertThat(scene.pick { X = center.X, Y = center.Y } == block, "picking the scene centre finds the part")
			editor.session.select(block)
			assertThat(editor.session.change("position", { literal = { 4, 3, 0 } }), "the position edit applies")
			settle()
			local moved = scene.nodes[block]
			assert(typeof(moved) == "Instance" and moved:IsA "PVInstance")
			assertThat(
				(moved:GetPivot().Position - Vector3.new(4, 3, 0)).Magnitude < 0.01,
				"the scene shows the moved part"
			)
			local source = Design.emit(editor.session.document:peek(), Roblox3D)
			assertThat(Design.emit(Design.parse(source, Roblox3D), Roblox3D) == source, "the 3D source round-trips")
			editor.dispose()
			runtime:dispose()
			screen:Destroy()
			return "the scene rendered, picked, moved and round-tripped a part"
		end,
	},
}

return checks
