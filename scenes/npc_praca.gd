extends Area2D

@export var falas: Array[Dictionary] = [
	{"quem": 0, "texto": "Jornalista Gracinha: Bom dia, prefeito, é verdade que o senhor cancelou a reforma da praça para usar o dinheiro para melhorar sua própria rua?"},
	{"quem": 1, "texto": "Prefeito: Cancelada? Imagina! A ordem de serviço foi assinada ontem. Começa segunda-feira, olha o cronograma aqui."},
	{"quem": 0, "texto": "Jornalista Gracinha: Ainda bem que conferi. Aquela informação estava errada. A reforma da pracinha começa na data certa. Vai ser ótimo para o Bairro das Flores! Fico feliz de repassar a notícia completa."}
]
@export var velocidade_texto: float = 22.0
@export var pausa_entre_falas: float = 2.0
@export var offset_balao_npc: Vector2 = Vector2(0, -18)
@export var offset_balao_player: Vector2 = Vector2(0, -28)

var conversando: bool = false
var ja_tocou: bool = false
var vez: int = 0
var balao_atual = null


func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if not get_tree().root.get_meta("vai_verificar", false):
		return
	if not (body.name == "Player" or body is CharacterBody2D):
		return
	if conversando or ja_tocou:
		return
	_iniciar_conversa(body)


func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		conversando = false
		vez += 1  # cancela a conversa em andamento
		_apagar_balao()


func _iniciar_conversa(player: Node2D) -> void:
	conversando = true
	vez += 1
	var minha_vez := vez
	var prefeito := _achar_prefeito()

	for linha in falas:
		var e_player: bool = linha["quem"] == 0
		var falante: Node2D = player if e_player else prefeito
		var offset := offset_balao_player if e_player else offset_balao_npc

		_apagar_balao()
		balao_atual = SpeechBalloon.new()
		balao_atual.style = "speech"
		balao_atual.max_width = 140.0
		balao_atual.font_size = 5
		balao_atual.chars_per_second = velocidade_texto
		balao_atual.z_index = 90
		get_parent().add_child(balao_atual)
		balao_atual.global_position = falante.global_position + offset
		balao_atual.say(linha["texto"])

		await balao_atual.finished_typing
		if minha_vez != vez:
			return
		await get_tree().create_timer(pausa_entre_falas).timeout
		if minha_vez != vez:
			return

	_apagar_balao()
	conversando = false
	ja_tocou = true


# O balão do prefeito sai de cima do desenho dele
func _achar_prefeito() -> Node2D:
	for filho in get_children():
		if filho is AnimatedSprite2D or filho is Sprite2D:
			return filho
	for filho in get_children():
		if filho is CollisionShape2D:
			return filho
	return self


func _apagar_balao() -> void:
	if is_instance_valid(balao_atual):
		balao_atual.queue_free()
	balao_atual = null
