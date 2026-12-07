class_name PuzzleAssetLibrary
extends RefCounted
## Central categorized sprite library mapping puzzle object types and states to hand-crafted 2D PNG illustrations.

const BASE := "res://assets/puzzles/"

const STATIC_MAP := {
	"alarm_clock": "household/alarm_clock.png",
	"bell": "household/bell.png",
	"candle": "household/candle.png",
	"clock_face": "household/clock_face.png",
	"cup": "household/cup.png",
	"mirror": "household/mirror.png",
	"mug": "household/mug.png",
	"napkin": "household/napkin.png",
	"pillow": "household/pillow.png",
	"puzzle_box": "household/puzzle_box.png",
	"safe": "household/safe.png",
	"salt_jar": "household/salt_jar.png",
	"tarp": "household/tarp.png",
	"tea_bag": "household/tea_bag.png",
	"glass_dome": "household/glass_dome.png",
	"sponge": "household/sponge.png",
	"bone": "food_drinks/bone.png",
	"cheese": "food_drinks/cheese.png",
	"crumbs": "food_drinks/crumbs.png",
	"ice_cube": "food_drinks/ice_cube.png",
	"ice_pack": "food_drinks/ice_pack.png",
	"mint": "food_drinks/mint.png",
	"tuna_can": "food_drinks/tuna_can.png",
	"compass": "tools/compass.png",
	"crank": "tools/crank.png",
	"fan": "tools/fan.png",
	"gear": "tools/gear.png",
	"green_brush": "tools/green_brush.png",
	"hammer": "tools/hammer.png",
	"magnet": "tools/magnet.png",
	"mallet": "tools/mallet.png",
	"pipe": "tools/pipe.png",
	"plunger": "tools/plunger.png",
	"red_valve": "tools/red_valve.png",
	"rope_coil": "tools/rope_coil.png",
	"rubber_grip": "tools/rubber_grip.png",
	"scissors": "tools/scissors.png",
	"shears": "tools/shears.png",
	"stove_burner": "tools/stove_burner.png",
	"string": "tools/string.png",
	"toolbox": "tools/toolbox.png",
	"valve": "tools/valve.png",
	"water_bucket": "tools/water_bucket.png",
	"watering_can": "tools/watering_can.png",
	"wood_plank": "tools/wood_plank.png",
	"wrench": "tools/wrench.png",
	"book": "stationery/book.png",
	"bookmark": "stationery/bookmark.png",
	"diary": "stationery/diary.png",
	"feather": "stationery/feather.png",
	"lens": "stationery/lens.png",
	"map_clue": "stationery/map_clue.png",
	"paint_tube": "stationery/paint_tube.png",
	"palette": "stationery/palette.png",
	"receipt_note": "stationery/receipt_note.png",
	"bear": "animals/bear.png",
	"cactus": "animals/cactus.png",
	"daisy": "animals/daisy.png",
	"elephant": "animals/elephant.png",
	"firefly": "animals/firefly.png",
	"gnome": "animals/gnome.png",
	"hornet": "animals/hornet.png",
	"ladybug": "animals/ladybug.png",
	"mouse": "animals/mouse.png",
	"oak_leaf": "animals/oak_leaf.png",
	"shell": "animals/shell.png",
	"tidepool": "animals/tidepool.png",
	"leo_traveler": "characters/leo_traveler.png",
	"storm_cloud": "nature/storm_cloud.png",
	"sun_bright": "nature/sun_bright.png",
	"buoy": "furniture/buoy.png",
	"cabinet_door": "furniture/cabinet_door.png",
	"dark_panel": "furniture/dark_panel.png",
	"lighthouse": "furniture/lighthouse.png",
	"mattress": "furniture/mattress.png",
	"painting": "furniture/painting.png",
	"pedestal": "furniture/pedestal.png",
	"velvet_cushion": "furniture/velvet_cushion.png",
	"windmill": "furniture/windmill.png",
	"arrow_sign": "toys/arrow_sign.png",
	"coin": "toys/coin.png",
	"domino": "toys/domino.png",
	"marble": "toys/marble.png",
	"pacifier": "toys/pacifier.png",
	"plane": "toys/plane.png",
	"rattle": "toys/rattle.png",
	"robot": "toys/robot.png",
	"rocket": "toys/rocket.png",
	"rubiks_cube": "toys/rubiks_cube.png",
	"ship": "toys/ship.png",
	"tile": "toys/tile.png",
	"train": "toys/train.png",
	"xylophone_key": "toys/xylophone_key.png",
	"asteroid": "science/asteroid.png",
	"astrolabe_ring": "science/astrolabe_ring.png",
	"battery": "science/battery.png",
	"black_hole": "science/black_hole.png",
	"divider": "science/divider.png",
	"dumbbell": "tools/dumbbell.png",
	"flask": "science/flask.png",
	"fuse": "science/fuse.png",
	"globe": "science/globe.png",
	"globe_stand": "science/globe_stand.png",
	"magnifier": "science/magnifier.png",
	"meteor": "science/meteor.png",
	"resistor": "science/resistor.png",
	"rock": "science/rock.png",
	"uv_lamp": "science/uv_lamp.png",
	"bolt_btn": "accessories/bolt_btn.png",
	"dial": "accessories/dial.png",
	"gem_dial": "accessories/gem_dial.png",
	"ruby_gem": "accessories/ruby_gem.png",
	"seal_plate": "accessories/seal_plate.png",
	"snooze_btn": "accessories/snooze_btn.png",
}

const TINTABLE_TYPES := [
	"book", "lens", "bulb", "tile", "xylophone_key",
	"pipe", "gear", "pattern_tile", "star_node", "flask",
]

static var _cache: Dictionary = {}


static func get_asset_path(data: PuzzleObjectData, state: String, lens_revealed: bool, active_lit: bool) -> String:
	if data == null:
		return ""
	var vt := data.visual_type
	match vt:
		"milk_glass":
			return BASE + ("household/milk_glass_warm.png" if state == "warm" else "household/milk_glass.png")
		"kettle":
			return BASE + ("household/kettle_heated.png" if state == "heated" else "household/kettle.png")
		"teacup":
			if state == "tea":
				return BASE + "household/teacup_tea.png"
			if state == "mint_tea":
				return BASE + "household/teacup_mint_tea.png"
			return BASE + "household/teacup.png"
		"spoon":
			var is_wood := data.object_id.contains("wood") or data.display_name.to_lower().contains("wood")
			return BASE + ("household/wooden_spoon.png" if is_wood else "household/spoon.png")
		"clock_hand":
			var is_hour := data.object_id.contains("hour") or data.stage_size.y < 250.0
			return BASE + ("household/clock_hand_hour.png" if is_hour else "household/clock_hand_min.png")
		"key":
			var is_silver := data.object_id.contains("silver") or data.display_name.to_lower().contains("silver")
			return BASE + ("tools/key_silver.png" if is_silver else "tools/key.png")
		"burner_knob":
			return BASE + ("tools/burner_knob_on.png" if active_lit else "tools/burner_knob.png")
		"ice_block":
			return BASE + ("food_drinks/ice_block_melted.png" if state == "melted" else "food_drinks/ice_block.png")
		"frog_sketch":
			return BASE + ("stationery/frog_sketch_green.png" if state == "green" else "stationery/frog_sketch.png")
		"paint_tube":
			var oid := data.object_id.to_lower()
			if oid.contains("blue"):
				return BASE + "stationery/paint_tube_blue.png"
			if oid.contains("yellow"):
				return BASE + "stationery/paint_tube_yellow.png"
			if oid.contains("red"):
				return BASE + "stationery/paint_tube_red.png"
			if oid.contains("white"):
				return BASE + "stationery/paint_tube_white.png"
			return BASE + "stationery/paint_tube.png"
		"canvas":
			return BASE + ("stationery/canvas_purple.png" if state == "purple" else "stationery/canvas.png")
		"bug_twig":
			return BASE + ("animals/bug_twig_revealed.png" if lens_revealed else "animals/bug_twig.png")
		"sprout":
			return BASE + ("animals/sprout_bloomed.png" if state == "bloomed" else "animals/sprout.png")
		"puddle":
			return BASE + ("animals/puddle_bridged.png" if state == "bridged" else "animals/puddle.png")
		"lantern":
			return BASE + ("furniture/lantern_lit.png" if active_lit else "furniture/lantern.png")
		"pattern_tile":
			match data.custom_label:
				"Triangle":
					return BASE + "toys/pattern_triangle.png"
				"Crescent":
					return BASE + "toys/pattern_crescent.png"
				"Circle":
					return BASE + "toys/pattern_circle.png"
				_:
					return BASE + "toys/pattern_square.png"
		"bulb":
			return BASE + ("science/bulb_lit.png" if active_lit else "science/bulb.png")
		"led":
			return BASE + ("science/led_lit.png" if active_lit else "science/led.png")
		"power_switch":
			return BASE + ("science/power_switch_on.png" if active_lit else "science/power_switch.png")
		"switch":
			return BASE + ("science/switch_on.png" if active_lit else "science/switch.png")
		"beaker":
			if state == "salty":
				return BASE + "science/beaker_salty.png"
			if state == "stirred":
				return BASE + "science/beaker_stirred.png"
			return BASE + "science/beaker.png"
		"crystal":
			return BASE + ("science/crystal_lit.png" if active_lit else "science/crystal.png")
		"emitter":
			return BASE + ("science/emitter_lit.png" if active_lit else "science/emitter.png")
		"star_node":
			return BASE + ("science/star_node_lit.png" if active_lit else "science/star_node.png")
		"lamp_tile":
			return BASE + ("accessories/lamp_tile_lit.png" if state == "on" or active_lit else "accessories/lamp_tile.png")
		"open_btn":
			return BASE + ("accessories/open_btn_lit.png" if active_lit else "accessories/open_btn.png")
		"apple":
			return BASE + ("food_drinks/apple_green.png" if state == "green" else "food_drinks/apple.png")
		"soup_pot":
			return BASE + ("household/soup_pot_cool.png" if state == "cool" else "household/soup_pot_hot.png")
		"owl":
			return BASE + ("animals/owl_awake.png" if state == "awake" else "animals/owl_sleep.png")
		"pickle_jar":
			return BASE + ("food_drinks/pickle_jar_open.png" if state == "open" else "food_drinks/pickle_jar.png")
		"birthday_cake":
			return BASE + ("food_drinks/cake_out.png" if state == "out" else "food_drinks/cake_lit.png")
		"campfire":
			return BASE + ("furniture/campfire_lit.png" if state == "lit" or active_lit else "furniture/campfire_unlit.png")
		"balloon":
			return BASE + ("toys/balloon_popped.png" if state == "popped" else "toys/balloon.png")
		"flashlight":
			return BASE + ("tools/flashlight_on.png" if state == "on" or active_lit else "tools/flashlight.png")
		"sink":
			return BASE + ("furniture/sink_dry.png" if state == "dry" else "furniture/sink_flood.png")
		"baby":
			return BASE + ("characters/baby_happy.png" if state == "happy" else "characters/baby_crying.png")
		"kitty":
			return BASE + ("animals/kitty_happy.png" if state == "happy" else "animals/kitty_scared.png")
		"study_door":
			return BASE + ("furniture/door_open.png" if state == "open" else "furniture/door_locked.png")
		"dog":
			return BASE + ("animals/dog_happy.png" if state == "happy" else "animals/dog_guard.png")
		"desk_lamp":
			return BASE + ("furniture/desk_lamp_on.png" if state == "on" or active_lit else "furniture/desk_lamp.png")
		"trophy_vault":
			return BASE + ("furniture/trophy_vault_open.png" if state == "open" else "furniture/trophy_vault.png")
		_:
			if STATIC_MAP.has(vt):
				return BASE + str(STATIC_MAP[vt])
			return ""


static func get_texture(data: PuzzleObjectData, state: String, lens_revealed: bool, active_lit: bool) -> Texture2D:
	var path := get_asset_path(data, state, lens_revealed, active_lit)
	if path.is_empty():
		return null
	if _cache.has(path):
		return _cache[path] as Texture2D
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		_cache[path] = tex
		return tex
	return null


static func get_draw_modulation(data: PuzzleObjectData, active_lit: bool) -> Color:
	if data == null:
		return Color.WHITE
	if data.visual_type == "bulb":
		if active_lit:
			return data.color_tint.lightened(0.22)
		return data.color_tint.lerp(Color(0.84, 0.87, 0.92), 0.48)
	if data.visual_type in TINTABLE_TYPES:
		return data.color_tint
	return Color.WHITE
