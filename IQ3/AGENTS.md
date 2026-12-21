# Скиллы IQ3

Используй только перечисленные скиллы и только когда они нужны для задачи.

- Проект — `caveman`, `roblox-datastores`, `roblox-gamepasses`, `roblox-networking`, `roblox-user-interfaces`.
- Figma — `figma-use`, `figma-spec`, `figma-design-to-code`, `figma-generate-design`.
- Obsidian — `obsidian-markdown`, `obsidian-cli`, `obsidian-bases`.

Результат `figma-design-to-code` всегда адаптируй под Roblox `ScreenGui` и `UDim2` по правилам `roblox-user-interfaces`. Не подгружай другие скиллы.

## Карта команды IQ3

Все пути указаны от папки IQ3. Запускай сборку и тесты из неё по README.md.

| Роль | Основные файлы и папки |
|---|---|
| 1. Геймплей | `src/Server/Gameplay/`, `tests/Gameplay/`, `src/Server/Engine.luau`, оба скрипта Bootstrap |
| 2. Экономика и данные | `src/Server/Economy/`, `tests/Economy/`, `BALANCE.md`. Отвечает также за награды и покупки в Engine |
| 3. Интерфейс | `src/Client/UI/`, HUD и окна вопросов в клиентском Bootstrap. Магазин отображает данные сервера |
| 4. Мир, эффекты и общее | `src/Server/World/`, `src/Client/Effects/`, `src/Shared/`, `assets/`, `blender/`, `tests/World/`, `../IQ-Campus.blend`, `default.project.json`, `bake.luau` |

Engine, Bootstrap, Config и UI объединяют несколько задач. Согласуй затронутые части с соседней ролью, особенно цены, начисления, звук и события Action/Feed. Общий тест — `tests/spec.luau`. Сохраняй границы Server, Client и Shared.
