"""Дамп проекта ЦВЕТОЛОМ. Корень = родитель папки tools/.
Запуск: двойной клик, или из cmd: py tools/dump_project.py
Результат: PROJECT_DUMP.txt в корне проекта, лог в tools/dump_log.txt."""
from pathlib import Path
import sys, os, traceback

# Корень проекта = родитель папки, где лежит этот скрипт
SELF = Path(__file__).resolve()
ROOT = SELF.parent.parent
LOG = SELF.parent / "dump_log.txt"
OUT = ROOT / "PROJECT_DUMP.txt"
EXTS = {".gd", ".tscn", ".tres", ".csv", ".md", ".json", ".gdshader", ".cfg", ".txt", ".py"}
SKIP_DIRS = {".godot", ".git", "addons", "build", "__pycache__", ".github"}

def main() -> None:
    with LOG.open("w", encoding="utf-8") as log:
        log.write(f"Корень проекта: {ROOT}\n")
        if not (ROOT / "project.godot").is_file():
            log.write("ОШИБКА: project.godot не найден — скрипт лежит не в cvetolom/tools/\n")
            return
        files: list[Path] = []
        for p in sorted(ROOT.rglob("*")):
            if (p.is_file() and p.suffix in EXTS
                    and not any(skip in p.parts for skip in SKIP_DIRS)):
                files.append(p)
        log.write(f"Найдено файлов: {len(files)}\n")
        with OUT.open("w", encoding="utf-8") as f:
            f.write(f"# Дамп проекта ЦВЕТОЛОМ, файлов: {len(files)}\n\n")
            for p in files:
                f.write(f"\n{'='*80}\n# FILE: {p.as_posix()}\n{'='*80}\n")
                try:
                    f.write(p.read_text(encoding="utf-8"))
                except UnicodeDecodeError:
                    f.write("[бинарный файл, пропущен]\n")
        log.write(f"Записано: {OUT} ({OUT.stat().st_size} байт)\n")
        log.write("Готово.\n")

if __name__ == "__main__":
    try:
        main()
    except Exception:
        with LOG.open("a", encoding="utf-8") as log:
            log.write("\nИСКЛЮЧЕНИЕ:\n")
            log.write(traceback.format_exc())
    finally:
        print(f"Лог: {LOG}")
        print(f"Дамп: {OUT}")
        print("Нажми Enter, чтобы закрыть окно...")
        input()