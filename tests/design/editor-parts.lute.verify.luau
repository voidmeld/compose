--!strict

local Design = require "../../src/design"
local DesignEditor = require "../../design-editor"
local Compose = require "../../src/core"
local Support = require "./editor-support"
local Fixtures = require "./editor-fixtures"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local bench = Fixtures.bench(it)
local solid = bench.solid
local draft, authored = Fixtures.draft, Fixtures.authored
local built = Fixtures.built
local roundTrip, changeAll, insertOn = Fixtures.roundTrip, Fixtures.changeAll, Fixtures.insertOn
local mountDesign, setupMesh, expectProps = Fixtures.mountDesign, Fixtures.setupMesh, Fixtures.expectProps

type Editor = DesignEditor.Editor
type Sample = Design.Literal?

describe("host-neutral design editor", function()
	solid("builds lights, surface images, material variants and meshes on a 3D part", function(w)
		local editor, session = w.mount()
		session.select(w.first)
		changeAll(session, { materialVariant = "Moss", meshId = "test-mesh" })
		insertOn(session, w.first, "PointLight")
		session.change("brightness", { literal = 2 })
		insertOn(session, w.first, "Decal")
		w.change(session, { image = "test-image" })
		local part = built(editor, w.first)
		expect({
			part.MaterialVariant,
			assert(part:FindFirstChildWhichIsA "SpecialMesh").MeshId,
			assert(part:FindFirstChildWhichIsA "PointLight").Brightness,
			assert(part:FindFirstChildWhichIsA "Decal").Texture,
		}):toEqual { "Moss", "test-mesh", 2, "test-image" }
	end)

	solid("builds every material option on a 3D part", function(w)
		local editor, session = w.mount()
		session.select(w.first)
		for _, material in assert(w.library.kinds.Part.fields.material.options) do
			w.change(session, { material = material })
			expect(tostring(built(editor, w.first).Material)):toBe(`Enum.Material.{material}`)
		end
	end)

	solid("applies effect and post-processing fields to native preview nodes", function(w)
		local editor, session = w.mount()
		local rows = {
			{ "Highlight", "fillTransparency", "FillTransparency" },
			{ "Trail", "lifetime", "Lifetime" },
			{ "ColorCorrectionEffect", "saturation", "Saturation" },
			{ "BloomEffect", "threshold", "Threshold" },
			{ "Atmosphere", "density", "Density" },
			{ "ParticleEmitter", "brightness", "Brightness" },
		}
		for _, row in rows do
			insertOn(session, w.first, row[1])
			w.change(session, { [row[2]] = 0.5 })
			local node = assert(built(editor, w.first):FindFirstChildWhichIsA(row[1]))
			expectProps(node, { ClassName = row[1], [row[3]] = 0.5 })
		end
	end)

	solid("builds a 3D seat with the part body, a shape and a disabled flag", function(w)
		local editor, session = w.mount()
		local id = insertOn(session, w.first, "Seat")
		w.change(session, {
			size = { 3, 1, 2 },
			material = "Leather",
			color = "#804020",
			transparency = 0.25,
			canCollide = false,
			shape = "Cylinder",
		})
		local seat = built(editor, id)
		expectProps(seat, { ClassName = "Seat", Disabled = false, Anchored = true, CanCollide = false })
		expect(seat.Transparency):toBe(0.25)
		expectProps(seat, { Material = "Enum.Material.Leather", Shape = "Enum.PartType.Cylinder" })
		expectProps(seat, { Size = w.values.Vector3.new(3, 1, 2), Color = w.values.Color3.fromRGB(128, 64, 32) })
		w.change(session, { disabled = true })
		expect(built(editor, id).Disabled):toBe(true)
		expect(roundTrip(session.document:peek(), w.library)):toContain "Design.Seat"
	end)

	solid("reuses ready mesh sources within a bounded library owner", function(w)
		local mesh, calls, destroyed = setupMesh(w), 0, 0
		w.environment.values.mesh = function(uri: string): unknown
			calls += 1
			if uri == "failed" then
				return nil
			end
			local source = w.env.createInstance "MeshPart"
			source.Destroying:Connect(function()
				destroyed += 1
			end)
			return source
		end
		Compose.withRootOwner(function()
			local library = DesignEditor.roblox3DLibrary(w.runtime, w.environment, nil, 1)
			local function show(uri: string)
				local design = draft(library, "Probe", "MeshPart")
				design.set("n1", authored { meshId = uri })
				local stop = mountDesign(w, design.doc, library, {})
				local immediate = mesh.applied
				w.settle()
				stop()
				return immediate
			end
			show "first"
			expect({ mesh.applied, show "first", calls }):toEqual { 1, 2, 1 }
			show "failed"
			show "failed"
			expect(calls):toBe(3)
			show "second"
			expect(destroyed):toBe(1)
			show "first"
			expect({ calls, mesh.applied }):toEqual { 5, 4 }
		end, w.runtime.reactor)
		expect(destroyed):toBe(3)
	end)

	solid("loads a design mesh through the environment and applies it after the build", function(w)
		local mesh = setupMesh(w)
		local _, session = w.mount()
		insertOn(session, w.first, "MeshPart")
		w.change(session, { meshId = "generated-mesh" })
		expect(mesh):toEqual { asked = { "generated-mesh" }, applied = 1 }
	end)

	solid("hides the empty mesh while loading and restores authored transparency on success", function(w)
		local editor: Editor
		local id, during: unknown = "", nil
		setupMesh(w, function()
			during = built(editor, id).Transparency
		end)
		editor = w.mount()
		id = insertOn(editor.session, w.first, "MeshPart")
		w.change(editor.session, { transparency = 0.25, meshId = "generated-mesh" })
		expect({ during, built(editor, id).Transparency }):toEqual { 1, 0.25 }
	end)

	solid("uses the latest live transparency after a mesh loads", function(w)
		local fade = Compose.cell<<Sample>>(0.2)
		setupMesh(w, function()
			fade:set(0.6)
		end)
		local design = draft(w.library, w.document)
		design.contract { { id = "fade", kind = "readable", type = "number" } }
		local props: Fixtures.Props = { transparency = { input = "fade" } }
		design.add(w.document.root.id, "MeshPart", authored({ meshId = "generated-mesh" }, props))
		local stop, mounted = mountDesign(w, design.doc, w.library, { bindings = { fade = { readable = fade } } })
		w.settle()
		local part = assert(Support.instance(mounted):FindFirstChildWhichIsA "MeshPart")
		expect(part.Transparency):toBe(0.6)
		w.set(fade, 0.3)
		expect(part.Transparency):toBe(0.3)
		stop()
	end)

	solid("keeps a design texture on a mesh part after its mesh loads", function(w)
		setupMesh(w, nil, function(object)
			object.TextureID = ""
		end)
		local editor, session = w.mount()
		local mesh = insertOn(session, w.first, "MeshPart")
		w.change(session, { textureId = "generated-texture", meshId = "generated-mesh" })
		expect(built(editor, mesh).TextureID):toBe "generated-texture"
	end)

	solid("draws a welded fallback block until a design mesh loads and keeps it when the load fails", function(w)
		local editor: Editor
		local id, failing = "", false
		local seen: { { unknown } } = {}
		local function status(): { unknown }
			local part = built(editor, id)
			return { part:GetAttribute "MeshStatus", part:FindFirstChild "Fallback" ~= nil }
		end
		setupMesh(w, function()
			table.insert(seen, status())
			if failing then
				error "mesh unavailable"
			end
		end)
		editor = w.mount()
		id = insertOn(editor.session, w.first, "MeshPart")
		w.change(editor.session, { size = { 2, 3, 4 }, color = "#336699", material = "Wood", fallback = true })
		expect(status()):toEqual { "fallback", true }
		w.change(editor.session, { meshId = "generated-mesh" })
		expect(seen[#seen]):toEqual { "loading", true }
		expect(status()):toEqual { "ready", false }
		expect(built(editor, id).Transparency):toBe(0)
		failing = true
		w.change(editor.session, { meshId = "missing-mesh" })
		local part = built(editor, id)
		local block = assert(part:FindFirstChild "Fallback")
		local weld = assert(block:FindFirstChildWhichIsA "WeldConstraint")
		expect({ part:GetAttribute "MeshStatus", part.Transparency }):toEqual { "fallback", 0 }
		local values = w.values
		expectProps(block, { ClassName = "Part", Material = "Enum.Material.Wood", CFrame = part.CFrame })
		expect(block.Massless):toBe(true)
		expectProps(block, { Size = values.Vector3.new(2, 3, 4), Color = values.Color3.fromRGB(51, 102, 153) })
		expectProps(block, { Anchored = false, CanCollide = false, CanQuery = false, CanTouch = false })
		expectProps(weld, { Part0 = part, Part1 = block })
		w.change(editor.session, { fallback = false })
		expect(built(editor, id):FindFirstChild "Fallback"):toBeNil()
	end)

	solid("builds a surface appearance's colour and alpha mode without a loader", function(w)
		local editor, session = w.mount()
		local mesh = insertOn(session, w.first, "MeshPart")
		expect(session.insert "SurfaceAppearance"):toBe(true)
		w.change(session, {
			colorMap = "generated-color",
			normalMap = "generated-normal",
			color = "#FF8000",
			alphaMode = "Transparency",
		})
		local appearance = assert(built(editor, mesh):FindFirstChildWhichIsA "SurfaceAppearance")
		expectProps(appearance, { Name = "SurfaceAppearance", AlphaMode = "Enum.AlphaMode.Transparency" })
		expect(appearance.Color):toEqual(w.values.Color3.fromRGB(255, 128, 0))
		roundTrip(session.document:peek(), w.library)
	end)

	solid("loads surface appearance maps through the environment and adopts the loaded appearance", function(w)
		local requests: { { [string]: string } } = {}
		local made: { unknown } = {}
		w.environment.values.surfaceAppearance = function(maps: { [string]: string }): unknown
			table.insert(requests, maps)
			local appearance = w.env.createInstance "SurfaceAppearance"
			table.insert(made, appearance)
			return appearance
		end
		local editor, session = w.mount()
		local mesh = insertOn(session, w.first, "MeshPart")
		expect(session.insert "SurfaceAppearance"):toBe(true)
		w.change(session, { colorMap = "generated-color", metalnessMap = "generated-metalness", alphaMode = "Opaque" })
		local part = built(editor, mesh)
		local count = 0
		for _, item in part:GetChildren() do
			count += if item.ClassName == "SurfaceAppearance" then 1 else 0
		end
		local loaded = assert(part:FindFirstChildWhichIsA "SurfaceAppearance")
		expect({ count, loaded }):toEqual { 1, Support.instance(made[#made]) }
		expectProps(loaded, { Name = "SurfaceAppearance", AlphaMode = "Enum.AlphaMode.Opaque" })
		expect(requests[#requests]):toEqual { ColorMap = "generated-color", MetalnessMap = "generated-metalness" }
		editor.dispose()
		expect(loaded.Parent):toBeNil()
	end)

	solid("tiles and offsets a texture on a 3D part", function(w)
		local editor, session = w.mount()
		insertOn(session, w.first, "Texture")
		w.change(session, { tileU = 27.2, tileV = 13.6, offsetU = 8.5, offsetV = 2 })
		local texture = assert(built(editor, w.first):FindFirstChildWhichIsA "Texture")
		expectProps(texture, { StudsPerTileU = 27.2, StudsPerTileV = 13.6, OffsetStudsU = 8.5, OffsetStudsV = 2 })
		roundTrip(session.document:peek(), w.library)
	end)

	solid("builds physics flags, attributes, attachments, emitters and sounds, and round-trips them", function(w)
		local editor, session = w.mount()
		session.select(w.first)
		changeAll(session, { canCollide = false, canQuery = false, castShadow = false })
		session.change("attributes", { literal = { PoiId = "gate" } })
		insertOn(session, w.first, "Attachment")
		insertOn(session, w.first, "ParticleEmitter")
		changeAll(session, {
			size = { { 0, 0.25 }, { 1, 0 } },
			color = { { 0, "#FF0000" }, { 1, "#0000FF" } },
			lifetime = { 1, 2 },
			spreadAngle = { 10, 20 },
			shape = "Sphere",
		})
		insertOn(session, w.first, "PointLight")
		session.change("enabled", { literal = false })
		insertOn(session, w.first, "Sound")
		w.change(session, { volume = 0.5 })
		local part = built(editor, w.first)
		local emitter = assert(part:FindFirstChildWhichIsA "ParticleEmitter")
		expectProps(part, { CanCollide = false, CanQuery = false, CanTouch = true, CastShadow = false })
		expect(part:GetAttribute "PoiId"):toBe "gate"
		expect({
			assert(part:FindFirstChildWhichIsA "Attachment").Name,
			assert(part:FindFirstChildWhichIsA "PointLight").Enabled,
			assert(part:FindFirstChildWhichIsA "Sound").Volume,
		}):toEqual { "Attachment", false, 0.5 }
		local values = w.values
		local number, color, Color3 = values.NumberSequenceKeypoint.new, values.ColorSequenceKeypoint.new, values.Color3
		expectProps(emitter, {
			Size = tostring(values.NumberSequence.new { number(0, 0.25), number(1, 0) }),
			Color = tostring(values.ColorSequence.new { color(0, Color3.new(1, 0, 0)), color(1, Color3.new(0, 0, 1)) }),
			Lifetime = tostring(values.NumberRange.new(1, 2)),
			SpreadAngle = tostring(values.Vector2.new(10, 20)),
			Shape = "Enum.ParticleEmitterShape.Sphere",
		})
		local source = roundTrip(session.document:peek(), w.library)
		expect(string.find(source, "canTouch", 1, true)):toBe(nil)
	end)
end)

return nil
