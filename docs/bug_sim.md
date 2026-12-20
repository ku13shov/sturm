# Симулятор ИИ жуков (`tools/bug_sim.gd`)

Headless-прогон настоящей сцены `res://scenes/gameplay/graybox_vertical_slice.tscn` без окна: волны не запускаются, жуков спавнит симулятор через `_spawn_bug`; игровые баланс, урон и пути не меняются. Нужен для сравнения «до/после» и `classic` против `original_lite` на одном сиде. Игровые файлы не сохраняются.

## Запуск

Из корня проекта (сцена, не `--script`):

```bash
godot --headless --fixed-fps 60 --path . res://tools/bug_sim.tscn -- \
  --side right --bugs 8 --type basic --towers none \
  --mode original_lite --seed 1 --duration 40
```

Пример с башнями: `--towers random --tower-count 4 --tower-ids 163,157 --bugs 27 --duration 75`. Вместо `random` можно передать путь к JSON `[{"building_id":163,"cell":[30,11],"level":1}]`. `--type` принимает id (70) или имя (`basic`, `heavy`, `eye_shooter`, `acid_ram`, `flying_shooter` и т.д.); `--side all` прогоняет 4 стороны подряд. Длительность — секунды симуляции; при гибели базы прогон останавливается раньше. `--spawn-interval` по умолчанию 0.4 с (в игре 0.8 с — ускоренный спавн для коротких прогонов). `BUG_SIM_DEBUG=1` печатает переходы состояний.

`--scenario column` — колонна из 5 солдат (id 163) справа от базы: `x = base_cell.x + 7`, `y = base_cell.y - 3, -1, +1, +3, +5` (шаг 2 клетки, соседние башни запрещены зазором). Ставится, когда башен нет (`--towers none` или пусто); нужна для проверки 030b. Пример: `--side right --bugs 8 --type basic --towers none --scenario column --mode original_lite --duration 40`.

## Что пишется

Файлы в `user://bug_sim/` (`C:/Users/<user>/AppData/Roaming/Godot/app_userdata/Sturmtrupp_Mars_2D/bug_sim/` на Windows), префикс — `--out` или `sim_<mode>_<side>_seed<N>`:

- `*_trajectory.csv`: `time,bug,state,x,y,hp` раз в 0.25 с (`WALK`/`APPROACH`/`FIGHT`, `classic` для старого ИИ).
- `*_events.csv`: `time,bug,event,detail` — `spawn`, `state`, `hit` (цель `base` или `tower:<id>@(x,y)`), `hp_drop`, `stuck`, `died`, `goal_switch`, `reversal`, `base_destroyed`.
- `*_summary.csv`: `key,value` — `mode`, `side`, `seed`, `bug_type`, `bug_count`, `towers_placed`, `sim_time`, `spawned`, `dead`, `base_hp`, `first_hit_building_s`, `first_hit_base_s`, `hits_by_building`, `hits_by_base`, `buildings_targeted`, `stuck`, `goal_switches`, `reversals`, `state_changes`, `avg_path_len`, `avg_shortest`, `path_ratio`.
- В консоль печатается та же сводка и строка на каждого жука.

## Метрики

- `first_hit_*` — время до первого урона по башне/базе; `hit` наносится в момент выстрела/удара (`last_hit_ms`).
- `shortest` — кратчайший сглаженный маршрут от спавна: у `original_lite` до её `base_goal_cell` по клеткам без зданий (только скалы), у `classic` до фронтальной клетки базы с обходом зданий. `path_ratio = avg_path_len / avg_shortest`. У дальников `ratio < 1` (например 0.86) — норма: они останавливаются за 150 px до края базы и не проходят последний отрезок.
- `buildings_targeted` — число уникальных башен, которые жуки выбрали целью (по `ai_target`/`target`/попаданию), удобно в сценарии `column`.
- `goal_switches` — последняя точка пути к базе в `WALK` сменилась больше чем на 1 px (прыжок цели пути между сторонами базы).
- `reversals` — поворот больше 100° между соседними сэмплами 0.25 с дольше 3 px; после смены состояния (`FIGHT→WALK`, `APPROACH→WALK`) направление сравнивается заново, поэтому штатный разворот после боя не считается метанием.
- `stuck` — вне боя и без недавнего удара жук не сдвинулся на 5 px за 2 с; `base_edge_dist_at_hit` для базы смотрится в `hit`-событиях (`edge_d=...`).

Минимальный smoke-тест — `tests/test_bug_sim.gd` (запускает один прогон 0.6 с, проверяет CSV и удаляет тестовые файлы).
