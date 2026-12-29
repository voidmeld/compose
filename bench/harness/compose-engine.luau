--!strict

local ComposeRoblox = require "../../src/roblox"
local Environment = require "../cost-model"
local Engine = require "../../src/roblox/engine"

local function engineFor(environment: Environment.Environment): ComposeRoblox.Engine
	return {
		new = function(className: string)
			return environment.Instance.new(className)
		end,
		heartbeat = {
			Connect = function(_self: ComposeRoblox.Signal<number>, handler: (number) -> ()): ComposeRoblox.Connection
				return environment.heartbeat:Connect(function(delta: unknown)
					assert(type(delta) == "number")
					handler(delta)
				end)
			end,
		},
		clock = environment.clock,
		typeName = environment.typeName,
		destroy = function(object: unknown)
			environment.instance(object):Destroy()
		end,
		propertyChanged = function(object: unknown, property: string)
			return environment.instance(object):GetPropertyChangedSignal(property)
		end,
		datatypes = {
			Vector2 = Environment.vector2,
			Vector3 = Environment.vector3,
			Color3 = Environment.color3,
			UDim = Environment.udim,
			UDim2 = Environment.udim2,
			CFrame = Environment.cframe,
		},
		readCFrame = function(value: Engine.CFrame): (number, number, number, { number })
			local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = value:GetComponents()
			return x, y, z, { r00, r01, r02, r10, r11, r12, r20, r21, r22 }
		end,
	}
end

return { engineFor = engineFor }
