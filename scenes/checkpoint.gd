
extends Area2D

@export_file("*.tscn") var proxima_fase: String = "res://cenas/ZONA_2.tscn"
@export var velocidade_texto: float = 22.0

@onready var tilemap: TileMapLayer = $TileMapLayer

var jogador_perto: bool = false
var player_ref: Node2D = null
var balao_atual = null
var tween_brilho: Tween = null
var transicao_iniciada: bool = false


func _ready() -> void:
	iniciar_brilho()

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)


# Efeito de piscar em vermelho
func iniciar_brilho() -> void:
	if tilemap == null:
		return

	tween_brilho = create_tween().set_loops()

	tween_brilho.tween_property(
		tilemap,
		"modulate",
		Color(1.0, 0.25, 0.25, 1.0),
		0.5
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tween_brilho.tween_property(
		tilemap,
		"modulate",
		Color.WHITE,
		0.5
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# Jogador entrou na área
func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		jogador_perto = true
		player_ref = body
		mostrar_balao()


# Jogador saiu da área
func _on_body_exited(body: Node2D) -> void:
	if body == player_ref:
		jogador_perto = false
		player_ref = null

		if is_instance_valid(balao_atual):
			balao_atual.queue_free()

		balao_atual = null


# Mostrar balão de interação
func mostrar_balao() -> void:
	if is_instance_valid(balao_atual):
		return

	balao_atual = SpeechBalloon.new()
	balao_atual.style = "speech"
	balao_atual.max_width = 110.0
	balao_atual.font_size = 5
	balao_atual.chars_per_second = velocidade_texto
	balao_atual.z_index = 90

	get_parent().add_child(balao_atual)

	balao_atual.global_position = global_position + Vector2(0, -25)
	balao_atual.say("Pressione 'E' para ir até a próxima fase.")


# Detectar ação de interação e carregar próxima fase
func _input(event: InputEvent) -> void:
	if not jogador_perto or transicao_iniciada:
		return

	if event.is_action_pressed("interagir"):
		if event is InputEventKey and event.echo:
			return

		print("INTERAÇÃO RECONHECIDA!")
		print("Próxima fase: ", proxima_fase)

		transicao_iniciada = true
		get_viewport().set_input_as_handled()

		if is_instance_valid(balao_atual):
			balao_atual.queue_free()

		if tween_brilho != null:
			tween_brilho.kill()

		var erro = get_tree().change_scene_to_file(proxima_fase)

		if erro != OK:
			print("ERRO AO CARREGAR A FASE: ", erro)
			transicao_iniciada = false
