--!strict

local Lekt = require("../../../source/Lekt")
local u = Lekt.Unknown
local states: { Lekt.Truth } = { false, u, true }
local andTable: { { Lekt.Truth } } = { { false, false, false }, { false, u, u }, { false, u, true } }
local orTable: { { Lekt.Truth } } = { { false, u, true }, { u, u, true }, { true, true, true } }
local xorTable: { { Lekt.Truth } } = { { false, u, true }, { u, u, u }, { true, u, false } }
local notTable: { Lekt.Truth } = { true, u, false }

local function word(value: Lekt.Truth): Lekt.Word
	return Lekt.New(if value == true then 1 else 0, if value == u then 1 else 0)
end

local function low(value: Lekt.Word): Lekt.Truth
	if bit32.band(value.Unknown, 1) ~= 0 then
		return u
	end

	return bit32.band(value.Value, 1) ~= 0
end

local function equal(value: Lekt.Word, expected: number, mask: number)
	assert(value.Value == expected and value.Unknown == mask)
	assert(bit32.band(value.Value, value.Unknown) == 0)
end

for i, a in states do
	for j, b in states do
		assert(Lekt.And(a, b) == andTable[i][j])
		assert(Lekt.Or(a, b) == orTable[i][j])
		assert(Lekt.Xor(a, b) == xorTable[i][j])
		assert(Lekt.Nand(a, b) == Lekt.Not(andTable[i][j]))
		assert(Lekt.Nor(a, b) == Lekt.Not(orTable[i][j]))
		assert(Lekt.Xnor(a, b) == Lekt.Not(xorTable[i][j]))
		assert(Lekt.Implies(a, b) == orTable[4 - i][j])
		assert(low(Lekt.Band(word(a), word(b))) == andTable[i][j])
		assert(low(Lekt.Bor(word(a), word(b))) == orTable[i][j])
		assert(low(Lekt.Bxor(word(a), word(b))) == xorTable[i][j])
		assert(low(Lekt.Bnand(word(a), word(b))) == Lekt.Not(andTable[i][j]))
		assert(low(Lekt.Bnor(word(a), word(b))) == Lekt.Not(orTable[i][j]))
		assert(low(Lekt.Bxnor(word(a), word(b))) == Lekt.Not(xorTable[i][j]))
	end

	assert(Lekt.Not(a) == notTable[i])
	assert(low(Lekt.Bnot(word(a))) == notTable[i])
end

local a = Lekt.New(0x80000001, 0x2)
equal(a, 0x80000001, 2)
equal(Lekt.New(3, 2), 1, 2)
equal(Lekt.Band(), 0xFFFFFFFF, 0)
equal(Lekt.Bor(), 0, 0)
equal(Lekt.Bxor(), 0, 0)
assert(Lekt.Btest(Lekt.New(0, 1)) == u)
assert(Lekt.Btest(a) == true)
assert(Lekt.Btest(Lekt.New(0)) == false)
equal(Lekt.Lshift(a, 1), 2, 4)
equal(Lekt.Rshift(a, 1), 0x40000000, 1)
equal(Lekt.Arshift(a, 1), 0xC0000000, 1)
equal(Lekt.Arshift(Lekt.New(0, 0x80000000), 1), 0, 0xC0000000)
equal(Lekt.Lrotate(a, 1), 3, 4)
equal(Lekt.Rrotate(a, 1), 0xC0000000, 1)
equal(Lekt.Extract(a, 0, 2), 1, 2)
equal(Lekt.Replace(a, Lekt.New(2, 1), 0, 2), 0x80000002, 1)
equal(Lekt.Byteswap(a), 0x01000080, 0x02000000)
assert(Lekt.Countlz(a) == 0 and Lekt.Countrz(a) == 0)
assert(Lekt.Countlz(Lekt.New(0, 1)) == u)
assert(Lekt.Countrz(Lekt.New(2, 1)) == u)
assert(Lekt.Countlz(Lekt.New(0)) == 32 and Lekt.Countrz(Lekt.New(0)) == 32)
assert(table.isfrozen(a) and table.isfrozen(Lekt))

for _, x in { 0, 1, 0xAAAAAAAA, 0x80000000, 0xFFFFFFFF } do
	for _, y in { 0, 1, 0x55555555, 0x80000000, 0xFFFFFFFF } do
		equal(Lekt.Band(Lekt.New(x), Lekt.New(y)), bit32.band(x, y), 0)
		equal(Lekt.Bor(Lekt.New(x), Lekt.New(y)), bit32.bor(x, y), 0)
		equal(Lekt.Bxor(Lekt.New(x), Lekt.New(y)), bit32.bxor(x, y), 0)
	end

	for _, distance in { -33, -32, -1, 0, 1, 31, 32, 33 } do
		equal(Lekt.Lshift(Lekt.New(x), distance), bit32.lshift(x, distance), 0)
		equal(Lekt.Rshift(Lekt.New(x), distance), bit32.rshift(x, distance), 0)
		equal(Lekt.Arshift(Lekt.New(x), distance), bit32.arshift(x, distance), 0)
		equal(Lekt.Lrotate(Lekt.New(x), distance), bit32.lrotate(x, distance), 0)
		equal(Lekt.Rrotate(Lekt.New(x), distance), bit32.rrotate(x, distance), 0)
	end
end
