--!strict
local GiftConfigs = {}

GiftConfigs.Minutes = {5, 10, 20, 30, 45, 60}

GiftConfigs.Days = {
	{{Dirhams = 500}, {Dirhams = 1000}, {Boost = 10}, {Dirhams = 2500}, {Dirhams = 4000}, {Dirhams = 6000}},
	{{Dirhams = 600}, {Boost = 5}, {Dirhams = 1500}, {Dirhams = 2500}, {Boost = 15}, {Dirhams = 7000}},
	{{Dirhams = 500}, {Dirhams = 1200}, {Dirhams = 2000}, {Boost = 10}, {Dirhams = 4500}, {Dirhams = 6500}},
	{{Boost = 5}, {Dirhams = 1000}, {Dirhams = 2000}, {Dirhams = 3000}, {Boost = 20}, {Dirhams = 6000}},
	{{Dirhams = 700}, {Dirhams = 1300}, {Boost = 10}, {Dirhams = 3000}, {Dirhams = 4000}, {Boost = 30}},
	{{Dirhams = 800}, {Boost = 10}, {Dirhams = 2000}, {Dirhams = 3500}, {Dirhams = 5000}, {Dirhams = 8000}},
	{{Dirhams = 1000}, {Dirhams = 1500}, {Boost = 15}, {Dirhams = 3500}, {Boost = 20}, {Dirhams = 10000}}
}

GiftConfigs.SyncEvery = 15

return GiftConfigs
