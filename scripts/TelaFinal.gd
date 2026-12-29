
extends CanvasLayer

@onready var fundo: ColorRect = $Fundo
@onready var painel: Panel = $PainelResultado
@onready var titulo: Label = $PainelResultado/Titulo
@onready var pontuacao: Label = $PainelResultado/Pontuacao
@onready var conexao: Label = $PainelResultado/Conexao
@onready var sinais: Label = $PainelResultado/Sinais
@onready var mensagem: Label = $PainelResultado/Mensagem
@onready var botao: Button = $PainelResultado/BotaoJogarNovamente
@onready var audio_game_over: AudioStreamPlayer = $AudioGameOver

var quadradinhos: Array[ColorRect] = []


func _ready() -> void:
	# Parar a música principal e tocar o Game Over
	Musica.stop()
	audio_game_over.play()

	configurar_layout()
	configurar_visual()
	criar_quadradinhos()
	mostrar_resultado()

	botao.pressed.connect(_on_botao_jogar_novamente_pressed)


# ORGANIZAÇÃO DA TELA
func configurar_layout() -> void:
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.color = Color(0, 0, 0, 0.65)
	fundo.mouse_filter = Control.MOUSE_FILTER_STOP

	painel.size = Vector2(284, 160)
	painel.position = Vector2(
		(320.0 - painel.size.x) / 2.0,
		(180.0 - painel.size.y) / 2.0
	)

	titulo.position = Vector2(8, 8)
	titulo.size = Vector2(268, 17)

	pontuacao.position = Vector2(8, 28)
	pontuacao.size = Vector2(268, 22)

	conexao.position = Vector2(8, 51)
	conexao.size = Vector2(268, 13)

	sinais.position = Vector2(8, 65)
	sinais.size = Vector2(268, 15)

	mensagem.position = Vector2(15, 84)
	mensagem.size = Vector2(254, 39)

	botao.position = Vector2(87, 132)
	botao.size = Vector2(110, 20)


# APARÊNCIA DOS ELEMENTOS
func configurar_visual() -> void:
	var estilo_painel := StyleBoxFlat.new()
	estilo_painel.bg_color = Color("#192B40")
	estilo_painel.border_color = Color("#F4D66B")
	estilo_painel.set_border_width_all(2)

	painel.add_theme_stylebox_override("panel", estilo_painel)

	configurar_label(titulo, 10, Color("#F4D66B"))
	configurar_label(pontuacao, 16, Color.WHITE)
	configurar_label(conexao, 8, Color("#F4D66B"))
	configurar_label(sinais, 8, Color.WHITE)
	configurar_label(mensagem, 8, Color.WHITE)

	sinais.text = ""
	mensagem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var estilo_botao := StyleBoxFlat.new()
	estilo_botao.bg_color = Color("#929292")
	estilo_botao.set_corner_radius_all(0)

	var estilo_hover := StyleBoxFlat.new()
	estilo_hover.bg_color = Color("#B5B5B5")
	estilo_hover.set_corner_radius_all(0)

	botao.add_theme_stylebox_override("normal", estilo_botao)
	botao.add_theme_stylebox_override("hover", estilo_hover)
	botao.add_theme_font_size_override("font_size", 8)
	botao.add_theme_color_override("font_color", Color.BLACK)
	botao.text = "JOGAR NOVAMENTE"


func configurar_label(
	label: Label,
	tamanho: int,
	cor: Color
) -> void:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", tamanho)
	label.add_theme_color_override("font_color", cor)


# CRIAR OS SETE QUADRADOS VISUAIS
func criar_quadradinhos() -> void:
	var largura_quadrado := 10.0
	var espacamento := 3.0
	var largura_total := 7 * largura_quadrado + 6 * espacamento

	var inicio_x := (284.0 - largura_total) / 2.0

	for i in range(7):
		var quadrado := ColorRect.new()

		quadrado.size = Vector2(10, 10)
		quadrado.position = Vector2(
			inicio_x + i * (largura_quadrado + espacamento),
			68
		)
		quadrado.color = Color("#555555")
		quadrado.mouse_filter = Control.MOUSE_FILTER_IGNORE

		painel.add_child(quadrado)
		quadradinhos.append(quadrado)


# IDENTIFICAR A CLASSIFICAÇÃO DO JOGADOR
func mostrar_resultado() -> void:
	var tracos: int = GameManager.get_tracos_conexao()

	pontuacao.text = str(tracos) + " / 7"
	conexao.text = "CONEXÃO"

	for i in range(7):
		if i < tracos:
			quadradinhos[i].color = Color("#F4D66B")
		else:
			quadradinhos[i].color = Color("#555555")

	if tracos <= 1:
		titulo.text = "CONEXÃO CRÍTICA"
		mensagem.text = "Parece que a conexão com a comunidade foi bastante prejudicada..."
	elif tracos <= 3:
		titulo.text = "CONEXÃO FRACA"
		mensagem.text = "Ainda há muito trabalho pela frente para fortalecer a conexão local."
	elif tracos <= 5:
		titulo.text = "CONEXÃO RAZOÁVEL"
		mensagem.text = "Você conseguiu melhorar a conexão, mas ainda existem desafios."
	elif tracos == 6:
		titulo.text = "QUASE CONECTADO"
		mensagem.text = "Muito bem! Você está perto de alcançar uma comunidade totalmente conectada."
	else:
		titulo.text = "CONEXÃO MÁXIMA!"
		mensagem.text = "Parabéns! Você fortaleceu a conexão e conquistou todos os sinais de Wi-Fi!"


# VOLTAR PARA A TELA INICIAL
func _on_botao_jogar_novamente_pressed() -> void:
	GameManager.sinal_credibilidade = 25

	# Retomar a música principal
	Musica.play()

	get_tree().change_scene_to_file(
		"res://scenes/tela_inicial.tscn"
	)
