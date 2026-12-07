-- source/Lekt.luau
--!strict

--# Types

export type Truth = boolean | "lekt"
export type Word = {
	read Value: number,
	read Unknown: number,
}

--# Constants

const UNKNOWN: "lekt" = "lekt"
const ALL_BITS = 0xFFFFFFFF

const Lekt = {
	Unknown = UNKNOWN,
}

--# Functions

--- Constructs a frozen word with disjoint known-one and unknown masks.
function Lekt.New(value: number, unknownMask: number?): Word
	const mask = bit32.band(unknownMask or 0, ALL_BITS)
	return table.freeze({
		Value = bit32.band(value, bit32.bnot(mask)),
		Unknown = mask,
	})
end

--- Negates a truth value while preserving lekt.
function Lekt.Not(value: Truth): Truth
	if value == UNKNOWN then
		return UNKNOWN
	end

	return not value
end

--- Returns false if either operand is false, lekt if unresolved, or true.
function Lekt.And(left: Truth, right: Truth): Truth
	if left == false or right == false then
		return false
	end

	if left == UNKNOWN or right == UNKNOWN then
		return UNKNOWN
	end

	return true
end

--- Returns true if either operand is true, lekt if unresolved, or false.
function Lekt.Or(left: Truth, right: Truth): Truth
	if left == true or right == true then
		return true
	end

	if left == UNKNOWN or right == UNKNOWN then
		return UNKNOWN
	end

	return false
end

--- Returns whether two resolved truth values differ.
function Lekt.Xor(left: Truth, right: Truth): Truth
	if left == UNKNOWN or right == UNKNOWN then
		return UNKNOWN
	end

	return left ~= right
end

--- Negates and of two truth values.
function Lekt.Nand(left: Truth, right: Truth): Truth
	return Lekt.Not(Lekt.And(left, right))
end

--- Negates or of two truth values.
function Lekt.Nor(left: Truth, right: Truth): Truth
	return Lekt.Not(Lekt.Or(left, right))
end

--- Negates xor of two truth values.
function Lekt.Xnor(left: Truth, right: Truth): Truth
	return Lekt.Not(Lekt.Xor(left, right))
end

--- Returns material implication under strong Kleene logic.
function Lekt.Implies(left: Truth, right: Truth): Truth
	return Lekt.Or(Lekt.Not(left), right)
end

--- Negates known bits while preserving unknown bits.
function Lekt.Bnot(word: Word): Word
	return Lekt.New(bit32.bnot(word.Value), word.Unknown)
end

--- Computes the bitwise conjunction of zero or more words.
function Lekt.Band(...: Word): Word
	local value = ALL_BITS
	local possible = ALL_BITS

	for _, word in { ... } do
		value = bit32.band(value, word.Value)
		possible = bit32.band(possible, bit32.bor(word.Value, word.Unknown))
	end

	return Lekt.New(value, bit32.band(possible, bit32.bnot(value)))
end

--- Computes bitwise disjunction of zero or more words.
function Lekt.Bor(...: Word): Word
	local value = 0
	local unknownMask = 0

	for _, word in { ... } do
		value = bit32.bor(value, word.Value)
		unknownMask = bit32.bor(unknownMask, word.Unknown)
	end

	return Lekt.New(value, bit32.band(unknownMask, bit32.bnot(value)))
end

--- Computes bitwise exclusive disjunction of zero or more words.
function Lekt.Bxor(...: Word): Word
	local value = 0
	local unknownMask = 0

	for _, word in { ... } do
		value = bit32.bxor(value, word.Value)
		unknownMask = bit32.bor(unknownMask, word.Unknown)
	end

	return Lekt.New(value, unknownMask)
end

--- Negates the Band result.
function Lekt.Bnand(...: Word): Word
	return Lekt.Bnot(Lekt.Band(...))
end

--- Negates the Bor result.
function Lekt.Bnor(...: Word): Word
	return Lekt.Bnot(Lekt.Bor(...))
end

--- Negates the Bxor result.
function Lekt.Bxnor(...: Word): Word
	return Lekt.Bnot(Lekt.Bxor(...))
end

--- Returns whether the conjunction has at least one set bit.
function Lekt.Btest(...: Word): Truth
	const word = Lekt.Band(...)
	if word.Value ~= 0 then
		return true
	end

	if word.Unknown ~= 0 then
		return UNKNOWN
	end

	return false
end

--- Shifts left, filling vacated bits with known zeroes.
function Lekt.Lshift(word: Word, displacement: number): Word
	return Lekt.New(bit32.lshift(word.Value, displacement), bit32.lshift(word.Unknown, displacement))
end

--- Shifts right, filling vacated bits with known zeroes.
function Lekt.Rshift(word: Word, displacement: number): Word
	return Lekt.New(bit32.rshift(word.Value, displacement), bit32.rshift(word.Unknown, displacement))
end

--- Shifts right, extending the sign bit even when it is unresolved.
function Lekt.Arshift(word: Word, displacement: number): Word
	return Lekt.New(bit32.arshift(word.Value, displacement), bit32.arshift(word.Unknown, displacement))
end

--- Rotates left while preserving each bit state.
function Lekt.Lrotate(word: Word, displacement: number): Word
	return Lekt.New(bit32.lrotate(word.Value, displacement), bit32.lrotate(word.Unknown, displacement))
end

--- Rotates right while preserving each bit state.
function Lekt.Rrotate(word: Word, displacement: number): Word
	return Lekt.New(bit32.rrotate(word.Value, displacement), bit32.rrotate(word.Unknown, displacement))
end

--- Extracts a field at a zero-based offset with a default width of one.
function Lekt.Extract(word: Word, field: number, width: number?): Word
	const size = width or 1
	return Lekt.New(bit32.extract(word.Value, field, size), bit32.extract(word.Unknown, field, size))
end

--- Replaces a field with the low bits of another word.
function Lekt.Replace(word: Word, replacement: Word, field: number, width: number?): Word
	const size = width or 1
	return Lekt.New(
		bit32.replace(word.Value, replacement.Value, field, size),
		bit32.replace(word.Unknown, replacement.Unknown, field, size)
	)
end

--- Reverses the order of the four bytes in a word.
function Lekt.Byteswap(word: Word): Word
	return Lekt.New(bit32.byteswap(word.Value), bit32.byteswap(word.Unknown))
end

--- Returns the leading zero count if all resolutions agree.
function Lekt.Countlz(word: Word): number | "lekt"
	const count = bit32.countlz(word.Value)
	if count ~= bit32.countlz(bit32.bor(word.Value, word.Unknown)) then
		return UNKNOWN
	end

	return count
end

--- Returns the trailing zero count if all resolutions agree.
function Lekt.Countrz(word: Word): number | "lekt"
	const count = bit32.countrz(word.Value)
	if count ~= bit32.countrz(bit32.bor(word.Value, word.Unknown)) then
		return UNKNOWN
	end

	return count
end

return table.freeze(Lekt)
