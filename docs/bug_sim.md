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

`--groups on|off` (031b, по умолчанию off, только `original_lite`): вся очередь выходит сразу группами 1-3 с лидером, лимит 30. Метрики: `max_alive`, `group_spread_max` (клетки), `time_to_clear_wave`, `bugs_damaged_same_time` (разные жуки с уроном за 1 с), `physics_ms` (реальное wall-clock время тика headless-симулятора, мс; монитор `Performance.TIME_PHYSICS_PROCESS` под `--fixed-fps` не подходит) и `physics_ms_30` (то же по тикам, когда живых `>= 30`).

`--follow on|off` (039) выставляет `GameBalance.BUG_GROUP_FOLLOW_ENABLED` на прогон (без аргумента остаётся значение по умолчанию из `GameBalance`). В сводке и `*_summary.csv`: `follow`, `leaders`, `followers` (по тому, кем жук был в группе на спавне), `walk_stops`, `backtracks`.

`--scenario narrow` (039) — поперёк подхода от стороны спавна к базе на расстоянии 10 клеток от базы ставится стена скал (ядро на сетке) с проходом в 1 клетку на линии спавна (соседние с проходом клетки стены остаются ядром, буфер прохода снят). Для проверки остановок в узком проходе: `--side right --bugs 8 --type basic --towers none --scenario narrow --mode original_lite --groups on --follow on --seed 1 --duration 60`.

## Сколько гонять (правило для агентов)
- При отладке: сиды 1–3, 4 стороны, только изменённый режим.
- Полная матрица: один раз перед закрытием задания и только если менялось движение жуков.
- `classic` и выключенный лидер не гонять, если их код не менялся.
- Запускать 3–4 прогона параллельно, у каждого свой `--out`; `physics_ms` мерить отдельно, по одному, на свободной машине.
- Уменьшать `--duration`, если все жуки уже дошли и дерутся.

`--scenario column` — колонна из 5 солдат (id 163) справа от базы: `x = base_cell.x + 7`, `y = base_cell.y - 3, -1, +1, +3, +5` (шаг 2 клетки, соседние башни запрещены зазором). Ставится, когда башен нет (`--towers none` или пусто); нужна для проверки 030b. Пример: `--side right --bugs 8 --type basic --towers none --scenario column --mode original_lite --duration 40`.

`--scenario towers_ring` (031a) — кольцо из 4 башен между базой и стороной спавна (`--side`, по умолчанию right): слабая солдатская башня ур.1 (id 163, О=5, радиус 2) ближе к спавну, три сильных лазерных ур.3 (id 157, О=10, радиус 3) вокруг; верхняя и нижняя простреливают клетки у слабой. Позиции печатаются строкой `[bug_sim] towers_ring placements: ...`. Пример: `--side right --bugs 4 --type acid_ram --towers none --scenario towers_ring --mode original_lite --seed 1 --duration 25`.

`--scenario far_shot` (задание 035) — проверка «дальнего выстрела по базе»: зум и камера игрока с другой стороны (`--zoom F`, 0.75..1.5, по умолчанию 1.0; фокус — точка спавна стороны), база по желанию со щитом (`--shield`, `building_shield.install(1)`). Если `--type`/`--level` не заданы, берётся `eye_shooter` 20 уровня (волна 80+). Пример: `--side top --bugs 3 --scenario far_shot --zoom 1.5 --shield --duration 55 --spawn-interval 0.3`. Префикс файлов по умолчанию — `sim_far_shot_<side>_z<zoom>_<shield|noshield>_seed<N>`; в сводке и `*_summary.csv` появляются `far_base_shots` (попадания по базе с `edge_d > attack_reach()+2`, должны быть 0), `far_shots_cancelled` (отмены защиты 035, см. события `far_shot_cancelled`), `far_shot_assert` (`ok`/`FAIL`), `scenario`, `zoom`, `shield`.

## Что пишется

Файлы в `user://bug_sim/` (`C:/Users/<user>/AppData/Roaming/Godot/app_userdata/Sturmtrupp_Mars_2D/bug_sim/` на Windows), префикс — `--out` или `sim_<mode>_<side>_seed<N>`:

- `*_trajectory.csv`: `time,bug,state,x,y,hp` раз в 0.25 с (`WALK`/`APPROACH`/`FIGHT`, `classic` для старого ИИ).
- `*_events.csv`: `time,bug,event,detail` — `spawn`, `state`, `target` (первая цель-здание жука, `tower:<id>@(x,y)`), `attack_cell` (смена клетки атаки до боя), `hit` (цель `base` или `tower:<id>@(x,y)`), `hp_drop`, `stuck`, `died`, `goal_switch`, `reversal`, `walk_stop`, `backtrack`, `base_destroyed`. У `walk_stop`/`backtrack` в `detail`: состояние, позиция, скорость или `base_d`/`min_d`/`rise`, роль (`solo`/`leader`/`follower`), `group`, `leader_d`, соседи в радиусе 44 (`walk`/`fight`), ближайший жук и его состояние, расстояние до базы и причина (`follow_stop`, `follow_rock_line`, `follow_steer`, `crowd_push`, `blocked_building`, `near_base`, `walk_steer`, `approach`, `other`).
- `*_summary.csv`: `key,value` — `mode`, `side`, `seed`, `bug_type`, `bug_count`, `towers_placed`, `sim_time`, `spawned`, `dead`, `base_hp`, `first_hit_building_s`, `first_hit_base_s`, `hits_by_building`, `hits_by_base`, `far_base_shots`, `far_shots_cancelled`, `far_shot_assert`, `scenario`, `zoom`, `shield`, `buildings_targeted`, `targeted_labels`, `attack_cells`, `attack_cell_changes`, `stuck`, `goal_switches`, `reversals`, `state_changes`, `avg_path_len`, `avg_shortest`, `max_alive`, `follow`, `leaders`, `followers`, `walk_stops`, `backtracks`, `group_spread_max`, `time_to_clear_wave`, `bugs_damaged_same_time`, `physics_ms`, `physics_ms_30`, `path_ratio`.
- В консоль печатается та же сводка и строка на каждого жука.

## Метрики

- `first_hit_*` — время до первого урона по башне/базе; `hit` наносится в момент выстрела/удара (`last_hit_ms`).
- `shortest` — кратчайший сглаженный маршрут от спавна: у `original_lite` до её `base_goal_cell` по клеткам без зданий (только скалы), у `classic` до фронтальной клетки базы с обходом зданий. `path_ratio = avg_path_len / avg_shortest`. У дальников `ratio < 1` (например 0.86) — норма: они останавливаются за 150 px до края базы и не проходят последний отрезок.
- `buildings_targeted` — число уникальных башен, которые жуки выбрали целью (по `ai_target`/`target`/попаданию), удобно в сценарии `column`; `targeted_labels` — их метки `tower:<id>@(x,y)` через `;`, `attack_cells` — все клетки атаки, выбранные жуками до боя.
- `attack_cell_changes` (031a) — сколько раз жук менял клетку атаки до начала первого боя (сброс в `NO_CELL` при возврате в `WALK` не считается); ожидание — не растёт.
- `goal_switches` — последняя точка пути к базе в `WALK` сменилась больше чем на 1 px (прыжок цели пути между сторонами базы).
- `reversals` — поворот больше 100° между соседними сэмплами 0.25 с дольше 3 px; после смены состояния (`FIGHT→WALK`, `APPROACH→WALK`) направление сравнивается заново, поэтому штатный разворот после боя не считается метанием.
- `stuck` — вне боя и без недавнего удара жук не сдвинулся на 5 px за 2 с; `base_edge_dist_at_hit` для базы смотрится в `hit`-событиях (`edge_d=...`).
- `walk_stops` (039) — жук вне `FIGHT` шёл медленнее 20% своей нормальной скорости дольше 0.5 с; событие `walk_stop` с причиной. `backtracks` — расстояние до базы (по контуру/площадке) выросло больше чем на 1 клетку (32 px) после минимума; событие `backtrack` с `base_d`/`min_d`/`rise`. Считается во всех состояниях: в `--scenario towers_ring` отход к клетке атаки башни в `APPROACH` тоже даёт `backtrack` (причина `approach`/`crowd_push`), для маршрута к базе смотреть `default`/`narrow`.

- `far_base_shots` / `far_shot_assert` — 035: каждый `hit` по базе сверяется с `attack_edge_distance_global / map_scale <= attack_reach()+2`; при превышении счётчик растёт, `far_shot_assert=FAIL` и в лог идёт `push_error`. `far_shots_cancelled` — сколько выстрелов отменила защита 035 (события `far_shot_cancelled`).

Минимальный smoke-тест — `tests/test_bug_sim.gd` (запускает один прогон 0.6 с, проверяет CSV и удаляет тестовые файлы; там же `far_shot` на двух сторонах/зумах/щите).
