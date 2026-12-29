
extends CanvasLayer

@onready var botao: TextureButton = $Botao

var textura_ligado: Texture2D = preload("res://assets/ui/som_ligado.png")
var textura_desligado: Texture2D = preload("res://assets/ui/som_desligado.png")

var icone: TextureRect


func _ready() -> void:
	layer = 10

	botao.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	botao.position = Vector2(0, 0)
	botao.focus_mode = Control.FOCUS_NONE

	# Detecta se o dispositivo possui tela touchscreen.
	var eh_mobile := DisplayServer.is_touchscreen_available()

	if eh_mobile:
		botao.size = Vector2(48, 48)
	else:
		botao.size = Vector2(36, 36)

	# Botão transparente.
	botao.texture_normal = null
	botao.texture_pressed = null
	botao.texture_hover = null

	# Ícone visual de 18 x 18.
	icone = TextureRect.new()
	icone.name = "Icone"
	icone.position = Vector2(9, 9)
	icone.size = Vector2(18, 18)
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_SCALE
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icone.modulate = Color(1, 1, 1, 0.65)

	botao.add_child(icone)

	atualizar_botao()
	botao.pressed.connect(alternar_audio)


func alternar_audio() -> void:
	AudioManager.alternar_audio()
	atualizar_botao()


func atualizar_botao() -> void:
	if AudioManager.esta_mutado():
		icone.texture = textura_desligado
	else:
		icone.texture = textura_ligado
