
extends Area2D

@export var mensagem_noticia: String = "Moradores organizaram uma partida de vôlei na praça, incentivando o lazer e a convivência comunitária. (+1 sinal)"

var player_perto: Node2D = null
var ja_interagiu: bool = false
var label_noticia: Label = null
var tween_brilho: Tween = null
var tween_flutuacao: Tween = null


func _ready() -> void:
	# Cria o texto da notícia
	label_noticia = Label.new()
	label_noticia.text = mensagem_noticia
	label_noticia.add_theme_font_size_override("font_size", 8)
	label_noticia.add_theme_color_override("font_color", Color.WHITE)
	label_noticia.add_theme_color_override("font_outline_color", Color.BLACK)
	label_noticia.add_theme_constant_override("outline_size", 2)
	label_noticia.z_index = 20
	label_noticia.top_level = true
	add_child(label_noticia)

	label_noticia.position = global_position + $Sprite2D.position + Vector2(-20, 16)
	label_noticia.visible = false

	# Animação de flutuação
	var y_inicial: float = $Sprite2D.position.y

	tween_flutuacao = create_tween().set_loops()
	tween_flutuacao.tween_property(
		$Sprite2D, "position:y", y_inicial - 4.0, 0.8
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tween_flutuacao.tween_property(
		$Sprite2D, "position:y", y_inicial, 0.8
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Conecta as áreas de detecção
	if has_node("AreaBrilho"):
		$AreaBrilho.body_entered.connect(_on_area_brilho_body_entered)
		$AreaBrilho.body_exited.connect(_on_area_brilho_body_exited)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _input(event: InputEvent) -> void:
	if player_perto != null and not ja_interagiu:
		if event.is_action_pressed("interagir"):
			if event is InputEventKey and event.echo:
				return

			interagir()


func ativar_brilho(ativo: bool) -> void:
	if is_instance_valid(tween_brilho):
		tween_brilho.kill()

	if ativo:
		tween_brilho = create_tween().set_loops()
		tween_brilho.tween_property(
			$Sprite2D, "modulate", Color(1.6, 1.5, 1.1, 1.0), 0.45
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

		tween_brilho.tween_property(
			$Sprite2D, "modulate", Color.WHITE, 0.45
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		$Sprite2D.modulate = Color.WHITE


func interagir() -> void:
	ja_interagiu = true
	ativar_brilho(false)

	if is_instance_valid(tween_flutuacao):
		tween_flutuacao.kill()

	label_noticia.position = global_position + $Sprite2D.position + Vector2(-20, 16)
	label_noticia.visible = true

	# Toca o som de interação
	if is_instance_valid(player_perto) and player_perto.has_node("AudioInteracao"):
		player_perto.get_node("AudioInteracao").play()

	# Esconde todos os sprites
	for filho in get_children():
		if filho is Sprite2D:
			filho.visible = false

	# Adiciona 1 sinal
	GameManager.alterar_sinal(13)

	await get_tree().create_timer(6.0).timeout
	queue_free()


func _on_area_brilho_body_entered(body: Node2D) -> void:
	if (body.name == "Player" or body is CharacterBody2D) and not ja_interagiu:
		ativar_brilho(true)


func _on_area_brilho_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		ativar_brilho(false)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		player_perto = body
		if not has_node("AreaBrilho") and not ja_interagiu:
			ativar_brilho(true)


func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		player_perto = null
		if not has_node("AreaBrilho"):
			ativar_brilho(false)
