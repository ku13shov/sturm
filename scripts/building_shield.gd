class_name BuildingShield
extends RefCounted
## Щит здания (действие «Щит», docs/prompts/019.md).
## Ставится вручную за 1000 $: монтаж GameBalance.SHIELD_MOUNT_SEC, затем поглощает урон до ёмкости щита
## (50/100/200 по уровню исследования «Щитовое прикрытие»). Работает только при живой
## энергостанции; заряд сохраняется без питания. После паузы без атак (5 с) восстанавливается
## 5 очков/с. Исчерпанный щит снимается (нужен новый монтаж). Излишек урона уходит в ХП здания.

const COST: int = 1000
## Пауза без атак перед началом восстановления (решение пользователя; в оригинале паузы нет).
const RECHARGE_DELAY: float = 5.0
## Скорость восстановления из оригинала: +1 каждые 2 тика (~100 мс) = 5/с.
const RECHARGE_RATE: float = 5.0
const HIT_FLASH_TIME: float = 0.25
const CAPACITIES: Array[float] = [0.0, 50.0, 100.0, 200.0]

## Уровень установленного щита: 0 — нет, 1..3 — по уровню исследования.
var level: int = 0
var capacity: float = 0.0
var points: float = 0.0
var recharge_delay: float = 0.0
var hit_flash: float = 0.0
## >= 0 — идёт монтаж, значение — прошедшие секунды; -1 — монтажа нет.
var mount_elapsed: float = -1.0
var mount_duration: float = GameBalance.SHIELD_MOUNT_SEC
## Разовые события для HUD: сбрасывает вызывающий (слайс) после показа.
var mounted_now: bool = false
var broken_now: bool = false

func is_installed() -> bool:
	return level > 0 and capacity > 0.0

func is_mounting() -> bool:
	return mount_elapsed >= 0.0

func mount_progress() -> float:
	if not is_mounting():
		return 0.0
	return clampf(mount_elapsed / maxf(mount_duration, 0.01), 0.0, 1.0)

func start_mount(duration: float = GameBalance.SHIELD_MOUNT_SEC) -> bool:
	if is_installed() or is_mounting() or capacity > 0.0:
		return false
	mount_duration = maxf(duration, 0.01)
	mount_elapsed = 0.0
	return true

func cancel_mount() -> void:
	mount_elapsed = -1.0

func install(new_level: int) -> void:
	level = clampi(new_level, 1, CAPACITIES.size() - 1)
	capacity = CAPACITIES[level]
	points = capacity
	recharge_delay = 0.0
	mount_elapsed = -1.0

## Исследование повысило уровень: установленный щит сразу получает новую ёмкость и полный заряд.
func set_research_level(research_level: int) -> void:
	if not is_installed():
		return
	var target: int = clampi(research_level, 0, CAPACITIES.size() - 1)
	if target <= level:
		return
	install(target)

func tick(delta: float, powered: bool, research_level: int) -> void:
	mounted_now = false
	if hit_flash > 0.0:
		hit_flash = maxf(hit_flash - delta, 0.0)
	if is_mounting():
		mount_elapsed += delta
		if mount_elapsed >= mount_duration:
			if research_level > 0:
				install(research_level)
				mounted_now = true
			else:
				mount_elapsed = -1.0
		return
	if not is_installed() or not powered:
		return
	var remaining: float = delta
	if recharge_delay > 0.0:
		var wait: float = minf(recharge_delay, remaining)
		recharge_delay -= wait
		remaining -= wait
	if recharge_delay <= 0.0 and remaining > 0.0 and points < capacity:
		points = minf(points + RECHARGE_RATE * remaining, capacity)

## Поглощает часть урона; возвращает излишек, который уходит в ХП здания.
## Без питания, без установленного щита и при нулевом заряде возвращает урон целиком.
func absorb(amount: float, powered: bool) -> float:
	if amount <= 0.0:
		return 0.0
	if not is_installed() or not powered or points <= 0.0:
		return amount
	var absorbed: float = minf(points, amount)
	points -= absorbed
	recharge_delay = RECHARGE_DELAY
	hit_flash = HIT_FLASH_TIME
	if points <= 0.001:
		level = 0
		capacity = 0.0
		points = 0.0
		recharge_delay = 0.0
		broken_now = true
	return maxf(amount - absorbed, 0.0)
