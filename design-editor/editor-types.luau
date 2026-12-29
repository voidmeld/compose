--!strict

local Compose = require "../src/core"
local Design = require "../src/design"
local Canvas = require "./canvas"
local Devices = require "./devices"
local Prompt = require "./prompt"
local Stage = require "./stage"
local Stage3D = require "./stage3d"
local ThemePanel = require "./theme-panel"
local UI = require "./ui"

export type Command =
	{ action: "Read" }
	| { action: "Fit" }
	| { action: "Undo" }
	| { action: "Redo" }
	| { action: "Duplicate" }
	| { action: "Delete" }
	| { action: "Copy" }
	| { action: "Paste" }
	| { action: "Wrap" }
	| { action: "Unwrap" }
	| { action: "Camera", preset: Stage3D.Preset }
	| { action: "Orbit", yaw: number, pitch: number }
	| { action: "Zoom", scale: number, around: UI.Point? }
	| { action: "Select", ids: { string } }
	| { action: "Change", field: string, value: Design.Value? }
	| { action: "Insert", kind: string }
	| { action: "Device", id: string }
	| { action: "AllDevices", enabled: boolean }
	| { action: "Preview", name: string, choice: string }
	| { action: "ActualSize", enabled: boolean }
	| { action: "Pan", x: number, y: number }
	| { action: "SelectRelative", direction: "parent" | "child" | "next" | "previous" }
	| { action: "ChangeMany", changes: { [string]: Design.Value } }
	| { action: "Rename", name: string }
	| { action: "Tag", tags: { string }? }
	| { action: "Content", field: string, kind: string }
	| { action: "Bind", binding: Design.Bind? }
	| { action: "Move", id: string, destination: string, before: number? }
	| { action: "Shift", step: number }
	| { action: "Hide", id: string, hidden: boolean }
	| { action: "Lock", id: string, locked: boolean }
	| { action: "Contract", contract: Design.Contract }
	| { action: "Replace", document: Design.Document }
	| { action: "TextSize", size: number }
	| { action: "Theme", opened: boolean }
	| { action: "ThemeValue", id: string, value: ThemePanel.Value }
	| { action: "Export" }
	| { action: "Import" }
	| { action: "Play", sequence: string }
	| { action: "Guides", enabled: boolean }
	| { action: "Prompt", text: string, count: number?, theme: boolean? }
	| { action: "ChooseDraft", index: number }
	| { action: "DiscardDrafts" }
	| { action: "OpenDesign" }
	| { action: "CloseDesign" }
	| { action: "Capture", name: string }
	| { action: "Close" }

export type Result = {
	ok: boolean,
	action: string,
	design: string,
	target: string,
	closed: boolean,
	commit: string?,
	path: string?,
	files: { string },
	selection: { string },
	device: string,
	previews: { [string]: string },
	previewChoices: { [string]: { string } },
	devices: { string },
	allDevices: boolean,
	actualSize: boolean,
	zoom: number,
	textSize: number,
	source: string?,
	prompt: { busy: boolean, drafts: boolean, status: string }?,
	camera: Stage3D.CameraState?,
	problem: string?,
	next: string?,
}

export type Editor = {
	root: Compose.Node,
	session: Design.Session,
	stage: Stage.Stage?,
	scene: Stage3D.Scene?,
	canvas: Canvas.Canvas,
	execute: (Command) -> Result,
	nested: () -> Editor?,
	dispose: () -> (),
}

export type Device = Devices.Profile
export type Preview = { name: string, choices: { string }, initial: string?, select: (choice: string) -> () }

export type SharedOptions = Canvas.Options & {
	identity: { commit: string, path: string }?,
	devices: { Device }?,
	previews: { Preview }?,
	tokens: { string }?,
	capture: ((name: string, frame: Canvas.Frame) -> { string })?,
	prompt: Prompt.Options?,
	theme: ThemePanel.Store?,
	runtime: Compose.Runtime,
}

export type Options = SharedOptions & {
	stageSize: UI.Point?,
	onClose: (() -> ())?,
	onExport: ((source: string) -> ())?,
	link: Design.LinkStore?,
}

export type Open = (Design.Library, Design.Document, Compose.Node, Options) -> Editor

return {}
