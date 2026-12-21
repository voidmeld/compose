--!strict

export type Example = {
	name: string,
	what: string,
	expected: string,
	run: () -> string,
}

local all: { Example } = {
	require "./author-bake",
	require "./design-build",
}

return {
	all = all,
}
