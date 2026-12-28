extends CanvasLayer

@onready var botao_esquerda: TouchScreenButton = $BotaoEsquerda
@onready var botao_direita: TouchScreenButton = $BotaoDireita
@onready var botao_pulo: TouchScreenButton = $BotaoPulo
@onready var botao_interagir: TouchScreenButton = $BotaoInteragir


func _ready() -> void:
	get_viewport().size_changed.connect(ajustar_posicoes)
	ajustar_posicoes()


func ajustar_posicoes() -> void:
	var tamanho_tela = get_viewport().get_visible_rect().size

	botao_esquerda.position = Vector2(
		tamanho_tela.x * 0.03,
		tamanho_tela.y * 0.78
	)

	botao_direita.position = Vector2(
		tamanho_tela.x * 0.15,
		tamanho_tela.y * 0.78
	)

	botao_pulo.position = Vector2(
		tamanho_tela.x * 0.72,
		tamanho_tela.y * 0.78
	)

	botao_interagir.position = Vector2(
		tamanho_tela.x * 0.84,
		tamanho_tela.y * 0.78
	)

	botao_esquerda.modulate = Color(1, 1, 1, 0.65)
	botao_direita.modulate = Color(1, 1, 1, 0.65)
	botao_pulo.modulate = Color(1, 1, 1, 0.65)
	botao_interagir.modulate = Color(1, 1, 1, 0.65)
