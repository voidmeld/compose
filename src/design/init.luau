--!strict

local Assets = require "@self/assets"
local Document = require "@self/document"
local Library = require "@self/library"
local Render = require "@self/render"
local Types = require "@self/types"
local Datatype = require "@self/datatype"

type SourceModule = typeof(require "@self/source")
type HistoryModule = typeof(require "@self/history")
type SessionModule = typeof(require "@self/session")
type LinkModule = typeof(require "@self/link")
type ImportsModule = typeof(require "@self/imports")
type VariantsModule = typeof(require "@self/variants")

local sourceModule: SourceModule? = nil
local historyModule: HistoryModule? = nil
local sessionModule: SessionModule? = nil
local linkModule: LinkModule? = nil
local importsModule: ImportsModule? = nil
local variantsModule: VariantsModule? = nil

local function variants(): VariantsModule
	local loaded = variantsModule or require "@self/variants"
	variantsModule = loaded
	return loaded
end

local function source(): SourceModule
	local loaded = sourceModule or require "@self/source"
	sourceModule = loaded
	return loaded
end

export type Literal = Types.Literal
export type DatatypeComponent = Types.DatatypeComponent
export type Value = Types.Value
export type ActionArgument = Types.ActionArgument
export type Field = Types.Field
export type FieldType = Types.FieldType
export type Kind = Types.Kind
export type Library = Types.Library
export type Motion = Types.Motion
export type TargetKind = Types.TargetKind
export type Target = Types.Target
export type CaptureItem = Types.CaptureItem
export type Sequence = Types.Sequence
export type SequenceStep = Types.SequenceStep
export type Sequencing = Types.Sequencing
export type Player = Types.Player
export type Input = Types.Input
export type Output = Types.Output
export type Contract = Types.Contract
export type Bind = Types.Bind
export type State = Types.State
export type InputType = Types.InputType
export type ItemField = Types.ItemField
export type Resolved = Types.Resolved
export type Row = Types.Row
export type Node = Types.Node
export type Document = Types.Document
export type AssetNeed = Assets.Need
export type AssetResolve = Assets.Resolve
export type Variant = Types.Variant
export type VariantChange = Types.VariantChange
export type VariantFields = Types.VariantFields
export type VariantInsert = Types.VariantInsert
export type RootVariant = Types.RootVariant
export type RowVariant = Types.RowVariant
export type VariantCase = Types.VariantCase
export type History = Types.History
export type Extension = Library.Extension
export type Import = Types.Import
export type EmitOptions = Types.EmitOptions
export type RenderContext = Render.Context
export type Session = Types.Session
export type Link = Types.Link
export type LinkStore = Types.LinkStore
export type LinkStatus = Types.LinkStatus

return {
	assets = Assets,
	capturePlan = require("@self/capture").plan,
	document = Document,
	datatype = Datatype,
	history = function(initial: Types.Document): Types.History
		local loaded = historyModule or require "@self/history"
		historyModule = loaded
		return loaded(initial)
	end,
	render = Render,
	session = function(library: Types.Library, initial: Types.Document): Types.Session
		local loaded = sessionModule or require "@self/session"
		sessionModule = loaded
		return loaded(library, initial)
	end,
	link = function(session: Types.Session, store: Types.LinkStore): Types.Link
		local loaded = linkModule or require "@self/link"
		linkModule = loaded
		return loaded(session, store)
	end,
	extend = Library.extend,
	imports = function(base: Types.Library, imports: { [string]: Types.Import }): Types.Library
		local loaded = importsModule or require "@self/imports"
		importsModule = loaded
		return loaded.extend(base, imports)
	end,
	variants = {
		matrix = function<T>(axes: { [string]: { string } }, build: ({ [string]: string }) -> T): { T }
			return variants().matrix(axes, build)
		end,
		apply = function(base: Types.Document, variant: Types.Variant, library: Types.Library): Types.Document
			return variants().apply(base, variant, library)
		end,
		diff = function(base: Types.Document, edited: Types.Document): Types.Variant
			return variants().diff(base, edited)
		end,
		emit = function(variant: Types.Variant): string
			return variants().emit(variant)
		end,
		parse = function(code: string): Types.Variant
			return variants().parse(code)
		end,
		store = function(
			base: () -> string,
			delta: Types.LinkStore,
			library: Types.Library,
			options: Types.EmitOptions?
		): Types.LinkStore
			return variants().store(base, delta, library, options)
		end,
	},
	emit = function(value: Types.Document, library: Types.Library, options: Types.EmitOptions?): string
		return source().emit(value, library, options)
	end,
	parse = function(code: string, library: Types.Library): Types.Document
		return source().parse(code, library)
	end,
	literal = function(value: Types.Literal): string
		return source().literal(value)
	end,
	parseScene = function(code: string, library: Types.Library): Types.Document
		return source().parseScene(code, library)
	end,
	parseLiteral = function(code: string): Types.Literal
		return source().parseLiteral(code)
	end,
}
