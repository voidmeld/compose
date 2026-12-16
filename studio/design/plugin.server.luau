--!strict

local ScriptStore = require(script.ScriptStore)
local ComposeRoblox = require(script.compose.src.roblox)
local Design = require(script.compose.src.design)
local DesignEditor = require(script.compose["design-editor"])

local selection = game:GetService "Selection"
local storage = game:GetService "ReplicatedStorage"

local MARKER = "local _design"

local function builtIn(): DesignEditor.Kit
	return DesignEditor.kit("Roblox", function(): DesignEditor.Workspace
		local runtime = ComposeRoblox.createRuntime()
		local environment = ComposeRoblox.designEnvironment()
		return {
			runtime = runtime,
			environment = environment,
			library = DesignEditor.robloxLibrary(runtime, environment),
			root = "Stack",
			dispose = function()
				runtime:dispose()
			end,
		}
	end)
end

local function provided(module: Instance): DesignEditor.Kit?
	if not (module:IsA "ModuleScript" and string.find(module.Source, "composeDesign", 1, true)) then
		return nil
	end
	local loaded, exported = pcall(require, module)
	if not loaded or type(exported) ~= "table" then
		return nil
	end
	local factory = exported.composeDesign
	if type(factory) ~= "function" then
		return nil
	end
	local made, kit = pcall(factory)
	if not made or type(kit) ~= "table" or type(kit.name) ~= "string" or type(kit.edit) ~= "function" then
		return nil
	end
	return kit
end

local function findKit(): DesignEditor.Kit
	local modules: { Instance } = {}
	for _, child in storage:GetChildren() do
		table.insert(modules, child)
		if child:IsA "Folder" then
			for _, inner in child:GetChildren() do
				table.insert(modules, inner)
			end
		end
	end
	for _, marked in { true, false } do
		for _, module in modules do
			if (module:GetAttribute "ComposeDesignKit" == true) == marked then
				local kit = provided(module)
				if kit then
					return kit
				end
			end
		end
	end
	return builtIn()
end

local function sceneSource(source: string): boolean
	return string.find(source, '"Roblox3D"', 1, true) ~= nil
		and string.find(source, '"compose-design/1"', 1, true) ~= nil
		and not string.find(source, MARKER, 1, true)
end

local function chosenDesign(): ModuleScript?
	for _, chosen in selection:Get() do
		if chosen:IsA "ModuleScript" then
			local source = ScriptStore(chosen).read()
			if string.find(source, MARKER, 1, true) or sceneSource(source) then
				return chosen
			end
		end
	end
	return nil
end

local function defaultDesign(): ModuleScript
	local folder: Instance = storage:FindFirstChild "Designs" or Instance.new "Folder"
	if folder.Parent == nil then
		folder.Name = "Designs"
		folder.Parent = storage
	end
	local found = folder:FindFirstChild "Screen"
	if found and found:IsA "ModuleScript" then
		return found
	end
	local module = Instance.new "ModuleScript"
	module.Name = "Screen"
	module.Parent = folder
	return module
end

local toolbar = plugin:CreateToolbar "Compose"
local button = toolbar:CreateButton("ComposeDesign", "Design a screen as a Luau module", "", "Design")
button.ClickableWhenViewportHidden = true
local widget = plugin:CreateDockWidgetPluginGuiAsync(
	"ComposeDesign.Editor.v1",
	DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Float, false, false, 1280, 850, 1050, 600)
)
widget.Title = "Compose Design"
widget.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local remembered = plugin:GetSetting "TextSize"
widget:SetAttribute("ComposeDesignTextSize", if type(remembered) == "number" then remembered else 15)

local current: ModuleScript? = nil
local close: (() -> ())? = nil

local function preview(target: ModuleScript, source: string)
	local runtime = ComposeRoblox.createRuntime()
	local ok, editor = pcall(function(): DesignEditor.Editor
		local environment = ComposeRoblox.designEnvironment()
		local library = DesignEditor.roblox3DLibrary(runtime, environment)
		local document = Design.parseScene(source, library)
		return DesignEditor.create(library, document, widget, { runtime = runtime, environment = environment })
	end)
	if not ok then
		runtime:dispose()
		widget.Title = `Compose Design · Invalid scene · {target:GetFullName()}`
		warn(editor)
		return
	end
	current = target
	widget.Title = `Compose Design · Roblox3D preview (unsaved) · {target:GetFullName()}`
	close = function()
		current = nil
		local disposed, problem = pcall(editor.dispose)
		runtime:dispose()
		if not disposed then
			error(problem, 0)
		end
	end
end

local function open(target: ModuleScript)
	if close then
		close()
		close = nil
	end
	local store = ScriptStore(target)
	local source = store.read()
	if sceneSource(source) then
		preview(target, source)
		return
	end
	local kit = findKit()
	local editor = kit.edit(widget, target.Name, store)
	current = target
	widget.Title = `Compose Design · {kit.name} · {target:GetFullName()}`
	close = function()
		current = nil
		editor.dispose()
	end
end

local function show()
	button:SetActive(widget.Enabled)
	if widget.Enabled and close == nil then
		open(chosenDesign() or defaultDesign())
	elseif not widget.Enabled and close ~= nil then
		close()
		close = nil
	end
end

local connections = {
	widget:GetAttributeChangedSignal("ComposeDesignTextSize"):Connect(function()
		plugin:SetSetting("TextSize", widget:GetAttribute "ComposeDesignTextSize")
	end),
	widget:GetPropertyChangedSignal("Enabled"):Connect(show),
	button.Click:Connect(function()
		widget.Enabled = not widget.Enabled
	end),
	selection.SelectionChanged:Connect(function()
		local chosen = chosenDesign()
		if widget.Enabled and chosen and chosen ~= current then
			open(chosen)
		end
	end),
}

plugin.Unloading:Connect(function()
	for _, connection in connections do
		connection:Disconnect()
	end
	if close then
		close()
	end
	widget:Destroy()
	toolbar:Destroy()
end)
show()
