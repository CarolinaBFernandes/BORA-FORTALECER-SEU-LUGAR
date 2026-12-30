
extends Area2D

@export_file("*.tscn") var proxima_fase: String = "res://cenas/ZONA_2.tscn"
@export var velocidade_texto: float = 22.0

@onready var tilemap: TileMapLayer = $TileMapLayer

var jogador_perto: bool = false
var player_ref: Node2D = null
var balao_atual = null
var tween_brilho: Tween = null
var transicao_iniciada: bool = false
var texto_terminou: bool = false
var geracao_balao: int = 0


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
		texto_terminou = false

		geracao_balao += 1

		if is_instance_valid(balao_atual):
			balao_atual.queue_free()

		balao_atual = null


# Mostrar balão de interação
func mostrar_balao() -> void:
	if is_instance_valid(balao_atual):
		return

	texto_terminou = false
	geracao_balao += 1

	var minha_geracao := geracao_balao

	var mensagem := "Pressione 'E' para ir até a próxima fase."

	balao_atual = SpeechBalloon.new()
	balao_atual.style = "speech"
	balao_atual.max_width = 110.0
	balao_atual.font_size = 5
	balao_atual.chars_per_second = velocidade_texto
	balao_atual.z_index = 90

	get_parent().add_child(balao_atual)

	balao_atual.global_position = global_position + Vector2(0, -25)
	balao_atual.say(mensagem)

	# Espera o texto terminar de ser digitado
	var duracao_digitacao: float = float(mensagem.length()) / maxf(velocidade_texto, 1.0)

	await get_tree().create_timer(duracao_digitacao).timeout

	if minha_geracao == geracao_balao and jogador_perto:
		texto_terminou = true
		print("Texto do checkpoint terminou. Interação liberada!")


# Detectar ação de interação
func _input(event: InputEvent) -> void:
	if not jogador_perto:
		return

	if transicao_iniciada:
		return

	# Impede interação enquanto o texto está sendo digitado
	if not texto_terminou:
		return

	if not event.is_action_pressed("interagir"):
		return

	if event is InputEventKey and event.echo:
		return

	print("INTERAÇÃO RECONHECIDA!")
	print("Próxima fase: ", proxima_fase)

	transicao_iniciada = true
	get_viewport().set_input_as_handled()

	if is_instance_valid(balao_atual):
		balao_atual.queue_free()

	balao_atual = null

	if tween_brilho != null:
		tween_brilho.kill()
		tween_brilho = null

	# Adia a troca de cena para depois do evento de interação
	call_deferred("_trocar_de_fase")


# Carregar próxima fase
func _trocar_de_fase() -> void:
	if not ResourceLoader.exists(proxima_fase):
		print("ERRO: A próxima fase não foi encontrada: ", proxima_fase)
		transicao_iniciada = false
		iniciar_brilho()
		return

	var erro := get_tree().change_scene_to_file(proxima_fase)

	if erro != OK:
		print("ERRO AO CARREGAR A FASE: ", erro)
		transicao_iniciada = false
		iniciar_brilho()
	else:
		print("FASE CARREGADA COM SUCESSO!")
