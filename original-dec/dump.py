import struct

with open("a", "rb") as f:
    def read_u16(): return struct.unpack(">H", f.read(2))[0]
    def read_i32(): return struct.unpack(">i", f.read(4))[0]
    def skip_jagged_short():
        n = read_u16()
        for _ in range(n):
            m = read_u16()
            f.read(m * 2)
    def read_2d_int():
        r, c = read_u16(), read_u16()
        return [[read_i32() for _ in range(c)] for _ in range(r)]
    def skip_2d_short():
        r, c = read_u16(), read_u16()
        f.read(r * c * 2)
    def read_3d_int():
        x, y, z = read_u16(), read_u16(), read_u16()
        res = []
        for _ in range(x):
            rows = read_u16()
            res.append([[read_i32() for _ in range(z)] for _ in range(rows)])
        return res

    skip_jagged_short() # qa
    aD = read_2d_int()  # sprites
    skip_2d_short()     # bD
    mA = read_2d_int()  # BUILDINGS
    nA = read_2d_int()  # RESEARCH
    oA = read_2d_int()  # ABILITIES
    pA = read_3d_int()  # tiles
    qA = read_3d_int()  # tech tree
    rA = read_2d_int()  # BUGS

names = {
    1: "Центральная база", 2: "Огневая башня", 3: "Лазерная башня", 4: "Штурмовое орудие",
    5: "Солдаты", 6: "Плазменная башня", 7: "Башня Теслы", 8: "Минное поле",
    9: "Маяк", 10: "Энергостанция", 11: "Радарная вышка", 12: "Сателлит",
    13: "Центр коммуникации", 14: "Станция исследования", 15: "Бункер/Доп"
}

print("## ЗДАНИЯ (mA)")
print("| ID | Название | Ур | Цена (база) | Прямая постройка | ХП | Защита (О) | Урон Пули | Урон Энерг | Урон Огонь | Радиус (Р) | Перезарядка (мс) |")
print("|---|---|---|---|---|---|---|---|---|---|---|---|")
acc = {}
for row in mA:
    bid, lvl = row[0], row[1] + 1
    cost = row[13]
    acc[bid] = cost if lvl == 1 else acc.get(bid, 0) + (3 * cost // 4)
    rng = row[14] & 0xFFFF
    print(f"| {bid} | {names.get(bid, bid)} | {lvl} | {cost} | {acc[bid]} | {row[4]} | {row[5]} | {row[6]} | {row[7]} | {row[8]} | {rng} | {row[15]} |")

print("\n## ИССЛЕДОВАНИЯ (nA)")
print("| Ветка | Ур | Цена | Время (мс) | +Щит | +Защита | +Урон | +Радиус |")
print("|---|---|---|---|---|---|---|---|")
for r in nA:
    print(f"| {r[0]} | {r[1]+1} | {r[9]} | {r[8]} | {r[4]} | {r[5]} | {r[6]} | {r[7]} |")

print("\n## ЖУКИ (rA)")
print("| ID | Скорость | ХП | Награда | Резист Пули% | Резист Энерг% | Резист Огонь% | Урон ближ | Урон дальн | Перезарядка |")
print("|---|---|---|---|---|---|---|---|---|---|")
for idx, r in enumerate(rA):
    print(f"| {idx} | {r[0]} | {r[4]} | {r[10]} | {r[5]} | {r[6]} | {r[7]} | {r[8]} | {r[9]} | {r[13]} |")
