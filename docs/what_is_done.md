# what_is_done.md

Что уже сделано в проекте. Обновляет Директор после каждого принятого handoff.
Формат записи: `дата | компонент | что готово | файлы | кто`.

## Состояние на 2026-11-07 (коммит `dad0284`, ветка `main`)

| Компонент | Статус | Файлы |
|---|---|---|
| Данные существ, отношений, способностей | Готово (9 существ) | `scripts/data/*.gd`, `data/creatures/*.tres` |
| Расчёт отношений и способностей | Готово | `scripts/domain/relationships/` |
| Расчёт счастья стола (линейный и круговой) | Готово | `scripts/domain/happiness/` |
| Цель хозяина HARMONY | Готово | `scripts/domain/objectives/host_objective_evaluator.gd` |
| Цель хозяина DISCORD | Реализована, нужна проверка Критиком | то же, `data/hosts/discord_spirit.tres`, `data/levels/discord_test.tres` |
| Цель хозяина NATURE | Не сделано (предупреждение в коде) | то же |
| Drag-and-drop и обмен местами | Готово | `scripts/gameplay/placement_controller.gd`, `seat_slot.gd`, `creature_card.gd` |
| Построение уровня из данных | Готово | `scripts/gameplay/level_scene_builder.gd` |
| HUD, окно результата, интро уровня | Готово, файл большой | `scripts/gameplay/gameplay_controller.gd` |
| Каталог уровней (3 уровня) | Готово | `scripts/data/level_catalog.gd`, `data/levels/level_catalog.tres` |
| Локации и фоны (2 локации) | Готово, нужна 3-я (рощa) | `data/locations/`, `art/locations/` |
| Портреты существ | Готово (9 jpg, AI-плейсхолдеры) | `art/creatures/portraits/` |
| Локализация ru / ky / en / tr | Частично, 15 ключей | `localization/translations.csv` |
| Интро и сохранение `intro_seen` | Готово | `scenes/intro/`, `scenes/startup/`, `scripts/core/save_manager.gd` |
| Главное меню, выбор уровня | Готово | `scenes/main_menu/`, `scenes/level_select/`, `scripts/ui/` |
| Тест-сцены (ручные) | Есть, автотестов нет | `scenes/tests/`, `scripts/tests/` |

## Известный технический долг
- `gameplay_controller.gd` около 1250 строк при лимите 300. Нужно разбить по фичам (HUD, интро, окно результата, навигация).
- Дубли `relationship_test.gd` в трёх местах.
- Имя `zheztyrnak` в данных и `zhetyrnak.jpg` в портретах.
- В локализации нет ключей описаний, ролей, названий уровней, текстов интро и HUD.

## Не начато (есть в GDD)
Альбом и фрагменты легенд, монетки, колода и рука по 4 карточки, иконки и анимации эмоций, случайный выбор локаций, цель NATURE, существа Кумайык, Тулпар, Дөө, Үй Ээси, Убыр.
