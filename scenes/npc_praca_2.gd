
extends Area2D

@export var velocidade_texto: float = 22.0
@export var tempo_leitura: float = 3.5

@export var ganho_credibilidade_correto: int = 13
@export var perda_credibilidade_errado: int = 13

@export_multiline var fala_juca: String = "Seu Juca: Toda semana é isso, moça. Jogam lixo de madrugada aqui no pé da árvore. Já quebraram até os galhos."

@export_multiline var escolha_correta: String = "Vou fotografar, anotar o dia e o horário e ouvir os vizinhos. A edição de hoje vai pedir que todo mundo cuide da nossa rua!"

@export_multiline var escolha_errada_acusacao: String = "Aposto que foi o pessoal da casa azul. Vou escrever que foram eles."

@export_multiline var escolha_errada_omissao: String = "Ah, lixo na rua sempre teve, não é notícia."

@export_multiline var resposta_juca_acusacao: String = "Seu Juca: Não podemos acusar ninguém sem provas! Uma informação irresponsável prejudica a credibilidade da matéria. (-1 Ponto)"

@export_multiline var resposta_juca_omissao: String = "Seu Juca: Ignorar um problema da comunidade também é deixar de informar. A notícia poderia ajudar os moradores. (-1 Ponto)"

@export_multiline var resposta_jornalista: String = "Jornalista Maria: Seu Juca, posso colocar o seu relato na matéria?"

@export_multiline var resposta_juca: String = "Seu Juca: Pode sim! E coloca que o caminhão passa terça e sexta, que é pra ninguém deixar o lixo fora do dia."

@export_multiline var resposta_final_jornalista: String = "Jornalista Maria: Pronto! O problema, a foto, a voz de quem mora aqui e o que cada um pode fazer. Isso é jornalismo de bairro! (+1 Ponto)"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var jogador_perto: bool = false
var player_ref: Node2D = null
var em_conversa: bool = false
var ja_interagiu: bool = false

var balao_atual = null
var tween_brilho: Tween = null


func _ready() -> void:
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")

	iniciar_brilho()

	if has_node("AreaBrilho"):
		$AreaBrilho.body_entered.connect(_on_area_brilho_body_entered)
		$AreaBrilho.body_exited.connect(_on_area_brilho_body_exited)


func iniciar_brilho() -> void:
	if sprite == null:
		return

	tween_brilho = create_tween().set_loops()
	tween_brilho.tween_property(sprite, "modulate", Color(1.35, 1.3, 1.1, 1.0), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween_brilho.tween_property(sprite, "modulate", Color.WHITE, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func parar_brilho() -> void:
	if tween_brilho != null:
		tween_brilho.kill()
		tween_brilho = null

	sprite.modulate = Color.WHITE


func ativar_brilho(ativo: bool) -> void:
	if ja_interagiu:
		return

	if tween_brilho != null:
		tween_brilho.kill()
		tween_brilho = null

	if ativo:
		iniciar_brilho()
	else:
		sprite.modulate = Color.WHITE


func _input(event: InputEvent) -> void:
	if not jogador_perto:
		return

	if not event.is_action_pressed("interagir"):
		return

	if event is InputEventKey and event.echo:
		return

	if em_conversa or ja_interagiu:
		return

	ja_interagiu = true
	parar_brilho()
	_iniciar_conversa()


func _iniciar_conversa() -> void:
	em_conversa = true

	await _falar_em(self, fala_juca)

	if not jogador_perto:
		_encerrar_conversa()
		return

	var escolha: int = await _mostrar_escolhas()

	if escolha == 0:
		_aplicar_perda_credibilidade()
		await _falar_em(self, resposta_juca_acusacao)

	elif escolha == 1:
		_aplicar_perda_credibilidade()
		await _falar_em(self, resposta_juca_omissao)

	elif escolha == 2:
		_aplicar_ganho_credibilidade()

		await _falar_em(player_ref, resposta_jornalista)
		await _falar_em(self, resposta_juca)
		await _falar_em(player_ref, resposta_final_jornalista)

	_encerrar_conversa()


func _falar_em(alvo: Node2D, texto: String) -> void:
	if is_instance_valid(balao_atual):
		balao_atual.queue_free()
		balao_atual = null

	if not is_instance_valid(alvo):
		return

	balao_atual = SpeechBalloon.new()
	balao_atual.style = "speech"
	balao_atual.palette = "light"
	balao_atual.max_width = 150.0
	balao_atual.font_size = 5
	balao_atual.chars_per_second = velocidade_texto
	balao_atual.z_index = 90

	get_parent().add_child(balao_atual)

	if alvo == self:
		balao_atual.global_position = $CollisionShape2D.global_position + Vector2(0, -15)
	else:
		balao_atual.global_position = alvo.global_position + Vector2(0, -28)

	balao_atual.say(texto)

	var duracao_digitacao: float = float(texto.length()) / velocidade_texto
	await get_tree().create_timer(duracao_digitacao + tempo_leitura).timeout

	if is_instance_valid(balao_atual):
		balao_atual.queue_free()
		balao_atual = null


func _mostrar_escolhas() -> int:
	var resultado: Array[int] = [-1]

	var layer := CanvasLayer.new()
	layer.layer = 110
	layer.scale = Vector2(0.55, 0.55)

	var vp_size: Vector2 = get_viewport().get_visible_rect().size / layer.scale

	var painel := PanelContainer.new()

	var estilo_painel := StyleBoxFlat.new()
	estilo_painel.bg_color = Color(0.08, 0.09, 0.12, 0.94)
	estilo_painel.border_color = Color(0.95, 0.88, 0.72, 1.0)
	estilo_painel.set_border_width_all(2)
	estilo_painel.set_corner_radius_all(8)
	estilo_painel.set_content_margin_all(8)

	painel.add_theme_stylebox_override("panel", estilo_painel)
	layer.add_child(painel)

	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(min(vp_size.x * 0.72, 760.0), 0.0)
	box.add_theme_constant_override("separation", 6)
	painel.add_child(box)

	var btn_acusacao := _criar_botao_escolha(escolha_errada_acusacao)
	var btn_omissao := _criar_botao_escolha(escolha_errada_omissao)
	var btn_correto := _criar_botao_escolha(escolha_correta)

	btn_acusacao.pressed.connect(func():
		resultado[0] = 0
		layer.queue_free()
	)

	btn_omissao.pressed.connect(func():
		resultado[0] = 1
		layer.queue_free()
	)

	btn_correto.pressed.connect(func():
		resultado[0] = 2
		layer.queue_free()
	)

	box.add_child(btn_acusacao)
	box.add_child(btn_omissao)
	box.add_child(btn_correto)

	get_tree().current_scene.add_child(layer)

	await get_tree().process_frame

	painel.size = painel.get_combined_minimum_size()
	painel.position = Vector2(
		(vp_size.x - painel.size.x) * 0.5,
		vp_size.y - painel.size.y - 16.0
	)

	while is_instance_valid(layer) and jogador_perto and resultado[0] == -1:
		await get_tree().process_frame

	if is_instance_valid(layer):
		layer.queue_free()

	return resultado[0]


func _criar_botao_escolha(texto: String) -> Button:
	var btn := Button.new()
	btn.text = texto
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 40)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_font_size_override("font_size", 13)

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.18, 0.20, 0.25, 0.95)
	estilo.set_corner_radius_all(6)
	estilo.set_content_margin_all(6)

	btn.add_theme_stylebox_override("normal", estilo)

	var hover := estilo.duplicate()
	hover.bg_color = Color(0.28, 0.32, 0.40, 1.0)

	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)

	return btn


func _aplicar_ganho_credibilidade() -> void:
	var gm := get_node_or_null("/root/GameManager")

	if gm != null and gm.has_method("alterar_sinal"):
		gm.alterar_sinal(ganho_credibilidade_correto)


func _aplicar_perda_credibilidade() -> void:
	var gm := get_node_or_null("/root/GameManager")

	if gm != null and gm.has_method("alterar_sinal"):
		gm.alterar_sinal(-perda_credibilidade_errado)


func _encerrar_conversa() -> void:
	em_conversa = false

	if is_instance_valid(balao_atual):
		balao_atual.queue_free()
		balao_atual = null


func _on_area_brilho_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		jogador_perto = true
		player_ref = body
		ativar_brilho(true)


func _on_area_brilho_body_exited(body: Node2D) -> void:
	if body == player_ref:
		jogador_perto = false
		player_ref = null
		ativar_brilho(false)
