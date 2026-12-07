---
title: Lekt
description: Three-valued logic and 32-bit operations for Luau.
---

Lekt implements strong Kleene three-valued logic and 32-bit operations in one Luau ModuleScript.

Download the model from [GitHub Releases](https://github.com/Kooraseru-Hub/Lekt/releases) and insert it into Roblox Studio.

```luau
const Lekt = require("./Lekt")

print(Lekt.And(true, Lekt.Unknown)) -- lekt
print(Lekt.And(false, Lekt.Unknown)) -- false

const result = Lekt.Band(Lekt.New(1, 2), Lekt.New(3))
print(result.Value, result.Unknown) -- 1, 2
```

The truth values are `true`, `false`, and `"lekt"`. Native Luau Boolean operators do not implement ternary logic. Use the explicit functions.

A word has two disjoint unsigned 32-bit masks: `Value` for known ones and `Unknown` for unresolved bits. Other positions are known zeroes. Construct words through `New`; results are frozen. Unresolved bits are independent possibilities, not symbolic variables with tracked correlations. Zero counts return `"lekt"` if the result depends on unknown bits. Shift, rotation, and field arguments follow bit32 semantics.

| Function | Description |
| --- | --- |
| `New` | Constructs a frozen word with disjoint known-one and unknown masks. |
| `Not` | Negates a truth value while preserving lekt. |
| `And` | Returns false if either operand is false, lekt if unresolved, or true. |
| `Or` | Returns true if either operand is true, lekt if unresolved, or false. |
| `Xor` | Returns whether two resolved truth values differ. |
| `Nand` | Negates and of two truth values. |
| `Nor` | Negates or of two truth values. |
| `Xnor` | Negates xor of two truth values. |
| `Implies` | Returns material implication under strong Kleene logic. |
| `Bnot` | Negates known bits while preserving unknown bits. |
| `Band` | Computes the bitwise conjunction of zero or more words. |
| `Bor` | Computes bitwise disjunction of zero or more words. |
| `Bxor` | Computes bitwise exclusive disjunction of zero or more words. |
| `Bnand` | Negates the Band result. |
| `Bnor` | Negates the Bor result. |
| `Bxnor` | Negates the Bxor result. |
| `Btest` | Returns whether the conjunction has at least one set bit. |
| `Lshift` | Shifts left, filling vacated bits with known zeroes. |
| `Rshift` | Shifts right, filling vacated bits with known zeroes. |
| `Arshift` | Shifts right, extending the sign bit even when it is unresolved. |
| `Lrotate` | Rotates left while preserving each bit state. |
| `Rrotate` | Rotates right while preserving each bit state. |
| `Extract` | Extracts a field at a zero-based offset with a default width of one. |
| `Replace` | Replaces a field with the low bits of another word. |
| `Byteswap` | Reverses the order of the four bytes in a word. |
| `Countlz` | Returns the leading zero count if all resolutions agree. |
| `Countrz` | Returns the trailing zero count if all resolutions agree. |

See the [API reference](./reference/) and [release notes](./release-notes/).
