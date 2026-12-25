#!/usr/bin/env python3
"""ЦВЕТОЛОМ — офлайн-симулятор баланса v0.3.
Читает balance/parts/*.tres, перебирает все сборки и печатает DPS-таблицу.
Модель урона с M2.0: damage — урон за выстрел целиком, дробины делят его.
С M2.3: HP целей берутся из balance/enemies/*.tres (не из кода), добавлен свип элиты
«Фазовый цвет»: TTK с игрой по цвету и без неё.
Запуск: python3 tools/balance_sim.py [--csv build/balance.csv] [--max-spread 5.0]
        [--target-hp N] [--elite-hp N] [--zone-share 0.5]
Выход: 1, если разброс DPS превышает --max-spread или TTK элиты выходит из окон
       (игра по цвету 4–6 с, без цвета 10–12 с — GDD §5.3).
Только stdlib, без зависимостей.
"""
from __future__ import annotations
import argparse
import csv
import itertools
import re
import statistics
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PARTS = ROOT / "balance" / "parts"
ENEMIES = ROOT / "balance" / "enemies"
ELITE_TRES = ENEMIES / "hooker_elite.tres"
TRASH_TRES = ENEMIES / "crawler.tres"

def _typed(raw: str):
    v = raw.strip()
    if v.startswith('"') and v.endswith('"'):
        return v[1:-1]
    if re.fullmatch(r"-?\d+", v):
        return int(v)
    if re.fullmatch(r"-?\d*\.\d+(e-?\d+)?", v, re.I):
        return float(v)
    if v in ("true", "false"):
        return v == "true"
    return v

def _assign(target: dict, key: str, val: str) -> None:
    key = key.strip()
    val = val.strip()
    m_arr = re.match(r"Array\[.*?\]\(\[(.*)\]\)", val)
    if m_arr:
        target[key] = re.findall(r'SubResource\("(\w+)"\)', m_arr.group(1))
    elif val.startswith("SubResource"):
        target[key] = re.search(r'"(\w+)"', val).group(1)
    else:
        target[key] = _typed(val)

def parse_tres(path: Path) -> tuple[dict, dict]:
    text = path.read_text(encoding="utf-8")
    subs: dict[str, dict] = {}
    main: dict = {}
    cur: dict | None = None
    for line in text.splitlines():
        s = line.strip()
        m = re.match(r"\[sub_resource type=\"(\w+)\" id=\"(\w+)\"\]", s)
        if m:
            cur = {}
            subs[m.group(2)] = cur
            continue
        if s == "[resource]":
            cur = main
            continue
        if s.startswith("["):
            cur = None
            continue
        if cur is not None and "=" in s:
            key, val = s.split("=", 1)
            _assign(cur, key, val)
    return main, subs

def load_parts() -> dict[int, list[dict]]:
    by_slot: dict[int, list[dict]] = {i: [] for i in range(6)}
    for path in sorted(PARTS.glob("*.tres")):
        main, subs = parse_tres(path)
        part = dict(main)
        part["_file"] = path.stem
        affixes = []
        for sid in main.get("affixes", []) or []:
            sub = subs.get(sid, {})
            affixes.append({"stat": int(sub.get("stat", 0)), "value": float(sub.get("value", 0.0))})
        part["_affixes"] = affixes
        by_slot[int(part.get("slot", 1))].append(part)
    return by_slot

def affix_sum(part: dict, stat: int) -> float:
    return sum(a["value"] for a in part["_affixes"] if a["stat"] == stat)

def assemble(barrel: dict, frame: dict, grip: dict, mag: dict,
             stock: dict | None, sight: dict | None) -> dict:
    parts = [barrel, frame, grip, mag] + [p for p in (stock, sight) if p]
    dmg_pct = sum(affix_sum(p, 0) for p in parts)
    rof_pct = sum(affix_sum(p, 1) for p in parts)
    pel_pct = sum(affix_sum(p, 2) for p in parts)
    crit_pct = sum(affix_sum(p, 5) for p in parts)
    pellets = max(1, int(barrel.get("pellets", 1)) + int(pel_pct // 100))
    damage_shot = (float(frame.get("damage_base", 0.0))
                   * (1.0 + float(barrel.get("barrel_mult", 0.0))) * (1.0 + dmg_pct))
    rof = float(frame.get("rof_base", 120.0)) * (1.0 + rof_pct)
    return {
        "name": f"{frame['part_name']} {barrel['part_name']}",
        "pellets": pellets,
        "damage_shot": damage_shot,
        "damage_pellet": damage_shot / pellets,
        "dps": damage_shot * rof / 60.0,
        "dps_legacy": damage_shot * pellets * rof / 60.0,
        "rof": rof,
        "crit": 3.0 * (1.0 + crit_pct),
        "mag": int(mag.get("mag_size", 0)),
        "color": ["AMBER", "CYAN", "GREEN"][int(mag.get("color", 0))],
        "barrel": barrel["_file"], "frame": frame["_file"],
        "grip": grip["_file"], "mag_file": mag["_file"],
        "stock": (stock or {}).get("_file", "-"), "sight": (sight or {}).get("_file", "-"),
    }

def quantile(values: list[float], k: float) -> float:
    return values[min(len(values) - 1, int(len(values) * k))]

def enemy_hp(path: Path, fallback: float) -> float:
    if not path.exists():
        return fallback
    main, _ = parse_tres(path)
    try:
        return float(main.get("max_hp", fallback))
    except (TypeError, ValueError):
        return fallback

def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser()
    ap.add_argument("--csv", default="build/balance.csv")
    ap.add_argument("--target-hp", type=float, default=0.0, help="0 = взять из crawler.tres")
    ap.add_argument("--elite-hp", type=float, default=0.0, help="0 = взять из hooker_elite.tres")
    ap.add_argument("--zone-share", type=float, default=0.5, help="доля попаданий в зону у элиты")
    ap.add_argument("--elite-colors-window", type=float, nargs=2, default=[4.0, 6.0])
    ap.add_argument("--elite-body-window", type=float, nargs=2, default=[10.0, 12.0])
    ap.add_argument("--max-spread", type=float, default=5.0)
    args = ap.parse_args()
    if args.target_hp <= 0.0:
        args.target_hp = enemy_hp(TRASH_TRES, 200.0)
    if args.elite_hp <= 0.0:
        args.elite_hp = enemy_hp(ELITE_TRES, 3200.0)
    p = load_parts()
    rows = [assemble(b, f, g, m, s, si)
            for b, f, g, m, s, si in itertools.product(
                p[0], p[1], p[2], p[3], [None] + p[4], [None] + p[5])]
    dps = sorted(r["dps"] for r in rows)
    legacy = sorted(r["dps_legacy"] for r in rows)
    spread = dps[-1] / max(dps[0], 1e-9)
    print(f"Сборок: {len(rows)}  (стволы={len(p[0])} рамы={len(p[1])} "
          f"рукояти={len(p[2])} магазины={len(p[3])})")
    print(f"Цель: {args.target_hp:.0f} HP, крит x3")
    hdr = f"{'DPS':>7} {'было':>7} {'TTK':>6} {'выстр':>7} {'дроб':>4} {'rpm':>5}  сборка"
    print(hdr)
    print("-" * len(hdr))
    for r in sorted(rows, key=lambda x: -x["dps"])[:10]:
        ttk = args.target_hp / r["dps"]
        print(f"{r['dps']:7.0f} {r['dps_legacy']:7.0f} {ttk:6.2f} {r['damage_shot']:7.0f} "
              f"{r['pellets']:4d} {r['rof']:5.0f}  {r['name']} | "
              f"{r['barrel']}+{r['grip']}+{r['mag_file']}")
    print("Итоги по всем сборкам:")
    print(f"  модель M2.0 (урон/выстрел)  min {dps[0]:7.0f} | med {statistics.median(dps):7.0f} | "
          f"p90 {quantile(dps, 0.9):7.0f} | max {dps[-1]:7.0f}")
    print(f"  legacy (урон x дробины)     min {legacy[0]:7.0f} | med {statistics.median(legacy):7.0f} | "
          f"p90 {quantile(legacy, 0.9):7.0f} | max {legacy[-1]:7.0f}")
    status = "OK" if spread <= args.max_spread else "ПРЕВЫШЕН"
    print(f"  разброс DPS max/min: {spread:.1f}x при пределе {args.max_spread:.1f}x — {status}")
    med = statistics.median(dps)
    crit = statistics.median(r["crit"] for r in rows)
    print("TTK трэша по медиане:")
    print(f"  медиана DPS {med:.0f} -> TTK {args.target_hp / med:.2f} с при {args.target_hp:.0f} HP")
    print(f"  окно 0.5-1.0 с требует HP {med * 0.5:.0f}-{med * 1.0:.0f} при медианном DPS")
    p25 = quantile(dps, 0.25)
    crit_share = args.zone_share * crit + (1.0 - args.zone_share)
    ttk_colors = args.elite_hp / (med * crit_share)
    ttk_body_p25 = args.elite_hp / p25
    ttk_body_med = args.elite_hp / med
    lo_c, hi_c = args.elite_colors_window
    lo_b, hi_b = args.elite_body_window
    ok_colors = lo_c <= ttk_colors <= hi_c
    ok_body = lo_b <= ttk_body_p25 <= hi_b
    print("Элита «Фазовый цвет»:")
    print(f"  HP {args.elite_hp:.0f} из {ELITE_TRES.name}, крит x{crit:.2f}, "
          f"доля попаданий в зону {args.zone_share:.2f}")
    print(f"  TTK с игрой по цвету (медиана {med:.0f} DPS) {ttk_colors:.2f} с "
          f"при окне {lo_c:.0f}-{hi_c:.0f} — {'OK' if ok_colors else 'ПРЕВЫШЕН'}")
    print(f"  TTK по телу (p25 {p25:.0f} DPS) {ttk_body_p25:.2f} с "
          f"при окне {lo_b:.0f}-{hi_b:.0f} — {'OK' if ok_body else 'ПРЕВЫШЕН'}")
    print(f"  справка: тело по медиане {ttk_body_med:.2f} с, "
          f"лучшая сборка {dps[-1]:.0f} DPS -> {args.elite_hp / (dps[-1] * crit_share):.2f} с по цвету")
    out = ROOT / args.csv
    out.parent.mkdir(parents=True, exist_ok=True)
    with out.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)
    print(f"CSV: {out}")
    return 0 if (spread <= args.max_spread and ok_colors and ok_body) else 1

if __name__ == "__main__":
    sys.exit(main())