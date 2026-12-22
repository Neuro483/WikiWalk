# Партитура шумов. Исполняется из foley_claude.py: put — один звук, bed — среда, grains — россыпь мелких.
# Время в секундах фильма, peak и rms в дБ до шины Actions.

# 00:27–00:50. Каменная вошь идёт по мостовой и ест её
grains(28.0, 43.6, "pebbles", 5.5, -30, n=10, dur=.07, pan=(-.25, .35), pitch=(1.2, 1.9), hp=500, rev="street", wet=.12)
for i, t in enumerate(np.arange(44.5, 49.3, .52)):
    put(t, "mill", loud("mill", .5, i % 5), .46, peak=-17 + i * .5, pan=.05, speed=.9, fi=.03, fo=.12, rev="street", wet=.15)
    put(t + .06, "rocks", loud("rocks", .4, i % 7), .38, peak=-20 + i * .5, pan=-.1, speed=.85, fi=.02, fo=.1)
grains(44.7, 49.6, "gravel", 9, -27, n=30, dur=.12, pitch=(.9, 1.6))
put(49.05, "gravel", loud("gravel", 1.6), 1.6, peak=-13, speed=.75, fo=.7, rev="street")
put(49.15, "whoom", 0, 1.6, peak=-14, speed=.8, fo=.8)
# 01:06–01:18. В сосуде то же самое, но сквозь стенку
bed(66.4, 77.9, "mill", -42, fi=1.5, fo=.5, lp=700, speed=.8)
# 01:18–01:27. Берлин: площадь сегодня, Стена тогда
bed(78.2, 87.4, "alexa", -42, fi=.4, fo=.5)
bed(79.4, 87.3, "berlin", -37, at=8, fi=1.6, fo=.8, lp=5200, rev="street", wet=.3)
for i, t in enumerate(np.arange(78.5, 81.2, .37)): put(t, "rocks", loud("rocks", .35, i % 8), .33, peak=-19, pan=-.5 + .2 * i % 1, speed=.9 + .05 * (i % 3), fo=.12, rev="street")
grains(79.7, 82.9, "gravel", 24, -22, n=40, dur=.22, pan=(-.6, .6), pitch=(.55, 1.1), rev="street", wet=.2)
for t, p, s in ((80.35, -.3, .7), (81.15, .3, .62), (81.95, 0, .55)):
    put(t, "clonk", 0, 2.2, peak=-18, pan=p, speed=s, fo=.9, rev="street", wet=.15); put(t, "whoom", 0, 1.8, peak=-19, pan=p, speed=.7, fo=.9)
put(82.16, "holga", hits("holga", 1)[0], .5, peak=-14, pan=.2, rev="street", wet=.15)

# 04:46–04:57. Фотолаборатория
put(286.64, "dip", hits("dip", 1)[0], .25, peak=-15, pan=.35, rev="box", wet=.2)
bed(287.0, 294.6, "drip", -43, fi=1., fo=.4, rev="box", wet=.4, hp=200)
bed(289.9, 294.7, "pages", -36, at=4, fi=.8, fo=.5, speed=1.25, hp=250)
bed(290.8, 294.8, "pages", -34, at=31, fi=.8, fo=.4, speed=1.5, hp=350)
grains(290.2, 294.6, "pages", 12, -25, n=30, dur=.16, pan=(-.8, .8), pitch=(1., 1.7), curve=[0, .35, .7, .9, 1.], hp=300)
put(291.2, "oldbook", loud("oldbook", 1.7), 1.7, peak=-24, pan=-.1, speed=.8, fi=.2, fo=.5)
put(294.70, "switch", 0, .3, peak=-14, pan=.35, rev="box", wet=.2)
put(295.93, "duster", loud("duster", 1.), 1.05, peak=-20, speed=.34, fi=.35, fo=.35, lp=2400, shape=[.1, .5, 1, .8, .1], pan=-.5, pan2=.5)
put(295.95, "pages", loud("pages", 1.), 1., peak=-18, speed=.62, fi=.12, fo=.35, pan=.3, pan2=-.3)
put(296.02, "tear", 0, .9, peak=-15, pan=-.1, fo=.2)

# 05:14–05:22. Волна флажков
bed(314.4, 322.0, "sunny", -43, fi=1., fo=.8)
_far = np.sort(np.concatenate([rng.triangular(4, 24, 50, 170)]))
for d in _far: put(314.8 + .030 * d + .22 * rng.random(), "tack", hits("tack", 1)[0], .10, peak=-17 - d * .32, pan=rng.uniform(-.8, .8), speed=rng.uniform(.8, 1.35), fo=.06, rev="yard", wet=.22)
for d in _far[::2]: put(316.62 + .030 * d + .22 * rng.random(), "tack", hits("tack", 1)[0], .12, peak=-18 - d * .32, pan=rng.uniform(-.8, .8), speed=rng.uniform(.55, .85), fo=.08, rev="yard", wet=.22)
for i in range(70): put(320.05 + .13 * rng.random(), "tack", hits("tack", 1)[0], .11, peak=-19 - 11 * rng.random(), pan=rng.uniform(-.9, .9), speed=rng.uniform(.7, 1.2), fo=.07, rev="yard", wet=.3)
put(320.62, "holga", hits("holga", 1)[0], .5, peak=-13, pan=.35, rev="yard", wet=.2)
put(320.63, "fire", 0, .8, peak=-20, pan=.35, speed=1.5, fo=.5)

# 05:39–05:47. Почтовый парад. Копыта — стук по дереву, как в «Священном Граале»
bed(338.6, 347.3, "breeze", -43, fi=.8, fo=.5)
_near = lambda t, c, w: 1 / (1 + ((t - c) / w) ** 2)
for i, t in enumerate(np.arange(339.9, 346.5, .155)):
    if i % 4 != 3: put(t + .012 * rng.random(), "pole", hits("pole", 3)[i % 3], .16, peak=-33 + 17 * _near(t, 341.3, 1.3), pan=np.interp(t, [340, 341.3, 346.5], [.7, .2, -.2]), speed=[1.55, 1.75, 1.4][i % 3], fo=.09, rev="yard", wet=.25)
put(340.3, "spokes", loud("spokes", 5.), 5.6, peak=-31, speed=.6, lp=2600, fi=.8, fo=1.6, pan=.6, pan2=-.2)
put(342.2, "car", loud("car", 4.4), 4.4, peak=-15, speed=.72, lp=3200, fi=1.2, fo=1.5, shape=[.1, .5, 1, .55, .2, .1], pan=.8, pan2=-.1)
put(342.9, "steam", loud("steam", 3.2), 3.2, peak=-24, speed=1.35, fi=.8, fo=1.2, pan=.6, pan2=0)
for t in (343.35, 344.15): grains(t, t + .75, "dog", 16, -24, n=12, dur=.06, pan=(-.5, -.35), pitch=(.9, 1.3), rev="yard", wet=.15)   # когти упряжки
put(343.75, "bell15", hits("bell15", 1)[0], .5, peak=-24, pan=-.5, speed=2.6, fo=.3, rev="yard"); put(343.95, "bell15", hits("bell15", 1)[0], .7, peak=-25, pan=-.5, speed=2.6, fo=.4, rev="yard")
put(344.75, "duster", 2, 2.7, peak=-20, speed=.22, lp=1900, fi=.9, fo=1.2, shape=[.05, .25, .8, 1, .5, .25, .1], pan=.75, pan2=-.65, rev="yard", wet=.3)
put(345.2, "whoom", 0, 1.8, peak=-23, speed=.6, fo=.9, pan=.2)
put(345.9, "slime", loud("slime", 1.1), 1.1, peak=-27, pan=0, speed=.8, fi=.1, fo=.3)

# 06:01–06:23. Голубятня, жилец и обмен на мосту
bed(361.0, 371.5, "garden", -43, fi=.8, fo=.4)
for t, p in ((362.55, -.1), (366.05, .1), (378.9, -.3), (381.4, 0)): put(t, "dove", loud("dove", 1.9), 1.9, peak=-25, pan=p, fi=.15, fo=.5, rev="yard", wet=.12)
put(366.72, "squeak", loud("squeak", 1.25), 1.25, peak=-20, pan=.35, speed=1.15, fi=.05, fo=.25, rev="yard", wet=.12)
put(367.98, "knock", hits("knock", 1)[0], .22, peak=-19, pan=.35, speed=.85, rev="yard", wet=.12)
put(369.66, "switch", 0, .3, peak=-18, pan=.3)
put(370.0, "duster", 6, 1.7, peak=-22, speed=.4, lp=1500, fi=.9, fo=.25, shape=[0, .2, .6, 1, .5])
bed(371.62, 377.05, "night", -39, at=9, fi=.9, fo=.15, lp=4200)
bed(371.62, 377.05, "steam", -44, at=8, fi=1., fo=.2, lp=460, speed=2.3, rev="bridge", wet=.4)   # двухтактный «Трабант» на холостых
_k, _w = hits("clock", 8, gap=.5), hits("knock", 4, gap=.12)
for i, t in enumerate(np.concatenate([np.arange(371.9, 374.9, .29), np.arange(375.8, 376.9, .24)])):   # оттуда
    v = np.interp(t, [371.9, 374.9, 376.9], [-33, -23, -15]); put(t, "clock", _k[i % 8], .16, peak=v, pan=-.25, speed=.9 + .08 * (i % 3), fo=.10, rev="bridge", wet=.4); put(t, "knock", _w[i % 4], .18, peak=v - 3, pan=-.25, speed=.8, lp=420, fo=.1, rev="bridge", wet=.3)
for i, t in enumerate(np.concatenate([np.arange(372.0, 374.9, .33), np.arange(375.8, 377., .33)])):   # туда
    v = np.interp(t, [372., 372.9, 374.9, 377.], [-21, -17, -22, -32]); put(t, "clock", _k[(i * 3 + 1) % 8], .16, peak=v, pan=.4, speed=.78 + .07 * (i % 3), fo=.10, rev="bridge", wet=.4); put(t, "knock", _w[(i + 1) % 4], .18, peak=v - 2, pan=.4, speed=.7, lp=380, fo=.1, rev="bridge", wet=.3)
for t, r, p in ((373.55, 0, .6), (374.35, 1, -.1), (375.02, 2, -.55)): put(t, "geese", hits("geese", 3, gap=1.2, hp=700, lead=.05)[r], .42, peak=-18, pan=p, fi=.02, fo=.16, hp=650, rev="bridge", wet=.4)
put(378.75, "squeak", loud("squeak", .7), .7, peak=-24, pan=.2, speed=1.4, fo=.2)
put(379.22, "knock", hits("knock", 1)[0], .2, peak=-21, pan=.2, speed=.9)

# 10:35–10:59. Сеанс для соседей
put(639.92, "dip", hits("dip", 1)[0], .2, peak=-18, pan=.1, rev="hall", wet=.35)
_b = hits("bones", 16, gap=.3)
for i, t in enumerate(np.arange(640.1, 645.3, .367)):
    for k in range(3): put(t + .035 * k * rng.random(), "bones", _b[rng.integers(16)], .12, peak=-22 - 5 * k, pan=rng.uniform(-.6, .6), speed=rng.uniform(.9, 1.6), fo=.07, rev="hall", wet=.3)
for i, t in enumerate((636.2, 638.1, 648.3, 650.2)): put(t, "bones", _b[i], .25, peak=-28, pan=[-.5, .5, .4, -.5][i], rev="hall", wet=.35)
for k in range(5): put(652.06 + .07 * k, "bones", _b[(k * 3) % 16], .10, peak=-21 + k, pan=-.35, speed=1.3, rev="hall", wet=.2)
put(652.42, "duster", 12.4, .78, peak=-17, pan=-.35, hp=1500, shape=[0, .75, 1, .9, .8, .35, 0], fi=.02, fo=.1, rev="hall", wet=.25)   # «ш-ш-ш»
bed(652.9, 659.4, "restaurant", -45, at=10, fi=.6, fo=.05, lp=3000, rev="hall", wet=.4)
put(655.06, "glass", hits("glass", 1)[0], 1.2, peak=-20, pan=-.5, fo=.7, rev="hall", wet=.35)
put(656.05, "gulp", 0, .6, peak=-24, pan=-.5)
put(656.45, "wine", loud("wine", 1.3), 1.3, peak=-27, pan=-.5, fi=.1, fo=.5)

# 11:21–11:52. Коридор подполья
bed(681.6, 712.8, "drip", -45, fi=1.2, fo=.6, hp=180, rev="tunnel", wet=.6)
_l = [loud("laundry", .5, i) for i in range(9)]
for i, t in enumerate(np.arange(691.95, 704.2, .43)):
    a = np.interp(t, [691.9, 693, 697.2, 698.4, 702.2, 702.8, 703.6, 704.3], [.3, 1, 1, .5, .5, 1, 1, .2]); put(t, "laundry", _l[i % 9], .5, rms=-40 + 20 * np.log10(a), pan=-.35 + .25 * np.sin(i), speed=rng.uniform(.9, 1.35), fi=.09, fo=.2, hp=180, rev="tunnel", wet=.35)
put(701.78, "fire", 0, .8, peak=-20, pan=.05, speed=1.35, fo=.65, shape=[1, .5, .25, .1, 0], rev="tunnel", wet=.16)
put(701.76, "firework", hits("firework", 1)[0], .6, peak=-17, pan=.05, speed=.9, lp=2600, fo=.4, rev="tunnel", wet=.22)
for t in (703.58, 704.02): put(t, "bell2", 3.2, .34, peak=-20, pan=.45, speed=1.5, fi=.004, fo=.10, hp=500, rev="tunnel", wet=.35)
put(704.42, "switch", 0, .3, peak=-17, pan=-.5, rev="tunnel", wet=.3)
for i, t in enumerate(np.concatenate([np.arange(704.50, 705.05, .20), np.arange(705.76, 707.0, .26)])): put(t, "clock", _k[(i * 3) % 8], .10, peak=-27, pan=np.interp(t, [704.5, 707], [.1, -.8]), speed=1.25, lp=3000, fo=.06, rev="tunnel", wet=.5)
put(706.33, "oldbook", loud("oldbook", 1.2, 1), 1.2, peak=-20, pan=.25, speed=.85, fi=.1, fo=.35, rev="tunnel", wet=.25)
for i, t in enumerate(np.arange(707.95, 711.9, .889)): put(t, "pole", hits("pole", 3)[i % 3], .3, peak=-22, pan=np.interp(t, [708, 711.9], [.45, .1]), speed=.8, fo=.15, rev="tunnel", wet=.35)

# 12:08–12:15. Имена на лестнице Пантеона
for i, t in enumerate((728.50, 729.28, 730.30, 731.24, 732.20, 733.40, 734.54)): put(t, "dip", hits("dip", 2)[i % 2], .22, peak=-21, pan=[-.5, -.4, -.4, -.4, -.35, -.2, -.5][i], speed=.9 + .03 * i, rev="dome", wet=.5)
put(734.75, "pole", hits("pole", 1)[0], .3, peak=-24, pan=-.5, rev="dome", wet=.6)

# 12:35–13:49. За матовым стеклом работают, по коридору ходят
bed(755.6, 761.0, "sawing", -38, fi=.4, fo=.6, lp=1500, speed=.8)
for i, t in enumerate(np.arange(804.6, 812.2, .56)): put(t, "knock", _w[i % 4], .2, peak=-24, pan=np.interp(t, [804.6, 812.2], [-.8, .7]), lp=900, speed=.8)
for i, t in enumerate(np.arange(817.1, 819.3, .55)): put(t, "pole", hits("pole", 3)[i % 3], .22, peak=-20, pan=.2, speed=1.1, rev="box")
put(833.75, "chair", loud("chair", 1.4), 1.4, peak=-21, pan=0, fi=.05, fo=.3)

# 14:08–14:48. Крыши: Париж внизу, все часы показывают 20:05 и бьют разом
bed(848.4, 862.5, "breeze", -43, fi=1., fo=.8, hp=120)
for i, (t, n, s, p) in enumerate(((860.60, "bell15", 1., -.4), (860.66, "bell4", 1., .5), (860.72, "gong", 1.1, 0), (860.78, "bell4", .8, -.7), (860.92, "bell15", 1.5, .7), (861.0, "bell5", 1.3, .2))):
    put(t, n, hits(n, 1)[0], 2.4, peak=-18 - i, pan=p, speed=s, fi=.002, fo=1.4, rev="yard", wet=.3)
bed(860.0, 862.5, "clock", -40, fi=.5, fo=.5)

# 15:54–16:26. Двор
bed(953.95, 973.4, "night", -43, at=9, fi=.4, fo=1.2)
for i, t in enumerate(np.arange(953.96, 956.35, .105)): put(t, "laundry", _l[i % 9], .12, peak=np.interp(t, [953.9, 954.3, 956.3], [-15, -17, -27]), pan=np.interp(t, [953.9, 956.3], [.3, -.6]), speed=1.9, fi=.02, fo=.06, hp=200)
put(957.0, "dove", loud("dove", 1.9), 1.9, peak=-29, pan=-.5, fo=.6, rev="yard")
for i, t in enumerate((959.82, 960.70, 961.90, 962.56, 963.46, 964.14)): put(t, "drip", hits("drip", 9, gap=.5, hp=900)[i], .35, peak=-19, pan=rng.uniform(-.25, .25), speed=[1., 1.15, .9, 1.25, 1.05, .85][i], hp=150, rev="yard", wet=.35)
put(965.42, "holga", hits("holga", 1)[0], .5, peak=-13, pan=0, rev="yard", wet=.25)
put(965.43, "fire", 0, .8, peak=-21, speed=1.5, fo=.5)
for i, t in enumerate(np.arange(966.95, 973.6, .52)): put(t, "mill", loud("mill", .5, i % 5), .44, peak=-24 if t < 970.6 else -29, pan=.15, speed=1.1, fi=.03, fo=.12)
put(972.20, "door", 3.4, 1.9, peak=-19, pan=-.5, fi=.1, fo=.5, rev="yard", wet=.3)
bed(973.3, 986.7, "track", -37, at=1, fi=.5, fo=.6)
bed(973.4, 987.2, "garden", -45, fi=1.5, fo=1.)
# 16:27–17:04. Пруд
bed(987.0, 1011.5, "tide", -45, fi=1.5, fo=2.5, lp=2600)
bed(987.0, 1009.0, "garden", -45, at=8, fi=1.5, fo=2.5)

# 06:52–07:01. Окна аптеки: щелчок диапроектора и глоток воздуха каждого места. На Луне тихо
for i, t in enumerate((412.55, 413.95, 415.25, 416.45, 417.70, 418.95, 420.65)): put(t - .03, "dip", hits("dip", 2)[i % 2], .22, peak=-17, pan=-.1, speed=.8, rev="box", wet=.25)
bed(412.66, 413.93, "aligre", -39, at=20, fi=.12, fo=.05, rev="street", wet=.3)
put(413.0, "dove", loud("dove", .8), .8, peak=-24, pan=-.2, speed=1.1, fi=.05, fo=.2)
bed(414.06, 415.23, "aligre", -40, at=70, fi=.12, fo=.05, lp=4000)
bed(415.36, 416.43, "alexa", -37, at=12, fi=.12, fo=.05)
bed(416.56, 417.68, "tide", -34, at=6, fi=.12, fo=.05)
bed(417.81, 418.93, "saintgervais", -35, at=9, fi=.12, fo=.04)
# 07:26–07:32. Аптека едет как вагон
bed(446.6, 452.0, "train", -34, at=6, fi=1.2, fo=.7, lp=3800)
_road = lambda u: 26. * (u * u * .5 / 1.3 if u < 1.3 else u - .65)
_n = 1
for u in np.arange(0, 5.5, .002):
    if _road(u) >= 12.5 * _n:
        _n += 1
        for d, g in ((0, 0), (.16 * 12.5 / 26., -4)): put(446.35 + u + d, "clonk", hits("clonk", 1)[0], .22, peak=-19 + g, pan=.05, speed=.62, lp=1500, fo=.12, rev="box", wet=.3)
for i, t in enumerate((447.4, 448.6, 449.8, 451.0)): put(t, "glasses", hits("glasses", 6)[i], .35, peak=-29, pan=.6 - .3 * i, speed=1.4, fo=.2)

# 14:55–15:44. Машинки: сначала одна, потом зал
_t = {k: hits(k, 40, gap=.05) for k in ("typehunt", "typemid", "typefast")}
def typist(t0, t1, who, peak, pan, speed, wet=.35):
    L = len(src(who)) / SR; a = float(rng.uniform(0, max(.1, L - (t1 - t0) * speed - .2))) if L > (t1 - t0) * speed + .3 else 0.
    bed(t0, t1, who, peak - 17, at=a if L - a > 6 else 0., fi=.05, fo=.5, pan=pan, speed=speed, hp=160, rev="hall", wet=wet)
for i, t in enumerate((902.72, 908.12, 911.62, 913.10, 921.22)):
    put(t - .02, "switch", 0, .3, peak=-19, pan=[.5, .6, -.5, .3, .5][i], rev="hall", wet=.4)
    typist(t + .35, min(t + 4.6, 930.), ("typehunt", "typemid", "typefast")[i % 3], -24, [.5, .6, -.5, .3, .5][i], [1., .94, 1.05, .9, 1.1][i])
for i in range(16):
    t = 922.4 + 8.4 * (1 - (1 - i / 16) ** .55); typist(t, 941.5 + rng.uniform(-1.5, 2.2), ("typemid", "typefast", "typehunt")[i % 3], -30 - .25 * i, rng.uniform(-.9, .9), rng.uniform(.84, 1.18), wet=.45)
for i in range(46): put(922.4 + 8.6 * (1 - (1 - i / 46) ** .5), "switch", 0, .22, peak=-26 - rng.uniform(0, 7), pan=rng.uniform(-.9, .9), speed=rng.uniform(.8, 1.3), rev="hall", wet=.45)
grains(926.5, 943.5, "pages", 5, -29, n=30, dur=.2, pan=(-.5, .5), pitch=(.9, 1.5), hp=300, rev="hall", wet=.3)
