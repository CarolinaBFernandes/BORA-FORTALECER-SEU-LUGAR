
extends Area2D

@export var dona_lurdinha: Node2D
@export var cosme_npc: Node2D
@export var cosme_spawn: Marker2D
@export var velocidade_texto: float = 22.0
@export var tempo_leitura: float = 2.8
@export var ganho_credibilidade_correto: int = 13
@export var perda_credibilidade_errado: int = 13
@export var offset_cabeca_player: float = -24.0

@export_multiline var fala_lurdinha: String = "Um pingado pra repórter! Olha, quem está ali no canto é o Padre Anselmo, comendo pão de queijo."
@export_multiline var fala_padre: String = "Ah, a nossa jornalista! Que bom te ver. Vamos ter quermesse no sábado, viu? O dinheiro das barraquinhas vai para o telhado da creche."
@export_multiline var resposta_correta_padre: String = "Sábado, das quatro às dez, no pátio da igreja. Vai ter canjica da Dona Lurdinha e o quadrilhão das crianças!"
@export_multiline var resposta_correta_jornalista: String = "E a informação veio de quem organiza. Fonte primária, notícia de primeira!"
@export_multiline var resposta_correta_lurdinha: String = "E com canjica garantida!"
@export_multiline var fala_cosme_boato: String = "Vai ter show de banda famosa na quermesse!"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var colisao: CollisionShape2D = $CollisionShape2D

var jogador_perto: bool = false
var player_ref: Node2D = null
var em_conversa: bool = false
var ja_interagiu: bool = false
var balao_atual = null
var tween_brilho: Tween = null
var painel_escolha: CanvasLayer = null


func _ready() -> void:
	_garantir_idle(sprite)

	if dona_lurdinha != null:
		_garantir_idle(dona_lurdinha.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D)

	iniciar_brilho()

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)


func _garantir_idle(anim: AnimatedSprite2D) -> void:
	if anim != null and anim.sprite_frames != null and anim.sprite_frames.has_animation("idle"):
		anim.play("idle")


func iniciar_brilho() -> void:
	if sprite == null:
		return

	tween_brilho = create_tween().set_loops()
	tween_brilho.tween_property(sprite, "modulate", Color(1.35, 1.3, 1.1, 1.0), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween_brilho.tween_property(sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func parar_brilho() -> void:
	if tween_brilho != null:
		tween_brilho.kill()
		tween_brilho = null

	if sprite != null:
		sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)


func _input(event: InputEvent) -> void:
	# Impede iniciar a conversa novamente depois da primeira interação.
	if not jogador_perto or em_conversa or ja_interagiu:
		return

	if not event.is_action_pressed("interagir"):
		return

	if event is InputEventKey and event.echo:
		return

	# Bloqueia novas interações imediatamente.
	ja_interagiu = true
	parar_brilho()
	_iniciar_sequencia()


func _iniciar_sequencia() -> void:
	em_conversa = true

	var alvo_lurdinha: Node2D = dona_lurdinha if is_instance_valid(dona_lurdinha) else self

	await _falar_em(alvo_lurdinha, fala_lurdinha, -50.0, -150.0)
	if not jogador_perto:
		_encerrar_conversa()
		return

	await _falar_em(self, fala_padre, -18.0, 0.0)
	if not jogador_perto:
		_encerrar_conversa()
		return

	var escolheu_correto: bool = await _mostrar_escolhas()
	if not jogador_perto:
		_encerrar_conversa()
		return

	if escolheu_correto:
		_aplicar_ganho_credibilidade()

		await _falar_em(self, resposta_correta_padre, -18.0, 0.0)

		if is_instance_valid(player_ref):
			var offset_y_player: float = _calcular_offset_cabeca_player(player_ref)
			await _falar_em(player_ref, resposta_correta_jornalista, offset_y_player, 0.0)

		await _falar_em(alvo_lurdinha, resposta_correta_lurdinha, -50.0, -150.0)

	else:
		_aplicar_perda_credibilidade()

		var gm := get_node_or_null("/root/GameManager")
		if gm != null and "boato_quermesse_pendente" in gm:
			gm.boato_quermesse_pendente = true

		if is_instance_valid(cosme_npc):
			if cosme_spawn != null:
				cosme_npc.global_position = cosme_spawn.global_position

			cosme_npc.visible = true

			if is_instance_valid(player_ref) and cosme_npc.has_method("andar_ate"):
				await cosme_npc.andar_ate(player_ref.global_position.x, 50.0)

			if jogador_perto:
				await _falar_em(cosme_npc, fala_cosme_boato, -45.0, 10.0)

		else:
			var fallback: Node2D = player_ref if is_instance_valid(player_ref) else self
			var offset_y_fallback: float = _calcular_offset_cabeca_player(fallback) if fallback == player_ref else -10.0
			await _falar_em(fallback, fala_cosme_boato, offset_y_fallback, 0.0)

	_encerrar_conversa()


func _calcular_offset_cabeca_player(alvo: Node2D) -> float:
	var shape_node := alvo.get_node_or_null("CollisionShape2D") as CollisionShape2D

	if shape_node != null and shape_node.shape != null:
		if shape_node.shape is RectangleShape2D:
			var rect := shape_node.shape as RectangleShape2D
			return (shape_node.position.y - rect.size.y * 0.5) - 10.0

		if shape_node.shape is CapsuleShape2D:
			var cap := shape_node.shape as CapsuleShape2D
			return (shape_node.position.y - cap.height * 0.5) - 10.0

	var anim := alvo.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D

	if anim != null and anim.sprite_frames != null:
		var anim_nome: String = anim.animation if anim.animation != &"" else &"idle"

		if anim.sprite_frames.has_animation(anim_nome) and anim.sprite_frames.get_frame_count(anim_nome) > 0:
			var tex := anim.sprite_frames.get_frame_texture(anim_nome, 0)

			if tex != null:
				var altura: float = tex.get_height() * absf(anim.scale.y)
				return (anim.position.y - altura * 0.5) - 8.0

	return offset_cabeca_player


func _falar_em(alvo: Node2D, texto: String, offset_y: float, offset_x: float = 0.0) -> void:
	if is_instance_valid(balao_atual):
		balao_atual.queue_free()
		balao_atual = null

	if not is_instance_valid(alvo):
		return

	balao_atual = SpeechBalloon.new()
	balao_atual.style = "speech"

	if "palette" in balao_atual:
		balao_atual.palette = "light"

	balao_atual.max_width = 150.0
	balao_atual.font_size = 5
	balao_atual.chars_per_second = velocidade_texto
	balao_atual.z_index = 95

	var base_pos: Vector2 = alvo.global_position

	if alvo == self and colisao != null:
		base_pos = colisao.global_position

	get_parent().add_child(balao_atual)
	balao_atual.global_position = base_pos + Vector2(offset_x, offset_y)
	balao_atual.say(texto)

	if balao_atual.has_signal("finished_typing"):
		await balao_atual.finished_typing

	await get_tree().create_timer(tempo_leitura).timeout

	if is_instance_valid(balao_atual):
		balao_atual.queue_free()
		balao_atual = null


func _mostrar_escolhas() -> bool:
	var resultado: Array[bool] = [false]

	var layer := CanvasLayer.new()
	layer.layer = 110
	layer.scale = Vector2(0.55, 0.55)
	painel_escolha = layer

	var vp_size: Vector2 = get_viewport().get_visible_rect().size / layer.scale

	var painel := PanelContainer.new()
	painel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	painel.size_flags_vertical = Control.SIZE_SHRINK_END

	var estilo_painel := StyleBoxFlat.new()
	estilo_painel.bg_color = Color(0.08, 0.09, 0.12, 0.94)
	estilo_painel.border_color = Color(0.95, 0.88, 0.72, 1.0)
	estilo_painel.set_border_width_all(2)
	estilo_painel.set_corner_radius_all(8)
	estilo_painel.set_content_margin_all(8)
	painel.add_theme_stylebox_override("panel", estilo_painel)
	layer.add_child(painel)

	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(min(vp_size.x * 0.64, 760.0), 0.0)
	box.add_theme_constant_override("separation", 6)
	painel.add_child(box)

	var btn_sim := _criar_botao_escolha("Que bom, padre! Me confirma o horário e o local? Quero publicar tudo certinho.")
	var btn_nao := _criar_botao_escolha("Quermesse? Ah, padre, isso todo mundo já sabe. Não dá manchete.")

	var tree := get_tree()

	btn_sim.pressed.connect(func() -> void:
		resultado[0] = true
		if is_instance_valid(layer):
			layer.queue_free()
		painel_escolha = null
	)

	btn_nao.pressed.connect(func() -> void:
		resultado[0] = false
		if is_instance_valid(layer):
			layer.queue_free()
		painel_escolha = null
	)

	box.add_child(btn_sim)
	box.add_child(btn_nao)
	tree.current_scene.add_child(layer)

	await tree.process_frame

	if is_instance_valid(painel):
		painel.size = painel.get_combined_minimum_size()
		painel.position = Vector2(
			(vp_size.x - painel.size.x) * 0.5,
			vp_size.y - painel.size.y - 16.0
		)

	while is_instance_valid(layer) and jogador_perto:
		await tree.process_frame

	return resultado[0]


func _criar_botao_escolha(texto: String) -> Button:
	var btn := Button.new()
	btn.text = texto
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.custom_minimum_size = Vector2(0, 40)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_font_size_override("font_size", 13)

	var estilo_btn := StyleBoxFlat.new()
	estilo_btn.bg_color = Color(0.18, 0.20, 0.25, 0.95)
	estilo_btn.set_corner_radius_all(6)
	estilo_btn.set_content_margin_all(6)
	btn.add_theme_stylebox_override("normal", estilo_btn)

	var estilo_hover := estilo_btn.duplicate()
	estilo_hover.bg_color = Color(0.28, 0.32, 0.40, 1.0)
	btn.add_theme_stylebox_override("hover", estilo_hover)
	btn.add_theme_stylebox_override("pressed", estilo_hover)

	return btn


func _aplicar_ganho_credibilidade() -> void:
	var gm := get_node_or_null("/root/GameManager")

	if gm == null:
		push_warning("GameManager não encontrado em /root/GameManager")
		return

	var valor_ganho: int = ganho_credibilidade_correto if ganho_credibilidade_correto > 0 else 13
	var antes: int = gm.sinal_credibilidade if "sinal_credibilidade" in gm else -1

	if gm.has_method("alterar_sinal"):
		gm.alterar_sinal(valor_ganho)
	elif "sinal_credibilidade" in gm:
		gm.sinal_credibilidade = clampi(gm.sinal_credibilidade + valor_ganho, 0, 100)

	var depois: int = gm.sinal_credibilidade if "sinal_credibilidade" in gm else -1
	print("[CAFE] Ganho sinal: ", antes, " -> ", depois, " (+", valor_ganho, ")")


func _aplicar_perda_credibilidade() -> void:
	var gm := get_node_or_null("/root/GameManager")

	if gm == null:
		return

	if gm.has_method("alterar_sinal"):
		gm.alterar_sinal(-perda_credibilidade_errado)
	elif "sinal_credibilidade" in gm:
		gm.sinal_credibilidade = clampi(gm.sinal_credibilidade - perda_credibilidade_errado, 0, 100)


func _encerrar_conversa() -> void:
	em_conversa = false

	if is_instance_valid(balao_atual):
		balao_atual.queue_free()
		balao_atual = null

	if is_instance_valid(painel_escolha):
		painel_escolha.queue_free()
		painel_escolha = null


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		jogador_perto = true
		player_ref = body


func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		jogador_perto = false
		player_ref = null
		_encerrar_conversa()
