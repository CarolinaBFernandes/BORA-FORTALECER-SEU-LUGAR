
extends Area2D

@export var textura_item: Texture2D
@export var mensagem_noticia: String = "Cartazes foram colados irregularmente nos muros da cidade, escondendo avisos importantes. (-1 sinal)"
@export var valor_sinal: int = -13
@export var girar_sprite: bool = false

var ja_coletou: bool = false
var label_noticia: Label = null
var tween_brilho: Tween = null
var tween_flutuacao: Tween = null


func _ready() -> void:
	if textura_item != null:
		$Sprite2D.texture = textura_item

	body_entered.connect(_on_body_entered)

	# Cria o texto da notícia
	label_noticia = Label.new()
	label_noticia.text = mensagem_noticia
	label_noticia.add_theme_font_size_override("font_size", 8)
	label_noticia.add_theme_color_override("font_color", Color.WHITE)
	label_noticia.add_theme_color_override("font_outline_color", Color.BLACK)
	label_noticia.add_theme_constant_override("outline_size", 2)
	label_noticia.z_index = 20

	# Impede que o texto herde a escala do coletável
	label_noticia.top_level = true
	add_child(label_noticia)

	label_noticia.position = global_position + Vector2(-55, -26)
	label_noticia.visible = false

	# Flutuação vertical
	var y_inicial: float = $Sprite2D.position.y

	tween_flutuacao = create_tween().set_loops()
	tween_flutuacao.tween_property(
		$Sprite2D, "position:y", y_inicial - 4.0, 0.8
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tween_flutuacao.tween_property(
		$Sprite2D, "position:y", y_inicial, 0.8
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Brilho vermelho pulsante
	tween_brilho = create_tween().set_loops()
	tween_brilho.tween_property(
		$Sprite2D, "modulate", Color(1.45, 0.72, 0.72, 1.0), 0.45
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tween_brilho.tween_property(
		$Sprite2D, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.45
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _process(delta: float) -> void:
	if ja_coletou:
		return

	if girar_sprite:
		$Sprite2D.rotation += 4.0 * delta


func _on_body_entered(body: Node2D) -> void:
	if ja_coletou:
		return

	if body.name == "Player" or body is CharacterBody2D:
		coletar(body)


func coletar(jogador: Node2D) -> void:
	ja_coletou = true

	if jogador.has_node("AudioInteracao"):
		jogador.get_node("AudioInteracao").play()

	if is_instance_valid(tween_brilho):
		tween_brilho.kill()

	if is_instance_valid(tween_flutuacao):
		tween_flutuacao.kill()

	$Sprite2D.visible = false

	# Atualiza a posição do texto e mostra a notícia
	label_noticia.position = global_position + Vector2(-55, -26)
	label_noticia.visible = true

	GameManager.alterar_sinal(valor_sinal)

	await get_tree().create_timer(4.0).timeout
	queue_free()
