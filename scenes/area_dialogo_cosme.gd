extends Area2D

@export var cosme_npc: Node2D
@export var velocidade_texto: float = 22.0
@export var tempo_leitura: float = 2.8
@export var offset_cosme: Vector2 = Vector2(0.0, 0.0)
@export var offset_cabeca_player: float = 1000.0

@export_multiline var fala_cosme: String = "Ih, lá vem a repórter de caderninho! Enquanto você confere, eu já postei três notícias no Plantão do Cosme. Notícia boa é notícia rápida, menina!"
@export_multiline var fala_player: String = "Notícia boa é notícia certa, Cosme."

var ja_conversou: bool = false
var balao_atual = null


func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if ja_conversou:
		return
	if not (body.name == "Player" or body is CharacterBody2D):
		return

	ja_conversou = true

	var alvo_cosme: Node2D = cosme_npc if is_instance_valid(cosme_npc) else self
	var y_cosme: float = _topo_alvo(alvo_cosme, offset_cosme.y) + offset_cosme.y
	await _falar_em(alvo_cosme, fala_cosme, y_cosme, offset_cosme.x)

	if is_instance_valid(body):
		var y_player: float = _topo_alvo(body, 0.0) + offset_cabeca_player
		await _falar_em(body, fala_player, y_player, 0.0)


func _topo_alvo(alvo: Node2D, fallback_y: float) -> float:
	var shape_node := alvo.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node != null and shape_node.shape != null:
		if shape_node.shape is RectangleShape2D:
			var rect := shape_node.shape as RectangleShape2D
			return shape_node.position.y - rect.size.y * 0.5
		if shape_node.shape is CapsuleShape2D:
			var cap := shape_node.shape as CapsuleShape2D
			return shape_node.position.y - cap.height * 0.5
	return fallback_y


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

	get_parent().add_child(balao_atual)
	balao_atual.global_position = alvo.global_position + Vector2(offset_x, offset_y)
	balao_atual.say(texto)

	if balao_atual.has_signal("finished_typing"):
		await balao_atual.finished_typing
	await get_tree().create_timer(tempo_leitura).timeout

	if is_instance_valid(balao_atual):
		balao_atual.queue_free()
		balao_atual = null
