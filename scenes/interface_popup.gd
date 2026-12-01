
extends CanvasLayer

@onready var janela: Panel = $JanelaObjetivo
@onready var fundo: ColorRect = $FundoDesfocado
@onready var botao_ok: Button = $JanelaObjetivo/BotaoOK
@onready var player: CharacterBody2D = get_tree().current_scene.get_node("Player")


func _ready() -> void:
	janela.show()
	fundo.show()

	player.controles_liberados = false

	botao_ok.pressed.connect(_on_botao_ok_pressed)


func _on_botao_ok_pressed() -> void:
	janela.hide()
	fundo.hide()

	player.controles_liberados = true
