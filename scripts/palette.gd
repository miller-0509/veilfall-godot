class_name Palette
extends RefCounted

static var VOID := Color("05010d")
static var CYAN := Color("21f3ff")
static var MAGENTA := Color("ff2bd6")
static var PURPLE := Color("8a3bff")
static var RED := Color("ff3b5c")
static var BONE := Color("eadfc8")
static var BONE_DIM := Color("b6a588")
static var GOLD := Color("c9a25a")
static var GOLD_BRIGHT := Color("e8c987")
static var BLOOD := Color("8c1f30")
static var BLOOD_BRIGHT := Color("c23548")
static var EMBER := Color("d77a3f")
static var INK := Color("0e070a")
static var UI_VOID := Color("060409")
static var SHADOW := Color("030203")


static func accent(name: String) -> Color:
	match name:
		"magenta":
			return MAGENTA
		"purple":
			return PURPLE
		_:
			return CYAN
