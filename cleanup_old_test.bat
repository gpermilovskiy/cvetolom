@echo off
chcp 65001 >nul
cd /d "%~dp0"
if exist "tools\test_weapon_assembler.gd" del "tools\test_weapon_assembler.gd"
if exist "tools\test_weapon_assembler.gd.uid" del "tools\test_weapon_assembler.gd.uid"
echo OK: tools\test_weapon_assembler.* removed
pause
