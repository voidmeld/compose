--!strict

local Design = require "./checks-design"
local Properties = require "./checks-properties"
local Runtime = require "./checks-runtime"
local Scenes = require "./checks-scenes"
local Support = require "./support"

export type Check = Support.Check

local checks: { Check } = {}
for _, group in { Properties, Runtime, Scenes, Design } do
	table.move(group, 1, #group, #checks + 1, checks)
end
return checks
