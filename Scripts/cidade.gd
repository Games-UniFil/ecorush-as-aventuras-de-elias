extends Node2D

# Centros dos enquadramentos no TileMap.
const LOCAIS := {
	"Eletrônico": Vector2i(175, 1), "Plástico": Vector2i(105, 32),
	"Metal": Vector2i(223, 44), "Orgânico": Vector2i(140, 39),
	"Papel": Vector2i(188, 43), "Vidro": Vector2i(150, 43)
}
# Distribuição local em pixels. Os resíduos acompanham margens e fachadas.
const POSICOES := {
	"Eletrônico": [Vector2(72, 5), Vector2(85, 13), Vector2(-80, 73)],
	"Plástico": [Vector2(-60, -81), Vector2(20, -37), Vector2(-25, 4), Vector2(66, 39), Vector2(42, 96)],
	"Metal": [Vector2(-48, -20), Vector2(-28, -15), Vector2(-38, 1), Vector2(4, -9)],
	"Orgânico": [Vector2(-19, -12), Vector2(-6, 2), Vector2(18, -8)],
	"Papel": [Vector2(-58, 10), Vector2(-26, 2), Vector2(17, 16), Vector2(66, 4)],
	"Vidro": [Vector2(-22, -5), Vector2(-7, 0), Vector2(10, -2), Vector2(4, 11)]
}
const RESULTADOS := {
	"Eletrônico": "Os postes da rua voltaram a acender.",
	"Plástico": "O rio está livre de garrafas e sacolas.",
	"Metal": "A sucata foi retirada da lateral do prédio.",
	"Orgânico": "Sem restos de comida, os ratos foram embora.",
	"Papel": "O vento já não espalha jornais pela rua.",
	"Vidro": "A passagem está livre de cacos de vidro."
}
const RESIDUOS := {
	"Eletrônico": preload("res://Assets/cidade/cabo.png"),
	"Plástico": preload("res://Assets/cidade/garrafa.png"),
	"Metal": preload("res://Assets/cidade/sucata.png"),
	"Orgânico": preload("res://Assets/cidade/restos.png"),
	"Papel": preload("res://Assets/cidade/jornal.png"),
	"Vidro": preload("res://Assets/cidade/cacos.png")
}
@onready var mapa: TileMap = $"../LevelRush/TileMap"
var sujeira := {}
var postes: Array[Polygon2D] = []
var restaurados := {}


func _ready() -> void:
	z_index = 1
	for tipo: String in LOCAIS:
		var trecho := Node2D.new()
		add_child(trecho)
		trecho.global_position = _centro(tipo)
		sujeira[tipo] = trecho
		for i: int in POSICOES[tipo].size():
			var lixo := Sprite2D.new()
			lixo.texture = RESIDUOS[tipo]
			if tipo == "Plástico" and i % 2 == 0:
				lixo.texture = preload("res://Assets/cidade/sacola.png")
			lixo.position = POSICOES[tipo][i]
			if tipo == "Plástico":
				# A ponte ocupa camadas acima da água.
				var celula := mapa.local_to_map(mapa.to_local(trecho.to_global(lixo.position)))
				var tile := mapa.get_cell_tile_data(0, celula)
				if tile == null or tile.terrain != 4 or mapa.get_cell_source_id(1, celula) != -1 or mapa.get_cell_source_id(2, celula) != -1:
					lixo.free()
					continue
			trecho.add_child(lixo)
			var tamanho := 22.0 + i % 3 * 4.0
			if tipo == "Vidro":
				tamanho = 11.0 + i * 2
			lixo.scale = Vector2.ONE * tamanho / maxf(lixo.texture.get_width(), lixo.texture.get_height())
			lixo.rotation = (i % 3 - 1) * 0.38
			if tipo in ["Papel", "Plástico"]:
				var deslocamento := Vector2(10, 3) if tipo == "Papel" else Vector2(2, 2)
				var anim := lixo.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
				anim.tween_property(lixo, "position", lixo.position + deslocamento, 1.3 + i * 0.1)
				anim.tween_property(lixo, "position", lixo.position, 1.3 + i * 0.1)
		if tipo == "Orgânico":
			for i in 3:
				_criar_rato(trecho, Vector2(i * 57 - 74, i * 8 - 15), i)
		if tipo == "Eletrônico":
			# Bases na grama em lados opostos da via que leva à torre.
			_criar_poste(trecho.position + Vector2(79, -12), Vector2.LEFT)
			_criar_poste(trecho.position + Vector2(-83, 64), Vector2.RIGHT)


func _centro(tipo: String) -> Vector2:
	return mapa.to_global(mapa.map_to_local(LOCAIS[tipo]))


func _forma(pai: Node2D, pontos: PackedVector2Array, cor: Color) -> Polygon2D:
	var forma := Polygon2D.new()
	forma.polygon = pontos
	forma.color = cor
	pai.add_child(forma)
	return forma


func _criar_poste(base: Vector2, direcao_da_rua: Vector2) -> void:
	var poste := Node2D.new()
	add_child(poste)
	poste.position = base
	poste.scale = Vector2(1.35 * direcao_da_rua.x, 1.65)
	_forma(poste, [Vector2(-3,0),Vector2(3,0),Vector2(3,-40),Vector2(13,-40),Vector2(13,-44),Vector2(-3,-44)], Color("#494656"))
	var lampada := _forma(poste, [Vector2(6,-40),Vector2(20,-40),Vector2(17,-34),Vector2(8,-34)], Color("#72777a"))
	postes.append(lampada)


func _criar_rato(trecho: Node2D, inicio: Vector2, indice: int) -> void:
	var rato := Node2D.new()
	trecho.add_child(rato)
	rato.position = inicio
	var cauda := Line2D.new()
	cauda.points = [Vector2(-6,0),Vector2(-11,2),Vector2(-16,-1),Vector2(-19,0)]
	cauda.width = 1.7
	cauda.default_color = Color("#c48784")
	rato.add_child(cauda)
	_forma(rato, [Vector2(-8,0),Vector2(-6,-5),Vector2(-1,-7),Vector2(3,-6),Vector2(4,-9),Vector2(7,-8),Vector2(7,-5),Vector2(13,-1),Vector2(8,1),Vector2(-5,2)], Color("#514656"))
	_forma(rato, [Vector2(7,-5),Vector2(9,-5),Vector2(9,-3),Vector2(7,-3)], Color.WHITE)
	var corrida := rato.create_tween().set_loops()
	corrida.tween_property(rato, "position:x", inicio.x + 36, 0.7 + indice * 0.15)
	corrida.tween_interval(0.45)
	corrida.tween_property(rato, "scale:x", -1.0, 0.01)
	corrida.tween_property(rato, "position:x", inicio.x, 0.8)
	corrida.tween_property(rato, "scale:x", 1.0, 0.01)
	corrida.tween_interval(0.35)


func mostrar_limpeza(tipo: String) -> void:
	if restaurados.has(tipo) or not sujeira.has(tipo):
		return
	restaurados[tipo] = true
	var anterior := get_viewport().get_camera_2d()
	var camera := Camera2D.new()
	add_child(camera)
	camera.global_position = _centro(tipo)
	camera.zoom = Vector2.ONE * 2.4
	camera.make_current()
	await get_tree().create_timer(1.25).timeout

	var trecho: Node2D = sujeira[tipo]
	var limpeza := trecho.create_tween()
	limpeza.tween_property(trecho, "modulate:a", 0.0, 0.55)
	await limpeza.finished
	trecho.queue_free()
	sujeira.erase(tipo)
	if tipo == "Eletrônico":
		for lampada in postes:
			lampada.color = Color("#ffdf82")
			_forma(lampada, [Vector2(7,-35),Vector2(18,-35),Vector2(36,0),Vector2(-9,0)], Color(1,0.87,0.48,0.22))
	var camada := CanvasLayer.new()
	add_child(camada)
	var legenda := Label.new()
	camada.add_child(legenda)
	legenda.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	legenda.offset_top = -90
	legenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	legenda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legenda.add_theme_font_size_override("font_size", 24)
	legenda.add_theme_constant_override("outline_size", 7)
	legenda.text = RESULTADOS[tipo]
	await get_tree().create_timer(3.5).timeout
	if is_instance_valid(anterior):
		anterior.make_current()
	camera.queue_free()
	camada.queue_free()
