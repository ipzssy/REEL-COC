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
		"comportement",
		"inclinaison",
		"guardianpose",
		"biomelight",
		"speedbonus",
		"transport",
		"progressioninfo",
		"balancef4",
		"profileschema",
		"migration_emplacements",
		"movecheck",
		"assistance",
		"securite_reseau",
		"meilleursdragons",
		"economievariante",
		"recuperation",
		"volmonture",
		"entrainementforce",
		"volsgroupes",
		"trajectoirevol",
	}
do
	T.suite(name, require(`./{name}.spec`))
end
T.finish()
