extends Area2D

@export var falas: Array[Dictionary] = [
	{"quem": 2, "texto": "José: Oi Gracinha, você sabia que o prefeito cancelou a reforma da praça porque vai usar o dinheiro para melhorar o calçamento da rua dele mesmo?"},
	{"quem": 0, "texto": "Jornalista Gracinha: Como o senhor soube disso?"},
	{"quem": 2, "texto": "José: Ah, recebi num grupo de WhatsApp, está todo mundo falando... Quem mandou foi o Cosme!"}
]
@export var velocidade_texto: float = 22.0
@export var pausa_entre_falas: float = 2.0
@export var repetir_ao_voltar: bool = false

@export_multiline var texto_opcao_1: String = "Só posso colocar isso no jornal se for confirmado. Vou procurar o prefeito para ter certeza."
@export_multiline var texto_opcao_2: String = "Ah, muito bem, que informação quente! Vai ser um sucesso na edição de hoje..."
@export_multiline var fala_cotinha_opcao_1: String = "Dona Cotinha: Acho que vi o prefeito almoçando na pizzaria."

@export var offset_balao_npc: Vector2 = Vector2(10, -8)
@export var offset_balao_player: Vector2 = Vector2(0, -28)

@onready var npc1: AnimatedSprite2D = $NPC1 # Dona Cotinha
@onready var npc2: AnimatedSprite2D = $NPC2 # José

var conversando: bool = false
var ja_tocou: bool = false
var balao_atual = null
var player_atual: Node2D = null
var popup_layer = null


func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		if conversando:
			return
		if ja_tocou and not repetir_ao_voltar:
			return
		player_atual = body
		iniciar_conversa()


func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		conversando = false
		if is_instance_valid(balao_atual):
			balao_atual.queue_free()
		_fechar_popup()


func iniciar_conversa() -> void:
	conversando = true
	ja_tocou = true

	for linha in falas:
		if not conversando:
			break

		var quem: int = int(linha.get("quem", 1))
		var falante: Node2D = _obter_falante(quem)
		var offset: Vector2 = offset_balao_player if quem == 0 else offset_balao_npc

		await _mostrar_balao(falante, linha.get("texto", ""), offset)
		if not conversando:
			break

	if conversando:
		_abrir_popup_escolha()


func _obter_falante(quem: int) -> Node2D:
	if quem == 0 and is_instance_valid(player_atual):
		return player_atual
	if quem == 1:
		return npc1
	return npc2


func _mostrar_balao(falante: Node2D, texto: String, offset: Vector2) -> void:
	if is_instance_valid(balao_atual):
		balao_atual.queue_free()
		balao_atual = null

	if not is_instance_valid(falante):
		return

	balao_atual = SpeechBalloon.new()
	balao_atual.style = "speech"
	balao_atual.max_width = 140.0
	balao_atual.font_size = 5
	balao_atual.chars_per_second = velocidade_texto
	balao_atual.z_index = 90
	get_parent().add_child(balao_atual)
	balao_atual.global_position = falante.global_position + offset
	balao_atual.say(texto)

	await balao_atual.finished_typing
	if not conversando:
		return
	await get_tree().create_timer(pausa_entre_falas).timeout

	if is_instance_valid(balao_atual):
		balao_atual.queue_free()
		balao_atual = null


func _abrir_popup_escolha() -> void:
	_fechar_popup()

	var tela := get_viewport().get_visible_rect().size
	var escala := tela.y / 180.0  # ajusta tudo à resolução do jogo

	# CanvasLayer fica fixo na tela, sem seguir a câmera
	var layer := CanvasLayer.new()
	layer.layer = 100

	var centro := CenterContainer.new()
	layer.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var estilo_painel := StyleBoxFlat.new()
	estilo_painel.bg_color = Color(0.96, 0.94, 0.88)
	estilo_painel.set_corner_radius_all(int(5 * escala))
	estilo_painel.set_content_margin_all(6 * escala)

	var painel := PanelContainer.new()
	painel.custom_minimum_size.x = tela.x * 0.85
	painel.add_theme_stylebox_override("panel", estilo_painel)
	centro.add_child(painel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", int(4 * escala))
	painel.add_child(vbox)

	var titulo := Label.new()
	titulo.text = "O que a Jornalista Gracinha faz?"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titulo.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	titulo.add_theme_font_size_override("font_size", int(9 * escala))
	vbox.add_child(titulo)

	var estilo_btn := StyleBoxFlat.new()
	estilo_btn.bg_color = Color(0.24, 0.24, 0.27)
	estilo_btn.set_corner_radius_all(int(3 * escala))
	estilo_btn.set_content_margin_all(5 * escala)

	var estilo_hover := estilo_btn.duplicate()
	estilo_hover.bg_color = Color(0.35, 0.35, 0.40)

	var opcoes := [
		[texto_opcao_1, _escolher_opcao_1],
		[texto_opcao_2, _escolher_opcao_2]
	]

	for opcao in opcoes:
		var btn := Button.new()
		btn.text = opcao[0]
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.add_theme_font_size_override("font_size", int(8 * escala))
		btn.add_theme_color_override("font_color", Color.WHITE)
		btn.add_theme_stylebox_override("normal", estilo_btn)
		btn.add_theme_stylebox_override("hover", estilo_hover)
		btn.add_theme_stylebox_override("pressed", estilo_hover)
		btn.pressed.connect(opcao[1])
		vbox.add_child(btn)

	popup_layer = layer
	get_tree().current_scene.add_child(layer)


func _fechar_popup() -> void:
	if is_instance_valid(popup_layer):
		popup_layer.queue_free()
		popup_layer = null


func _escolher_opcao_1() -> void:
	get_tree().root.set_meta("vai_verificar",true)
	_fechar_popup()
	_alterar_sinal(int(1))

	if is_instance_valid(npc1):
		await _mostrar_balao(npc1, fala_cotinha_opcao_1, offset_balao_npc)
	conversando = false


func _escolher_opcao_2() -> void:
	get_tree().root.set_meta("vai_verificar",false)
	_fechar_popup()
	_alterar_sinal(int(-1))
	conversando = false


func _alterar_sinal(delta: int) -> void:
	# Valor mínimo de cada traço (0 a 7), igual ao get_tracos_conexao()
	var limites := [0, 12, 25, 37, 50, 62, 75, 87]

	var atual: int = GameManager.get_tracos_conexao()
	var novo := clampi(atual + delta, 0, 7)

	if novo != atual:
		GameManager.alterar_sinal(limites[novo] - GameManager.sinal_credibilidade)

	# Atualiza o desenho do sinal em cima do player
	if is_instance_valid(player_atual):
		var sinal_wifi := player_atual.get_node_or_null("SinalWifi") as AnimatedSprite2D
		if sinal_wifi:
			sinal_wifi.frame = novo
