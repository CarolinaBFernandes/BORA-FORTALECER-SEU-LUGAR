extends Area2D

@export var falas: Array[Dictionary] = [
	{"quem": 1, "texto": "Você viu o que estão falando na praça hoje?"},
	{"quem": 2, "texto": "Vi sim, mas parece história inventada sem fonte nenhuma..."},
	{"quem": 1, "texto": "Pois é, melhor checar antes de sair espalhando."}
]
@export var velocidade_texto: float = 22.0
@export var pausa_entre_falas: float = 2.0
@export var repetir_ao_voltar: bool = false

@onready var npc1: AnimatedSprite2D = $NPC1
@onready var npc2: AnimatedSprite2D = $NPC2

var conversando: bool = false
var ja_tocou: bool = false
var balao_atual = null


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
		iniciar_conversa()


func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		conversando = false
		if is_instance_valid(balao_atual):
			balao_atual.queue_free()


func iniciar_conversa() -> void:
	conversando = true
	ja_tocou = true

	for linha in falas:
		if not conversando:
			break

		if is_instance_valid(balao_atual):
			balao_atual.queue_free()

		var falante: AnimatedSprite2D = npc1 if linha.get("quem", 1) == 1 else npc2

		balao_atual = SpeechBalloon.new()
		balao_atual.style = "speech"
		balao_atual.max_width = 100.0
		balao_atual.font_size = 5
		balao_atual.chars_per_second = velocidade_texto
		balao_atual.z_index = 90
		get_parent().add_child(balao_atual)
		balao_atual.global_position = falante.global_position + Vector2(0, -18)
		balao_atual.say(linha.get("texto", ""))

		await balao_atual.finished_typing
		if not conversando:
			break
		await get_tree().create_timer(pausa_entre_falas).timeout

	if is_instance_valid(balao_atual):
		balao_atual.queue_free()
	conversando = false
