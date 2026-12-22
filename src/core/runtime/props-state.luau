--!strict

local Weak = require "../weak"
local Types = require "../reactive/types"
type Mapping = Types.Mapping
local mapped: { [unknown]: Mapping } = {}
Weak.keys(mapped)
local applying: { key: string? } = { key = nil }
return { mapped = mapped, applying = applying, unwritten = newproxy(false) }
