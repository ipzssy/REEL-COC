-- Lanceur de tests Lune : `lune run tests/run`
local T = require("./harness")
for _, name in
	{
		"economy",
		"daynight",
		"incubation",
		"offline",
		"roll",
		"ratelimit",
		"data",
		"vortex",
		"eggfamilies",
		"guardianhit",
		"guardianchase",
		"indexbonus",
		"mutationstats",
		"fusion",
		"dragonroles",
		"tutorial",
		"transactions",
		"progression",
		"admin",
		"guardianpose",
		"biomelight",
		"speedbonus",
	}
do
	T.suite(name, require(`./{name}.spec`))
end
T.finish()
