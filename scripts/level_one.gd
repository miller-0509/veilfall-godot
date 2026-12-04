class_name LevelOne
extends RefCounted

## Sector 01. Positions are world-space centres, except SPIKES whose y is the ground line.

const WIDTH := 3840.0
const HEIGHT := 540.0
const SPAWN := Vector2(100, 400)
const PORTAL := Vector2(3730, 380)

## [x, y, w, h, accent]
const PLATFORMS := [
	[430, 490, 860, 44, "cyan"],
	[1310, 490, 620, 44, "cyan"],
	[2060, 490, 560, 44, "cyan"],
	[2740, 490, 480, 44, "cyan"],
	[3490, 490, 700, 44, "cyan"],
	[940, 392, 150, 22, "magenta"],
	[1180, 372, 170, 22, "cyan"],
	[1690, 410, 150, 22, "purple"],
	[1900, 348, 150, 22, "cyan"],
	[2110, 286, 150, 22, "magenta"],
	[2960, 380, 150, 22, "cyan"],
	[3330, 356, 190, 22, "purple"],
]

## [x, y, w, h, toX, duration in seconds]
const MOVERS := [
	[2420, 404, 150, 22, 2620, 2.6],
]

## [x, y]
const SHARDS := [
	[700, 410], [940, 330], [1140, 410], [1270, 410], [1480, 410],
	[1690, 345], [1900, 285], [2110, 225], [2240, 420], [2510, 330],
	[2740, 410], [2930, 410], [3330, 295], [3450, 410],
]

## [x, y, w]
const SPIKES := [
	[1150, 468, 110],
	[1960, 468, 130],
	[2650, 468, 130],
	[3260, 468, 100],
]

## [x, y, minX, maxX, speed, phase]
const ENEMIES := [
	[760, 424, 590, 930, 54, 0.0],
	[1480, 422, 1330, 1780, 68, 1.4],
	[2200, 300, 2030, 2360, 46, 2.2],
	[3040, 422, 2880, 3220, 72, 0.7],
	[3450, 296, 3330, 3590, 52, 3.1],
]
