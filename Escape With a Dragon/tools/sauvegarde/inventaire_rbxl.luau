-- Inventaire hors Studio d'un fichier .rbxl binaire (CQ phase 1, point 6).
-- Lit les blocs du format binaire (LZ4 ou zstd), compte les classes et relève chaque identifiant d'asset
-- (rbxassetid://N ou asset/?id=N) avec la classe.propriété qui le porte.
-- N'utilise pas roblox.deserializePlace (échoue sur la propriété Tags des fichiers récents).
-- Usage : lune run tools/sauvegarde/inventaire_rbxl.luau <place.rbxl> <sortie.csv>
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")

local function lz4Block(src: string, size: number): string
	local out = buffer.create(size)
	local o, i, n = 0, 1, #src
	while i <= n do
		local tok = string.byte(src, i)
		i += 1
		local lit = bit32.rshift(tok, 4)
		if lit == 15 then
			repeat
				local b = string.byte(src, i)
				i += 1
				lit += b
			until b ~= 255
		end
		buffer.writestring(out, o, string.sub(src, i, i + lit - 1))
		o += lit
		i += lit
		if i > n then
			break
		end
		local off = string.byte(src, i) + string.byte(src, i + 1) * 256
		i += 2
		local ml = bit32.band(tok, 15)
		if ml == 15 then
			repeat
				local b = string.byte(src, i)
				i += 1
				ml += b
			until b ~= 255
		end
		ml += 4
		local s = o - off
		for k = 0, ml - 1 do
			buffer.writeu8(out, o + k, buffer.readu8(out, s + k))
		end
		o += ml
	end
	assert(o == size, "taille LZ4 inattendue")
	return buffer.tostring(out)
end

local data = fs.readFile(process.args[1])
assert(string.sub(data, 1, 8) == "<roblox!", "pas un .rbxl binaire")
local classes, counts, ids = {}, {}, {}
local p = 33
while p <= #data do
	local name = string.sub(data, p, p + 3)
	local clen, ulen = string.unpack("<I4I4", data, p + 4)
	p += 16
	local body
	if clen == 0 then
		body = string.sub(data, p, p + ulen - 1)
		p += ulen
	else
		local raw = string.sub(data, p, p + clen - 1)
		p += clen
		body = if string.sub(raw, 1, 4) == "\x28\xb5\x2f\xfd"
			then serde.decompress("zstd", raw)
			else lz4Block(raw, ulen)
	end
	if name == "INST" then
		local cid, ln = string.unpack("<I4I4", body)
		local cname = string.sub(body, 9, 8 + ln)
		local count = string.unpack("<I4", body, 10 + ln)
		classes[cid] = cname
		counts[cname] = (counts[cname] or 0) + count
	elseif name == "PROP" then
		local cid, ln = string.unpack("<I4I4", body)
		local prop = (classes[cid] or "?") .. "." .. string.sub(body, 9, 8 + ln)
		local rest = string.sub(body, 9 + ln)
		for _, pat in { "rbxassetid://(%d+)", "asset/%?id=(%d+)" } do
			for id in string.gmatch(rest, pat) do
				local e = ids[id]
				if not e then
					e = { n = 0, props = {} }
					ids[id] = e
				end
				e.n += 1
				e.props[prop] = true
			end
		end
	elseif name == "END\0" then
		break
	end
end

local keys, kinds = {}, { maillage = 0, texture = 0, script = 0 }
for id, e in ids do
	table.insert(keys, id)
	local ps = {}
	for pr in e.props do
		table.insert(ps, pr)
	end
	table.sort(ps)
	e.list = table.concat(ps, " ")
	local kind = if string.find(e.list, "MeshPart.MeshContent", 1, true)
		then "maillage"
		elseif string.find(e.list, "Source") then "script"
		else "texture"
	kinds[kind] += 1
	e.kind = kind
end
table.sort(keys, function(a, b)
	return #a < #b or (#a == #b and a < b)
end)
local rows = { "id,type,utilisations,proprietes" }
for _, id in keys do
	local e = ids[id]
	table.insert(rows, string.format("%s,%s,%d,%s", id, e.kind, e.n, e.list))
end
fs.writeFile(process.args[2], table.concat(rows, "\n") .. "\n")
local total = 0
for _, c in counts do
	total += c
end
print("instances", total)
for _, c in
	{
		"MeshPart",
		"Bone",
		"SurfaceAppearance",
		"Script",
		"LocalScript",
		"ModuleScript",
		"KeyframeSequence",
		"Animation",
		"Sound",
	}
do
	print("  " .. c, counts[c] or 0)
end
print(
	string.format(
		"identifiants distincts %d (maillages %d, textures %d, cités dans les scripts %d)",
		#keys,
		kinds.maillage,
		kinds.texture,
		kinds.script
	)
)

-- somme de contrôle des maillages (comparable à la place vivante dans Studio)
local h = 0
for _, id in keys do
	if ids[id].kind == "maillage" then
		for k = 1, #id do
			h = (h * 31 + string.byte(id, k)) % 2147483647
		end
		h = (h * 31 + 44) % 2147483647
	end
end
print("somme des maillages", h)
