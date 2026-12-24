# ЦВЕТОЛОМ
FPS лутер-шутер-рогалик: модульное оружие на ходу + цветовые уязвимости.
Godot 4.7.x (Forward+), low-poly постсоветский хоррор, RU, PC + Steam Deck.

## Запуск
1. Открыть `project.godot` в Godot 4.7.x.
2. File > Run: `tools/setup_input.gd`, затем `tools/setup_project.gd` (один раз).
3. F5.

## Тесты (GUT)
В редакторе — панель GUT. Headless:
```
godot --headless -d -s --path "$PWD" addons/gut/gut_cmdln.gd -gconfig=.gutconfig.json -gexit
```
CI: `.github/workflows/gut.yml` (Godot 4.7.2, GUT на каждый push/PR).

## Баланс
```
python3 tools/balance_sim.py
```
DPS-таблица 240 сборок, CSV в `build/balance.csv`; выход 1, если разброс DPS > 5×.

Документы: `GDD.md`, `docs/M2_PLAN.md`, `docs/QA.md`, `docs/ART_BIBLE.md`, `docs/ASSETS_LICENSES.md`, `AGENT_RULES.md`.
