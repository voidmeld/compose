--!strict
local Compose = require "../src/core"
local TestScene = require "../test-scene"
type Connection = { name: string }

local function run(): string
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	local Host, opened, closed = runtime.constructors, 0, 0
	local connect = Compose.createSharedResource(function(): (Connection, () -> ())
		opened += 1
		return { name = "connection" }, function()
			closed += 1
		end
	end)
	local refused, failure: unknown = pcall(function()
		return connect()
	end)
	assert(not refused, "ownerless acquire should fail")
	local diagnostic = assert(Compose.parseDiagnostic(tostring(failure)))

	local ticks = Compose.cell(0)
	local scope = Compose.createRootOwner(function()
		assert(connect().name == "connection")
		local seen = Compose.accumulator {
			from = ticks,
			initial = 0,
			reduce = function(prev: number, v: number): number
				return prev + v
			end,
		}
		runtime.mount(function()
			return Host.Frame "Hud" {
				Text = function(use: Compose.Use): string
					return ("seen %d"):format(use(seen))
				end,
			}
		end, test.root)
	end, runtime.reactor)
	ticks:set(2)
	ticks:set(3)
	runtime:settle()
	local text = test.propertyOf(test.childrenOf(test.root)[1], "Text")

	local pooled = Compose.withRootOwner(function(): number
		local pool = Compose.createPool {
			create = function(): { id: number }
				return { id = 0 }
			end,
			destroy = function()
				closed += 1
			end,
			maxRetained = 2,
		}
		local a, b = pool.acquire(), pool.acquire()
		a.release()
		b.release()
		return pool.idle()
	end, runtime.reactor)
	local afterJob = closed
	scope.dispose()
	assert(
		Compose.outstandingMounts() == 0 and test.liveNodes() == 1 and test.isAlive(test.root) and opened == 1,
		"shutdown mismatch"
	)
	return ("refused %s | %s | pooled=%d | releasedByJob=%d | closed=%d"):format(
		diagnostic.code,
		tostring(text),
		pooled,
		afterJob,
		closed
	)
end

return {
	name = "root-scope",
	what = "an entry point with no ambient owner: one long-lived root for the process, one scoped root for a boot job",
	expected = "refused async/shared-no-owner | seen 5 | pooled=2 | releasedByJob=2 | closed=3",
	run = run,
}
