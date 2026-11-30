extends Node2D

# Cada camada alimenta uma arma. Errar mantém a camada e custa uma vida.
const ARMAS := {
	"Eletrônico": ["Curto-circuito de teclados", preload("res://Assets/monstros/teclado-antigo.png"), preload("res://Sounds/AtaqueEletronico.mp3")],
	"Plástico": ["Rajada de garrafas PET", preload("res://Assets/monstros/garrafa.png"), preload("res://Sounds/AtaquePlastico.mp3")],
	"Metal": ["Chuva de latas", preload("res://Assets/monstros/lata.png"), preload("res://Sounds/AtaqueMetal.mp3")],
	"Orgânico": ["Avalanche de cascas de banana", preload("res://Assets/monstros/casca-de-banana.png"), preload("res://Sounds/AtaqueOrganico(teste).mp3")],
	"Papel": ["Tornado de jornais", preload("res://Assets/monstros/jornal velho.png"), preload("res://Sounds/AtaquePapel.mp3")],
	"Vidro": ["Tempestade de cacos", preload("res://Assets/monstros/caco-vidro.png"), preload("res://Sounds/AtaqueVidro.mp3")]
}

var camadas := ARMAS.keys()
var vidas := 3
var aguardando := false

func _ready() -> void:
	camadas.shuffle()
	HUD.desbloquear_todos_tipos()
	HUD.set_modo_batalha(true)
	HUD.ativar_hud()
	HUD.tipo_lixo_selecionado.connect(_responder)
	HUD.reiniciar_solicitado.connect(_recomecar)
	var respirar := $Chefe.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	respirar.tween_property($Chefe, "position:y", $Chefe.position.y - 3, 0.8)
	respirar.tween_property($Chefe, "position:y", $Chefe.position.y, 0.8)
	_preparar_turno()

func _preparar_turno() -> void:
	var arma: Array = ARMAS[camadas.back()]
	$Chefe/Residuo.texture = arma[1]
	$Chefe/Residuo.scale = Vector2.ONE * 30.0 / $Chefe/Residuo.texture.get_width()
	$Chefe/Residuo.show()
	$Aviso.text = arma[0]
	$Estado.text = "Lorde Lixus  •  %d/6 camadas     |     Elias  •  %d/3 vidas" % [camadas.size(), vidas]
	HUD.mudar_texto("Intercepte o ataque! Escolha a lixeira correta.")
	aguardando = true

func _responder(tipo: String, _numero: int) -> void:
	if not aguardando:
		return
	aguardando = false
	var correto: bool = tipo == camadas.back()
	var residuo: Sprite2D = $Chefe/Residuo
	var origem := residuo.position
	$Efeito.stream = ARMAS[camadas.back()][2]
	$Efeito.play()
	var voo := create_tween()
	voo.tween_property(residuo, "global_position", $Elias.global_position, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await voo.finished
	residuo.hide()
	residuo.position = origem
	if correto:
		camadas.pop_back()
		$Chefe/Corpo.scale *= 0.95
		$Aviso.text = "Ataque reciclado!"
		HUD.mudar_texto("Lixus perdeu uma camada de lixo!")
	else:
		vidas -= 1
		$Aviso.text = "Elias foi atingido!"
		HUD.mudar_texto("Esse ataque era de %s." % str(camadas.back()).to_lower())
	$Estado.text = "Lorde Lixus  •  %d/6 camadas     |     Elias  •  %d/3 vidas" % [camadas.size(), vidas]
	await get_tree().create_timer(1.1).timeout
	if camadas.is_empty():
		get_tree().change_scene_to_file("res://hud/vitoria.tscn")
	elif vidas == 0:
		HUD.mostrar_tela_derrota()
	else:
		_preparar_turno()

func _recomecar() -> void:
	if vidas == 0:
		HUD.esconder_tela_derrota()
		get_tree().reload_current_scene()
