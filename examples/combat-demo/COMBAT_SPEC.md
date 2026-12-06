# COMBAT_SPEC.md — 치명타(Critical Hit) 시스템 명세

이 폴더(`freellmapi-sandbox/test-project`)의 전투 데모 3개 파일에 대한 명세다.

## 1. Config.luau — 설정

| 이름 | 타입 | 값 | 설명 |
|---|---|---|---|
| `BaseDamage` | number | `10` | 공격력과 무관하게 더해지는 기본 피해량 |
| `CritChance` | number | `0.2` | 치명타 확률(20%). `roll < CritChance` 비교로 판정 |
| `CritMultiplier` | number | `1.5` | 치명타일 때 총 피해량에 곱하는 배율 |

## 2. CombatSystem.luau — 피해 계산

```luau
CombatSystem.calculateDamage(attackPower: number, roll: number?): (number, boolean)
```

- 총 피해량 = `Config.BaseDamage + attackPower`
- 치명타 판정: `(roll or math.random()) < Config.CritChance`
  - `roll`을 직접 넘기면 판정이 결정적이라 테스트에 쓸 수 있고, 생략하면 `math.random()`으로 판정한다.
- 치명타이면: 총 피해량에 `Config.CritMultiplier`를 곱하고 `math.floor`로 내림해 `(정수 피해량, true)`를 돌려준다.
- 아니면: `(총 피해량, false)`를 돌려준다.

### 예시 (BaseDamage = 10, CritChance = 0.2, CritMultiplier = 1.5)

| attackPower | roll | 결과 |
|---|---|---|
| 5 | 0.1 | `(22, true)` — (10+5)×1.5 = 22.5 → 내림 22 |
| 5 | 0.5 | `(15, false)` |
| 0 | 0.2 | `(10, false)` — 0.2 < 0.2는 거짓 |

## 3. UIAdapter.luau — 화면 표시

```luau
UIAdapter.formatDamageText(damage: number, isCrit: boolean): string
UIAdapter.createDamageLabel(parent: Instance, damage: number, isCrit: boolean): TextLabel
```

- `formatDamageText`
  - `isCrit`이 참이면 `"CRIT! " .. tostring(damage) .. "!"` (예: `"CRIT! 22!"`).
  - 거짓이면 `tostring(damage)` (예: `"15"`).
- `createDamageLabel`
  - `parent` 아래에 TextLabel을 새로 만들어 돌려준다. 문구는 `formatDamageText(damage, isCrit)`를 그대로 쓴다.
  - **UIScale 친화적 Scaled 크기**: `Size`와 `Position`을 전부 Scale 값(`UDim2.fromScale`)으로만 정하고 Offset은 쓰지 않는다. 글자는 `TextScaled = true`. 그래서 부모에 `UIScale` 하나만 넣어도 라벨 전체(크기·글자)가 같이 커지고 줄어든다.
  - 치명타 라벨은 주황금색(`RGB 255, 170, 0`), 일반은 흰색으로 구분한다.
