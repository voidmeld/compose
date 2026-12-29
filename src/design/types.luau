--!strict

local Core = require "../core"

type ReadOnlyValue<T> = Core.ReadOnlyValue<T>

export type Literal = string | number | boolean | { [string | number]: Literal }
export type DatatypeComponent = number | { token: string } | { input: string }
export type ActionArgument = { item: string, event: nil } | { item: nil, event: number }

export type Value = {
	literal: Literal?,
	input: string?,
	path: { string }?,
	item: string?,
	output: string?,
	args: { Literal }?,
	fields: { string }?,
	arguments: { ActionArgument }?,
	node: string?,
	nodeFrom: string?,
	nodes: { string }?,
	token: string?,
	state: string?,
	motion: string?,
	play: string?,
}

export type FieldType =
	"string"
	| "number"
	| "boolean"
	| "choice"
	| "color"
	| "vector3"
	| "value"
	| "event"
	| "content"
	| "node"
	| "datatype"

export type Field = {
	type: FieldType,
	options: { string }?,
	tokens: boolean?,
	group: string?,
	order: number?,
	default: Literal?,
	datatype: string?,
	also: { string }?,
	luauType: string?,
	reference: ("readable" | "native")?,
	label: string?,
	advanced: boolean?,
	requires: { [string]: { Literal } }?,
	perRow: boolean?,
}

export type Row = { [string | number]: Literal }

export type Resolved = {
	literal: Literal?,
	value: unknown,
	readable: ReadOnlyValue<Literal?>?,
	callback: ((...Literal) -> ())?,
	template: ((row: ReadOnlyValue<Row>) -> unknown)?,
	slot: (() -> unknown)?,
	rows: ReadOnlyValue<{ Row }>?,
	node: ReadOnlyValue<unknown>?,
	key: string?,
}

export type Children = "none" | "list" | "template" | "slot"

export type Seed = { kind: string, props: { [string]: Literal }?, children: { Seed }? }

export type Kind = {
	design: ImportedDesign?,
	fields: { [string]: Field },
	defaults: { [string]: Literal }?,
	seeds: { Seed }?,
	children: Children,
	leaf: boolean?,
	template: string?,
	slot: string?,
	category: string?,
	source: string?,
	key: string?,
	staticRows: boolean?,
	iteration: { fields: { ItemField } }?,
	call: string,
	build: (props: { [string]: Resolved }, children: { unknown }, name: string) -> unknown,
	selectionTarget: ((built: unknown, use: Core.Use) -> unknown)?,
}

export type Motion = {
	call: string,
	roles: { string },
	animate: ((source: ReadOnlyValue<Literal?>, role: string) -> ReadOnlyValue<Literal?>)?,
}

export type ImportedDesign = {
	source: ReadOnlyValue<string>,
	library: Library,
	nameInput: string,
	contract: Contract,
	save: ((expected: string, generated: string) -> boolean)?,
}

export type SequenceStep = {
	delay: string?,
	duration: string?,
	easing: string?,
	state: string?,
	to: Literal?,
	output: string?,
}

export type Sequence = { id: string, autoplay: boolean?, steps: { SequenceStep } }

export type Player = { play: () -> () }

export type Sequencing = {
	call: string,
	toward: string,
	build: (
		(sequence: Sequence, states: { [string]: Core.Value<Literal?> }, outputs: { [string]: () -> () }) -> Player
	)?,
}

export type Library = {
	name: string,
	parameter: string,
	parameterType: string,
	prelude: { string },
	returnType: string,
	readable: string,
	rowReadable: string?,
	cell: string,
	newCell: string?,
	token: string?,
	show: string?,
	keyed: string?,
	categories: { string }?,
	contentKind: string?,
	containerKind: string?,
	tags: { call: string, apply: (built: unknown, tags: { string }) -> () }?,
	space: ("2d" | "3d")?,
	provide: ((content: unknown) -> unknown)?,
	motion: Motion?,
	sequence: Sequencing?,
	kinds: { [string]: Kind },
}

export type InputKind = "value" | "readable" | "cell"
export type InputType =
	"string"
	| "number"
	| "boolean"
	| "color"
	| "image"
	| "vector3"
	| "list"
	| "record"
	| "slot"
	| "node"

export type ItemField = { id: string, type: InputType, fields: { ItemField }?, luauType: string?, options: { string }? }

export type Input = {
	id: string,
	kind: InputKind,
	type: InputType,
	preview: Literal?,
	fields: { ItemField }?,
	required: boolean?,
	luauType: string?,
	options: { string }?,
}

export type Output = { id: string, args: { InputType }?, row: string? }

export type State = { id: string, type: InputType, initial: Literal }

export type Contract = { inputs: { Input }, outputs: { Output } }

export type Bind = { from: string, key: string, row: string? }

export type Node = {
	id: string,
	kind: string,
	name: string,
	props: { [string]: Value },
	children: { Node },
} & VariantFields

export type VariantCase = { value: string, kind: string, props: { [string]: Value }, children: { Node } }
export type RowVariant = { item: string, cases: { VariantCase } }

export type VariantFields = {
	when: string?,
	whenIs: { string }?,
	tags: { string }?,
	bind: Bind?,
	nameField: string?,
	nameInput: string?,
	hidden: boolean?,
	locked: boolean?,
	tagBinding: Value?,
	rowVariant: RowVariant?,
	slot: string?,
}

export type VariantChange = {
	name: string?,
	kind: string?,
	props: { [string]: Value }?,
	unset: { string }?,
	node: VariantFields?,
	clear: { string }?,
}

export type VariantInsert = { into: string, after: string?, first: boolean?, node: Node }

export type TargetKind = "still" | "clip"
export type Target = {
	id: string,
	kind: TargetKind,
	path: string,
	view: string?,
	sequence: string?,
	audio: boolean?,
	note: string?,
}
export type CaptureItem = {
	document: string,
	space: "2d" | "3d",
	id: string,
	kind: TargetKind,
	view: string?,
	sequence: string?,
	audio: boolean?,
	targetPath: string?,
	note: string?,
}

export type Variant = {
	schema: "compose-design-variant/1",
	expect: { [string]: string }?,
	name: string?,
	previews: { [string]: Literal }?,
	contract: Contract?,
	state: { State }?,
	sequences: { Sequence }?,
	targets: { Target }?,
	typeImports: { string }?,
	rootVariant: RootVariant?,
	clear: { string }?,
	remove: { string }?,
	change: { [string]: VariantChange }?,
	insert: { VariantInsert }?,
}

export type Document = {
	schema: "compose-design/1",
	name: string,
	library: string,
	nextId: number,
	contract: Contract,
	typeImports: { string }?,
	state: { State }?,
	sequences: { Sequence }?,
	targets: { Target }?,
	root: Node,
	rootVariant: RootVariant?,
}

export type RootVariant = {
	input: string,
	value: string,
	kind: string,
	props: { [string]: Value },
	children: { Node }?,
}

export type EmitOptions = {
	name: string?,
	rowFunctions: boolean?,
	localControls: boolean?,
	controls: string?,
	propsType: string?,
	prelude: { string }?,
}

export type RenderContext = {
	use: Core.Use?,
	inputs: { [string]: Literal }?,
	bindings: { [string]: Resolved }?,
	outputs: { [string]: (args: { Literal }) -> () }?,
	slots: { [string]: () -> unknown }?,
	token: ((name: string) -> Literal)?,
	resolveToken: ((name: string) -> Resolved)?,
	decorate: ((node: Node, built: unknown) -> ())?,
	exclude: ((node: Node) -> boolean)?,
	players: ((players: { [string]: Player }) -> ())?,
}

export type LinkStore = {
	read: () -> string,
	write: (expected: string, generated: string) -> boolean,
	watch: (changed: () -> ()) -> () -> (),
	read defer: ((save: () -> ()) -> ())?,
}

export type OpenDesign = { dispose: () -> () }

export type Kit = {
	name: string,
	edit: (parent: unknown, name: string, link: LinkStore?) -> OpenDesign,
}

export type History = {
	current: () -> Document,
	commit: (Document) -> (),
	undo: () -> boolean,
	redo: () -> boolean,
	canUndo: () -> boolean,
	canRedo: () -> boolean,
}

export type SelectionMode = "replace" | "toggle" | "range"
export type Change = Value | ((node: Node) -> Value?)

export type Session = {
	library: Library,
	document: Core.Value<Document>,
	selected: Core.Value<string>,
	selection: Core.Value<{ string }>,
	hovered: Core.Value<string?>,
	problem: Core.Value<string?>,
	canUndo: Core.Value<boolean>,
	canRedo: Core.Value<boolean>,
	select: (id: string, mode: SelectionMode?) -> (),
	selectMany: (ids: { string }) -> (),
	selectRelative: (direction: "parent" | "child" | "next" | "previous") -> (),
	insert: (kind: string) -> boolean,
	change: (key: string, value: Change?) -> boolean,
	changeMany: (changes: { [string]: Value }) -> boolean,
	rename: (name: string) -> boolean,
	tag: (tags: { string }?) -> boolean,
	content: (key: string, kind: string) -> boolean,
	bind: (bind: Bind?) -> boolean,
	move: (id: string, destination: string, before: number?) -> boolean,
	remove: () -> boolean,
	duplicate: () -> boolean,
	copy: () -> boolean,
	paste: () -> boolean,
	shift: (step: number) -> boolean,
	wrap: () -> boolean,
	unwrap: () -> boolean,
	hide: (id: string, hidden: boolean) -> boolean,
	lock: (id: string, locked: boolean) -> boolean,
	setContract: (contract: Contract) -> boolean,
	replace: (value: Document) -> boolean,
	undo: () -> boolean,
	redo: () -> boolean,
}

export type LinkStatus = "synchronized" | "custom" | "conflict"

export type Link = {
	status: Core.Value<LinkStatus>,
	import: () -> boolean,
	dispose: () -> (),
}

export type Import = {
	source: Core.ReadOnlyValue<string>,
	call: string,
	prelude: { string }?,
	library: Library?,
	save: ((expected: string, generated: string) -> boolean)?,
}

return {}
