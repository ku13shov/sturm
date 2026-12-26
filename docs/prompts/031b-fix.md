# 031b-fix: прогоны симулятора и замер производительности

Агенту: прочитай docs/PROJECT_STATE.md, docs/prompts/031b.md («Готово, когда», «Отчёт»), docs/bug_sim.md. Ответ коротким отчётом.

Код групп, лимит 30, `bug_sim --groups`, тесты (195/195) и проверка по C.java уже сделаны. Осталось:

1. Прогоны из терминала, сиды 1, 2, 3, `--side all --duration 60`:
   - 8 basic: `--mode classic --spawn-interval 0.8`; `--mode original_lite --groups off --spawn-interval 0.8` (до); `--mode original_lite --groups on` (после);
   - 45 basic без башен: те же три варианта;
   - с башнями (`--towers random --tower-count 4`), те же три варианта по 8 basic: для `bugs_damaged_same_time`;
   - `--scenario column --groups on`: `stuck=0`, `path_ratio` 0.77-0.83.
2. Критерии «после»: `stuck=0`, `goal_switches=0`, `reversals` не хуже «до», `max_alive` <= 30, `group_spread_max` <= 3, `first_hit_base` раньше, чем «до».
3. Производительность: `physics_ms` при 30 живых жуках, до и после.
4. Если критерий не выполнен, найти причину и исправить, потом `run_tests res://tests`.
5. Таблицу до→после записать в отчёт и кратко в docs/original/bugs_ai.md («Сделано в 031b»).
6. Обновить PROJECT_STATE.md: «Сейчас», «Последние изменения», убрать устаревшее «Следующее: 031b».

Не трогать: баланс, состав волн, `classic`, `EA()`, правило «лидер в каждой группе» (ждёт решения пользователя).

После шага напомнить про git-коммит.
