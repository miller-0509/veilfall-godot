class_name Palette
extends RefCounted

static var VOID := Color("07040a")
static var TWILIGHT := Color("180a14")
static var STONE := Color("161118")
static var STONE_DARK := Color("0d090f")
static var STONE_EDGE := Color("3b2f3a")
static var IRON := Color("1e171d")
static var BONE := Color("eadfc8")
static var BONE_DIM := Color("b6a588")
static var GOLD := Color("c9a25a")
static var GOLD_BRIGHT := Color("e8c987")
static var BLOOD := Color("8c1f30")
static var BLOOD_BRIGHT := Color("c23548")
static var EMBER := Color("d77a3f")
static var ASH := Color("6e6268")
static var INK := Color("0e070a")
static var UI_VOID := Color("060409")
static var SHADOW := Color("030203")


static func accent(name: String) -> Color:
	match name:
		"blood", "magenta":
			return BLOOD_BRIGHT
		"ember", "purple":
			return EMBER
		"ash":
			return ASH
		_:
			return GOLD
