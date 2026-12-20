# 030: итог задания (2026-12-20)

Статус: сделано, тесты `148/148` (19 файлов), `tools/bug_sim.gd` и симулятор в проекте. Предыдущий коммит `06555d9 028`; изменения не закоммичены.

## Причины проблем и исправления
1. **Уход к дальней стороне/под базу и «вспоминание» цели.** `_base_goal_cell_nearest` выбирала клетку заново при каждой перестройке пути, и цель пути прыгала. Теперь `BugAiLite.base_goal_cell` считает сумму «старт → клетка + клетка → точка видимого края», клетка сохраняется в `GrayboxBug.base_goal_cell`, а `_path_to_base`/`_path_for_bug` её переиспользуют (в т.ч. при restore). `_base_goal_cell_for` проверяет `grid.is_walkable(saved)` и контур базы; если клетку позже заняло здание/скала, цель выбирается заново от текущей клетки. `_smooth_world_path` выпрямляет маршрут A*.
2. **Рывки/развороты.** Идущие жуки отталкивались от дерущихся соседей (`_steer_to`). Для `original_lite` (`ai_env_provider` валиден) отталкивание от жуков в `FIGHT` отключено; `classic` не затронут. В `original_lite` разброс спавна — оригинальные ±16 px по обеим осям (сид волны + индекс); в `classic` сохранён прежний веер ±60 px поперёк пути.
3. **Дистанция у базы.** `GrayboxBase.set_attack_edge_rect` задаёт видимый контур арта; ближник бьёт с `BASE_ATTACK_GAP=14 px`, дальник — с `attack_reach()=150 px` от края, выстрел целится в ближайшую точку края. `classic` остаётся на `attack_aim_global`.
4. **Спавн.** Стороны — `SpawnSidePlanner` (029b). В `original_lite` точка появляется в пределах ±16 px от точки стороны (`±4096 / 8192 = ±0.5` клетки × 32 px); за 27-жуковых прогонах со всех сторон `stuck=0`, `goal_switches=0`. В `classic` спавн прежний (±60 px). Отличие от оригинала: `spawn_interval=0.8 с` в игре (в оригинале волна создаётся в `R()`), оставлено ради темпа/баланса; описано в `docs/original/bugs_ai.md`.

## Цифры (симулятор, `--fixed-fps 60`)
Тяжёлый сценарий `right`, `seed=1`, `heavy`, башни `163@(55,39),(48,41),(44,36)`:
- До фикса цели пути (`original_lite`): `goal_switches=13`, `stuck=0`, `reversals=0`, `state_changes=165`, `first_hit_building=8.22`, `first_hit_base=25.28`, `avg_path=822.9`, `shortest=796.0`, `ratio=1.03`.
- После всех правок (`original_lite`, 3 одинаковых прогона): `goal_switches=0`, `stuck=0`, `reversals=0`, `state_changes=168` (21/жук), `first_hit_building=7.52`, `first_hit_base=24.97`, `hits_by_building=42`, `hits_by_base=188`, `avg_path=862.9`, `shortest=780.7`, `ratio=1.11`.
- `classic` на том же сценарии: `goal_switches=0`, `stuck=0`, `reversals=1`, `state_changes=0`, `first_hit_building=7.68`, `first_hit_base=25.78`, `hits_by_building=28`, `hits_by_base=188`, `avg_path=922.6`, `shortest=853.5`, `ratio=1.08`.

27 `basic`, 5 башен (`163,157`), `seed=1`, `original_lite`:
- `right`: база 30.2 с, `first_hit_building=-1`, `first_hit_base=16.00`, хиты базы 375, `stuck=0`, `goal_switches=0`, `reversals=0`, `ratio=1.05`.
- `top`: 47.0 с, `dead=2`, `first_hit_building=12.15`, `first_hit_base=28.67`, хиты 69/377, `stuck=0`, `goal_switches=0`, `reversals=3` (штатные повороты к башням/после боя), `ratio=1.05`.
- `bottom`: 32.5 с, `first_hit_building=7.72`, `first_hit_base=19.32`, хиты 42/375, `stuck=0`, `goal_switches=0`, `reversals=0`, `ratio=1.07`.
- `left`: 46.5 с, `first_hit_building=-1`, `first_hit_base=31.95`, хиты 0/375, `stuck=0`, `goal_switches=0`, `reversals=0`, `ratio=1.01`.

Дальники (`right`, `seed=1`, 6 жуков, без башен): `eye_shooter` lite — первый удар по базе 13.13 с, `edge_d=149.8`, `ratio=0.86` (норма: остановка за 150 px до края, `shortest` — до цели пути); classic — 13.90 с, `ratio=0.86`. `acid_ram` lite 16.25 с, classic 17.35 с, `ratio=1.05`, `stuck=0`.

Примечание: `shortest` после правок считается по сглаженному маршруту, поэтому `ratio` до/после сравнивать только как ориентир.

## Тесты и файлы
- `tests/test_bug_ai_lite.gd`: выбор клетки цели у видимого края, геометрия `GrayboxBase` (точка/дистанция края), дистанция атаки базы для ближника/дальника.
- `tests/test_wave_manager.gd`: детерминированный разброс `original_lite` ±0.5 клетки; `classic` сохраняет веер ±60 px (включая `_spawn_bug`); сохранение `base_goal_cell` при перестройке; перевыбор цели от текущей клетки, если сохранённую клетку заняло здание (`test_lite_base_goal_is_rechosen_when_blocked`).
- `tests/test_bug_sim.gd`: парсинг аргументов и smoke-прогон симулятора с проверкой CSV.
- `tools/bug_sim.gd` + `.tscn`: симулятор; `docs/bug_sim.md`: инструкция и метрики.
- `docs/original/bugs_ai.md`: раздел «Сделано в 030» и отличия спавна.
- Временный `tools/_tmp_test_runner.*` удалён.

## Проверить в игре
- Спавн со всех сторон: жуки идут к базе без крюков/петель, не застревают у скал и базы; разброс точек ±половина клетки.
- `original_lite`: ближники бьют вплотную к видимому краю базы, дальники с 150 px; у башен и базы нет метаний; после боя жук возвращается к базе.
- `classic` (переключением `BUG_AI_MODE`) ведёт себя как раньше; баланс волн не менялся.
