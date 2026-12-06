# COMBAT_SPEC.md - Critical-hit system spec

This is the written spec given to the free worker for the three combat-demo files in this folder
(translated from the original Korean).

## 1. Config.luau - settings

| Name | Type | Value | Description |
|---|---|---|---|
| `BaseDamage` | number | `10` | Flat damage added regardless of attack power |
| `CritChance` | number | `0.2` | Crit probability (20%). A crit is decided by `roll < CritChance` |
| `CritMultiplier` | number | `1.5` | Multiplier applied to total damage on a crit |

## 2. CombatSystem.luau - damage calculation

```luau
CombatSystem.calculateDamage(attackPower: number, roll: number?): (number, boolean)
```

- Total damage = `Config.BaseDamage + attackPower`
- Crit check: `(roll or math.random()) < Config.CritChance`
  - Passing `roll` explicitly makes the check deterministic (useful for tests); if omitted, `math.random()` is used.
- On a crit: multiply total damage by `Config.CritMultiplier`, `math.floor` it, return `(integer damage, true)`.
- Otherwise: return `(total damage, false)`.

### Examples (BaseDamage = 10, CritChance = 0.2, CritMultiplier = 1.5)

| attackPower | roll | result |
|---|---|---|
| 5 | 0.1 | `(22, true)` - (10+5) x 1.5 = 22.5, floored to 22 |
| 5 | 0.5 | `(15, false)` |
| 0 | 0.2 | `(10, false)` - `0.2 < 0.2` is false |

## 3. UIAdapter.luau - on-screen display

```luau
UIAdapter.formatDamageText(damage: number, isCrit: boolean): string
UIAdapter.createDamageLabel(parent: Instance, damage: number, isCrit: boolean): TextLabel
```

- `formatDamageText`
  - If `isCrit`: `"CRIT! " .. tostring(damage) .. "!"` (e.g. `"CRIT! 22!"`).
  - Otherwise `tostring(damage)` (e.g. `"15"`).
- `createDamageLabel`
  - Creates a new TextLabel under `parent` and returns it, using `formatDamageText(damage, isCrit)` as the text.
  - **UIScale-friendly sizing**: `Size` and `Position` use Scale only (`UDim2.fromScale`), no Offset; `TextScaled = true`, so a single `UIScale` on the parent resizes the label and its text together.
  - Crit labels are orange-gold (`RGB 255, 170, 0`), normal labels are white.
