class_name SkyKingdomTextures
extends RefCounted
## Generator material & ImageTexture prosedural bertema "Kerajaan Entah Berantah di Kayangan":
## Marmer istana awan berurat emas, permadani rumput kayangan, pilar ukiran emas, awan bercahaya,
## peti harta karun kerajaan, dan jembatan kristal melayang.

static var _cache: Dictionary = {}


static func _get_or_build(key: String, builder: Callable) -> StandardMaterial3D:
	if _cache.has(key):
		return _cache[key] as StandardMaterial3D
	var mat: StandardMaterial3D = builder.call()
	_cache[key] = mat
	return mat


static func get_marble_wall(stage_idx: int) -> StandardMaterial3D:
	var key: String = "marble_wall_%d" % stage_idx
	return _get_or_build(key, func() -> StandardMaterial3D:
		var base_a := Color(0.93, 0.94, 0.97, 1.0)
		var base_b := Color(0.84, 0.87, 0.93, 1.0)
		var vein := Color(0.95, 0.80, 0.36, 1.0)
		if stage_idx == 1:
			base_a = Color(0.96, 0.88, 0.84, 1.0)
			base_b = Color(0.86, 0.74, 0.76, 1.0)
			vein = Color(1.0, 0.76, 0.32, 1.0)
		elif stage_idx == 2:
			base_a = Color(0.82, 0.85, 0.96, 1.0)
			base_b = Color(0.66, 0.70, 0.86, 1.0)
			vein = Color(1.0, 0.84, 0.38, 1.0)

		var tex := _gen_marble_brick_tex(128, base_a, base_b, vein)
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.roughness = 0.42
		mat.metallic = 0.14
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3(0.45, 0.45, 0.45)
		return mat
	)


static func get_sky_turf(stage_idx: int) -> StandardMaterial3D:
	var key: String = "sky_turf_%d" % stage_idx
	return _get_or_build(key, func() -> StandardMaterial3D:
		var c1 := Color(0.26, 0.78, 0.56, 1.0)
		var c2 := Color(0.16, 0.64, 0.46, 1.0)
		var sparkle := Color(0.98, 0.92, 0.52, 1.0)
		if stage_idx == 1:
			c1 = Color(0.84, 0.48, 0.64, 1.0)
			c2 = Color(0.66, 0.34, 0.54, 1.0)
			sparkle = Color(1.0, 0.88, 0.54, 1.0)
		elif stage_idx == 2:
			c1 = Color(0.28, 0.52, 0.92, 1.0)
			c2 = Color(0.18, 0.36, 0.74, 1.0)
			sparkle = Color(0.68, 0.96, 1.0, 1.0)

		var tex := _gen_sky_turf_tex(128, c1, c2, sparkle)
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.roughness = 0.62
		mat.metallic = 0.12
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3(0.55, 0.55, 0.55)
		return mat
	)


static func get_gold_ornament() -> StandardMaterial3D:
	return _get_or_build("gold_ornament", func() -> StandardMaterial3D:
		var tex := _gen_gold_filigree_tex(128)
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.roughness = 0.28
		mat.metallic = 0.78
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3(0.65, 0.65, 0.65)
		return mat
	)


static func get_cloud_puff(stage_idx: int) -> StandardMaterial3D:
	var key: String = "cloud_puff_%d" % stage_idx
	return _get_or_build(key, func() -> StandardMaterial3D:
		var c_top := Color(1.0, 1.0, 1.0, 1.0)
		var c_bot := Color(0.84, 0.92, 1.0, 1.0)
		if stage_idx == 1:
			c_top = Color(1.0, 0.94, 0.88, 1.0)
			c_bot = Color(0.96, 0.74, 0.76, 1.0)
		elif stage_idx == 2:
			c_top = Color(0.88, 0.92, 1.0, 1.0)
			c_bot = Color(0.58, 0.66, 0.90, 1.0)

		var tex := _gen_cloud_tex(96, c_top, c_bot)
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.roughness = 0.88
		mat.metallic = 0.0
		mat.emission_enabled = true
		mat.emission = c_top * 0.18
		mat.emission_energy_multiplier = 0.45
		return mat
	)


static func get_pillar_marble() -> StandardMaterial3D:
	return _get_or_build("pillar_marble", func() -> StandardMaterial3D:
		var tex := _gen_pillar_fluted_tex(128)
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.roughness = 0.36
		mat.metallic = 0.18
		return mat
	)


static func get_mystery_crate() -> StandardMaterial3D:
	return _get_or_build("mystery_crate", func() -> StandardMaterial3D:
		var tex := _gen_mystery_crate_tex(128)
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.roughness = 0.30
		mat.metallic = 0.58
		mat.emission_enabled = true
		mat.emission = Color(0.96, 0.74, 0.18, 1.0)
		mat.emission_energy_multiplier = 0.32
		return mat
	)


static func get_moving_bridge() -> StandardMaterial3D:
	return _get_or_build("moving_bridge", func() -> StandardMaterial3D:
		var tex := _gen_crystal_bridge_tex(128)
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.roughness = 0.26
		mat.metallic = 0.52
		mat.emission_enabled = true
		mat.emission = Color(0.32, 0.82, 1.0, 1.0)
		mat.emission_energy_multiplier = 0.35
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3(0.5, 0.5, 0.5)
		return mat
	)


static func get_batik_parang() -> StandardMaterial3D:
	return _get_or_build("batik_parang", func() -> StandardMaterial3D:
		var tex := _gen_batik_parang_tex(128)
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.roughness = 0.72
		mat.metallic = 0.15
		return mat
	)


static func _gen_batik_parang_tex(sz: int) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var crimson := Color(0.62, 0.10, 0.12, 1.0)
	var deep_red := Color(0.42, 0.06, 0.08, 1.0)
	var gold := Color(0.96, 0.78, 0.28, 1.0)
	var cream := Color(0.98, 0.90, 0.64, 1.0)
	for y in range(sz):
		for x in range(sz):
			var diag: float = float(x + y) / 14.0
			var wave: float = sin(diag * PI)
			var col: Color = crimson if wave > 0.0 else deep_red
			# Motif Parang diagonal emas-krem
			var parang: float = absf(sin((float(x) * 0.22 + float(y) * 0.22) + sin(float(x - y) * 0.14) * 1.1))
			if parang > 0.86:
				col = gold
			elif parang > 0.76:
				col = cream
			# Lis bawah kain batik
			if y >= sz - 10 or y < 6:
				col = gold if ((x / 6) % 2 == 0) else deep_red
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


static func _gen_marble_brick_tex(sz: int, c_a: Color, c_b: Color, vein: Color) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var brick_h: int = sz / 4
	var brick_w: int = sz / 2
	for y in range(sz):
		var row: int = y / brick_h
		var offset_x: int = (brick_w / 2) if (row % 2 == 1) else 0
		for x in range(sz):
			var lx: int = (x + offset_x) % brick_w
			var ly: int = y % brick_h
			var wave: float = sin(float(x) * 0.11 + sin(float(y) * 0.09) * 2.2) * 0.5 + 0.5
			var col: Color = c_a.lerp(c_b, wave * 0.65)
			# Urat emas halus khas marmer kayangan
			var vein_v: float = absf(sin(float(x) * 0.08 + float(y) * 0.05 + sin(float(y) * 0.14) * 1.4))
			if vein_v > 0.965:
				col = col.lerp(vein, 0.68)
			# Garis nat bata + lis emas tipis di pinggir blok
			if ly <= 1 or lx <= 1:
				col = vein.lerp(c_b * 0.72, 0.45)
			elif ly == 2 or lx == 2:
				col = col.lightened(0.08)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


static func _gen_sky_turf_tex(sz: int, c1: Color, c2: Color, sparkle: Color) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y in range(sz):
		for x in range(sz):
			var n: float = sin(float(x) * 0.24) * cos(float(y) * 0.24) * 0.5 + 0.5
			var blade: float = sin(float(x) * 0.65 + float(y) * 0.18) * 0.5 + 0.5
			var col: Color = c1.lerp(c2, clampf(n * 0.6 + blade * 0.4, 0.0, 1.0))
			# Pola bordir emas & kilau bintang kayangan
			var h: int = (x * 73 + y * 137 + x * y) % 97
			if h == 0:
				col = sparkle
			elif (x % 32 == 0 or y % 32 == 0) and ((x + y) % 8 < 3):
				col = col.lerp(sparkle, 0.45)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


static func _gen_gold_filigree_tex(sz: int) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var gold_hi := Color(1.0, 0.88, 0.42, 1.0)
	var gold_lo := Color(0.76, 0.54, 0.14, 1.0)
	for y in range(sz):
		for x in range(sz):
			var fx: float = float(x) / float(sz) * TAU
			var fy: float = float(y) / float(sz) * TAU
			var pat: float = sin(fx * 4.0) * sin(fy * 4.0) * 0.5 + 0.5
			var col: Color = gold_lo.lerp(gold_hi, pat)
			if y < 6 or y > sz - 7:
				col = gold_hi
			elif absf(sin(fx * 2.0 + fy * 2.0)) > 0.92:
				col = Color(1.0, 0.96, 0.70, 1.0)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


static func _gen_cloud_tex(sz: int, c_top: Color, c_bot: Color) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y in range(sz):
		var fy: float = float(y) / float(sz)
		for x in range(sz):
			var puff: float = sin(float(x) * 0.16) * cos(float(y) * 0.16) * 0.5 + 0.5
			var col: Color = c_top.lerp(c_bot, clampf(fy * 0.72 + (1.0 - puff) * 0.28, 0.0, 1.0))
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


static func _gen_pillar_fluted_tex(sz: int) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var col_light := Color(0.98, 0.97, 0.94, 1.0)
	var col_shade := Color(0.78, 0.82, 0.90, 1.0)
	var gold := Color(0.96, 0.80, 0.34, 1.0)
	for y in range(sz):
		for x in range(sz):
			var flute: float = sin(float(x) / float(sz) * TAU * 8.0) * 0.5 + 0.5
			var col: Color = col_shade.lerp(col_light, flute)
			if y < 10 or y > sz - 11:
				col = gold
			elif y == 11 or y == sz - 12:
				col = gold.darkened(0.25)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


static func _gen_mystery_crate_tex(sz: int) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var gold := Color(0.98, 0.78, 0.22, 1.0)
	var border := Color(0.78, 0.52, 0.10, 1.0)
	var gem := Color(0.32, 0.92, 1.0, 1.0)
	var ivory := Color(0.99, 0.93, 0.72, 1.0)
	for y in range(sz):
		for x in range(sz):
			var col: Color = gold
			var margin: int = 12
			if x < margin or x >= sz - margin or y < margin or y >= sz - margin:
				col = border
				if (x < 6 or x >= sz - 6) and (y < 6 or y >= sz - 6):
					col = gem
			elif x < margin + 4 or x >= sz - margin - 4 or y < margin + 4 or y >= sz - margin - 4:
				col = ivory
			else:
				var diag: float = sin(float(x + y) * 0.18) * 0.5 + 0.5
				col = gold.lerp(ivory, diag * 0.22)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


static func _gen_crystal_bridge_tex(sz: int) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c_base := Color(0.30, 0.74, 0.96, 1.0)
	var c_glow := Color(0.74, 0.95, 1.0, 1.0)
	var gold := Color(0.98, 0.82, 0.30, 1.0)
	for y in range(sz):
		for x in range(sz):
			var col: Color = c_base
			if y < 10 or y >= sz - 10:
				col = gold
			else:
				var rune: float = absf(sin(float(x) * 0.22) + cos(float(y) * 0.22))
				col = c_base.lerp(c_glow, clampf(rune * 0.45, 0.0, 1.0))
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)
