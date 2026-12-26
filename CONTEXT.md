```markdown
# ЦВЕТОЛОМ — контекст (синхронизация за 1 экран)

FPS-лутер-шутер-рогалик: модульное оружие на ходу + цветовые уязвимости.
Godot 4.7.2 (Forward+), low-poly постсоветский хоррор, RU, PC + Steam Deck.

## Текущий курсор
Готово: M0, M1, M2.0–M2.3.0, M2.4 (тег `m2.4`), M2.5 (тег `m2.5`).
Очередь: **2.5.6** тултип лута + лом за разбор → **M2.6** хаб/сейв/мета/торговец/геймпад (тег `m2.6`).
Порядок задач и статусы — в `TASKS.md`; стадии и гейты — в `STAGES.md`; приёмки — в `docs/QA.md`.

## Карта репозитория
- `src/core/` — модель: `weapon_part_def.gd`, `weapon_assembler.gd`, `combat_math.gd`, `palette.gd`, `affix_def.gd`, `loot_roller.gd`, `game_director.gd`, `sfx.gd`, `telemetry.gd`, `run_state.gd`.
- `src/combat/` — боёвка: `hitscan_weapon.gd`, `pickup.gd/.tscn`, `enemy*.gd`, `enemy_def.gd`, `weak_zone.gd`, `shot_fx.gd`, `dummy_target.gd`, `mannequin.tscn`.
- `src/player/` — `player.gd/.tscn`. `src/ui/` — `weapon_panel.gd`, `post_fx.gdshader`.
- `src/world/` — `arena`, `floor_director`, `room*`, `door`, `spawn_director`.
- `balance/` — данные: `parts/*.tres` (шаблоны), `enemies/*.tres`, `rooms/*.tres`, `loot_tiers.csv`, `loot_stats.csv`, `affix_pool.csv`, `weapons.csv`.
- `tools/` — генераторы/проверки: `build_parts.gd`, `build_scenes.gd`, `build_enemies.gd`, `build_rooms.gd`, `build_viewmodels.gd`, `check_classes.gd`, `setup_input.gd`, `setup_project.gd`, `roll_sample.gd`, `balance_sim.py`.
- `tests/` — GUT. `docs/` — GDD, STAGES, QA, ART_BIBLE, ASSETS_LICENSES, M2_PLAN. Корень: `AGENT_RULES.md`, `TASKS.md`, `CONTEXT.md`.
- `addons/` — `gut` (тесты), `godot_ai` (dev-инструмент, в билд не экспортировать).

## Инварианты кода (нарушение = переделка)
- Полная типизация GDScript; вывод типа из Variant — ошибка; касты `as`.
- Формулы урона/статов — только `CombatMath`/`WeaponAssembler`; UI читает готовые статы.
- Данные — в `.tres`/`.csv`, не в коде; симулятор читает HP из `balance/enemies/*.tres`.
- `%`-строки: литеральный процент → `%%`.
- `SubViewportContainer` всегда `mouse_filter = STOP`.
- Не `free()` в колбэке своего сигнала: `remove_child` + `queue_free`.
- Слои коллизий и input-map — из `tools/setup_*.gd`.
- `main.gd` — однострочник `extends GameDirector`; логика в class_name-скриптах.

## Контракты ядра
**Оружие** (`ReloadKind`): SINGLE=барабан (SEMI → cooldown 0, темп=клики; AUTO → 60/rof; окна DRUM_START 0.2 / DRUM_END 0.1 блокируют прерывание; прерывание выстрелом только в LOAD при ammo≥1). SWAP=магазин (окно center 0.5, width `perfect_window`; успех → мгновенно полный маг; промах +0.4 с, одна попытка). NONE=плазма (луч 20 Гц, урон `base*(0.35+1.65*heat)`, перегрев при heat≥1).

**Два цветовых канала (не смешивать!):**
- Стихия `WeaponColor {AMBER,CYAN,GREEN,COLORLESS}` — модификация урона **только рам**; крит ×3 при совпадении с зоной; COLORLESS не критует. Подаётся формой-глифом ▲●■◇, прицелом, тинтом вьюмодели.
- Редкость `TierColor` по тиру (t0 серый…t5 красный) — внешний вид лута: цвет сферы-пикапа и имени детали. Выводится из тира, не роллится отдельно.

**Лут** (`LootRoller.roll(template, floor, rng)`): тир по `loot_tiers.csv` (веса вверх), статы вокруг медианы `base*(1+0.25*tier)` ±15%, стихия рамы с шансом `min(0.25, 0.05*(1+0.1*(floor-1)))`, аффиксы = tier, `scrap*(1+0.5*tier)`. Стартовый инвентарь пуст — лут единственный источник деталей.

## Команды
```
# один раз
File → Run tools/setup_input.gd, tools/setup_project.gd
# тесты
godot --headless -d -s --path . addons/gut/gut_cmdln.gd -gconfig=.gutconfig.json -gexit
python tools/balance_sim.py
# генерация данных/сцен
File → Run tools/build_parts.gd, tools/build_scenes.gd
godot --headless -s tools/roll_sample.gd
```

## Порядок работы
1. Сверяйся с `docs/` и `TASKS.md`, не с памятью чата.
2. Поставка = полные файлы с точными путями + строка приёмки.
3. Гейт закрыт, только если GUT зелёный + `balance_sim.py` exit 0 + скрин/лог + коммит/тег.
4. Ассеты — только CC0/CC-BY/OFL, реестр `docs/ASSETS_LICENSES.md` пополняется сразу.
```
