extends Area2D

@export_multiline var fala_player: String = "Preciso reunir notícias interessantes para a edição de hoje, mas a partir de informações corretas e sem fake news... Bora pra rua!"
@export var velocidade_texto: float = 22.0
@export var tempo_leitura: float = 2.8
@export var offset_cabeca_player: float = -24.0
@export var seguir_alvo: bool = true

var ja_falou: bool = false
var balao_atual = null
var _alvo_atual: Node2D = null
var _offset_atual: Vector2 = Vector2.ZERO


func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _process(_delta: float) -> void:
	if not seguir_alvo:
		return
	if is_instance_valid(balao_atual) and is_instance_valid(_alvo_atual):
		balao_atual.global_position = _alvo_atual.global_position + _offset_atual


func _on_body_entered(body: Node2D) -> void:
	if ja_falou:
		return
	if not (body.name == "Player" or body is CharacterBody2D):
		return

	ja_falou = true
	await _falar_em(body, fala_player, offset_cabeca_player, 0.0)


func _falar_em(alvo: Node2D, texto: String, offset_y: float, offset_x: float = 0.0) -> void:
	_limpar_balao()

	if not is_instance_valid(alvo):
		return

	_alvo_atual = alvo
	_offset_atual = Vector2(offset_x, offset_y)

	balao_atual = SpeechBalloon.new()
	balao_atual.style = "speech"
	if "palette" in balao_atual:
		balao_atual.palette = "light"
	balao_atual.max_width = 150.0
	balao_atual.font_size = 5
	balao_atual.chars_per_second = velocidade_texto
	balao_atual.z_index = 95

	get_parent().add_child(balao_atual)
	balao_atual.global_position = _alvo_atual.global_position + _offset_atual
	balao_atual.say(texto)

	# Se o SpeechBalloon recalcular posição dentro de say(), reaplica no próximo frame
	await get_tree().process_frame
	if is_instance_valid(balao_atual) and is_instance_valid(_alvo_atual):
		balao_atual.global_position = _alvo_atual.global_position + _offset_atual

	if balao_atual.has_signal("finished_typing"):
		await balao_atual.finished_typing
	await get_tree().create_timer(tempo_leitura).timeout

	_limpar_balao()


func _limpar_balao() -> void:
	_alvo_atual = null
	_offset_atual = Vector2.ZERO
	if is_instance_valid(balao_atual):
		balao_atual.queue_free()
		balao_atual = null
