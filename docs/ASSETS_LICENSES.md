# Реестр лицензий ассетов
Формат: файл | источник-URL | автор | лицензия | дата
<!-- пример: assets/fonts/PressStart2P-Regular.ttf | https://fonts.google.com/specimen/Press+Start+2P | CodeMan38 | OFL | 2026-12-24 -->

## Вьюмодель оружия (M2.3.0)
В игре используются реальные GLB Night Shift в сценах-обёртках; ориентация, масштаб и дульный маркер
выставляются в `tools/build_viewmodels.gd`.

| Вид оружия | GLB | Имя в каталоге | Масштаб сцены |
|---|---|---|---:|
| Дробовик | `Standard/Shotguns & sport/Switchyard.glb` | Pump shotgun | 0.48 |
| Винтовка (автомат) | `Standard/Automatics/Transit.glb` | Drum SMG | 0.72 |
| Длинный ствол | `Standard/Rifles/Timber.glb` | Woodland rifle | 0.52 |

`HitscanWeapon` подхватывает `viewmodel_<вид>.tscn` по конвенции имени, иначе `.glb`; явный путь
из поля `viewmodel` у ствола (`balance/parts/barrel_*.tres`) имеет приоритет. Если файла нет —
вьюмодели нет, игра продолжает работать.

README пакета задаёт метры, +Y up, muzzle по -X; обёртка поворачивает модель на -90° вокруг Y,
чтобы ствол был направлен по -Z, и добавляет Marker3D `Muzzle` по длине из `Inventory.csv`.

Правила приёмки ассета (§9 AGENT_RULES):
1. Лицензия только CC0 / CC-BY / OFL; имя автора и URL источника обязательны в строке реестра ниже.
2. Готовая `.glb`: текстуры nearest для пиксельного стиля; проверить импортированные оси и масштаб в сцене.
3. Маркер `Muzzle` — дульный срез, к нему подтягивается вспышка MuzzleLight; меш `Tint` опционален.

| Файл | Источник-URL | Автор | Лицензия | Дата |
|---|---|---|---|---|
| assets/models/Night-Shift-10-Free-CC0/** | пакет Night Shift, LICENSE.txt внутри пака | Polyy.ai | CC0 1.0 Universal | 2026-12-25 |
| assets/models/viewmodel_shotgun.tscn | сцена-обёртка для Night-Shift/.../Switchyard.glb | Polyy.ai (исходная модель) | CC0 1.0 Universal | 2026-12-25 |
| assets/models/viewmodel_rifle.tscn | сцена-обёртка для Night-Shift/.../Transit.glb | Polyy.ai (исходная модель) | CC0 1.0 Universal | 2026-12-25 |
| assets/models/viewmodel_long.tscn | сцена-обёртка для Night-Shift/.../Timber.glb | Polyy.ai (исходная модель) | CC0 1.0 Universal | 2026-12-25 |
| assets/textures/weapons/weapon_shotgun.png | https://arcadeisland.itch.io/guns-asset-pack-v1 | arcadeisland | НЕ ПОДТВЕРЖДЕНА; PNG не используются в игре | 2026-12-25 |
| assets/textures/weapons/weapon_rifle.png | https://arcadeisland.itch.io/guns-asset-pack-v1 | arcadeisland | НЕ ПОДТВЕРЖДЕНА; PNG не используются в игре | 2026-12-25 |
| assets/textures/weapons/weapon_pistol.png | https://arcadeisland.itch.io/guns-asset-pack-v1 | arcadeisland | НЕ ПОДТВЕРЖДЕНА; PNG не используются в игре | 2026-12-25 |

Night Shift: README.txt задаёт оси (+Y up, muzzle по -X), единицы метры; Inventory.csv задаёт длины.
LICENSE.txt объявляет public-domain dedication CC0 1.0 Universal и ссылается на официальный текст:
https://creativecommons.org/publicdomain/zero/1.0/. Модели в игре — `Switchyard` (Pump shotgun),
`Transit` (Drum SMG) и `Timber` (Woodland rifle); исходные файлы и LICENSE сохранены в проекте.
Позиция muzzle в обёртках считается по длине из Inventory.csv; внешний поворот -90° вокруг Y
переводит muzzle-направление -X в направление камеры -Z.

### Открытые замечания
1. Три PNG из старого arcadeisland-пака остаются в `assets/textures/weapons/` как неиспользуемые
   источники/запас; лицензия всё ещё не подтверждена. Они не участвуют в игровых сценах и не нужны
   для сборки текущих вьюмоделей. Удалять их по умолчанию не стал.
2. `assets/free_assets/` в `.gitignore` — исходные пакеты в репозиторий не идут, только явно выбранные
   и зарегистрированные ассеты.
