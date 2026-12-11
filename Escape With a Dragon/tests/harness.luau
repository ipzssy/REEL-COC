local process = require("@lune/process")
local H = { passed = 0, failed = 0 }
function H.suite(name, fn)
	local ok, err = pcall(fn, H)
	if not ok then
		H.failed += 1
		print(`✗ [{name}] {err}`)
	else
		print(`✓ {name}`)
	end
end
function H.eq(a, b, msg)
	if a ~= b then
		error(`{msg or "eq"}: attendu {tostring(b)}, obtenu {tostring(a)}`, 2)
	end
	H.passed += 1
end
function H.near(a, b, eps, msg)
	if math.abs(a - b) > (eps or 1e-6) then
		error(`{msg or "near"}: attendu {b}, obtenu {a}`, 2)
	end
	H.passed += 1
end
function H.ok(c, msg)
	if not c then
		error(msg or "assertion", 2)
	end
	H.passed += 1
end
function H.finish()
	print(`\n{H.passed} assertions OK, {H.failed} suites en échec`)
	process.exit(if H.failed > 0 then 1 else 0) -- sortie forcée : les serveurs simulés ont des boucles sans fin
end
return H
