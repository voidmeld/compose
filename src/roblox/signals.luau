--!strict

local Compose = require "../core"
local Engine = require "./engine"

local readAnyMember = Engine.readMember

local function connectSignal<Args...>(signal: Engine.Signal<Args...>, handler: (Args...) -> ()): Compose.Unsubscribe
	local connection = signal:Connect(handler)
	local disconnected = false
	return function()
		if not disconnected then
			disconnected = true
			connection:Disconnect()
		end
	end
end

local function connectNative<Args...>(signal: unknown, handler: (Args...) -> ()): Compose.Unsubscribe
	local connection = Engine.invoke(readAnyMember, signal, "Connect", handler)
	local disconnected = false
	return function()
		if not disconnected then
			disconnected = true
			Engine.invoke(readAnyMember, connection, "Disconnect")
		end
	end
end

return { connectSignal = connectSignal, connectNative = connectNative }
