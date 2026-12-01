extends Sprite2D

@export var npc_sprite_path: NodePath = NodePath("../AnimatedSprite2D")
@export var offsets_por_frame: Array[Vector2] = [
	Vector2(0.0, 0.0),
	Vector2(0.0, -1.5),
	Vector2(0.0, 0.0),
	Vector2(0.0, 1.5),
]
@export var duracao_transicao: float = 0.18

@onready var _npc_sprite: AnimatedSprite2D = get_node_or_null(npc_sprite_path)

var _pos_base: Vector2
var _tween_movimento: Tween


func _ready() -> void:
	_pos_base = position
	if _npc_sprite != null:
		_npc_sprite.frame_changed.connect(_on_frame_changed)
		_sincronizar_com_frame(true)


func _on_frame_changed() -> void:
	_sincronizar_com_frame(false)


func _sincronizar_com_frame(imediato: bool) -> void:
	if _npc_sprite == null or offsets_por_frame.is_empty():
		return

	var idx := _npc_sprite.frame % offsets_por_frame.size()
	var destino := _pos_base + offsets_por_frame[idx]

	if _tween_movimento != null and _tween_movimento.is_valid():
		_tween_movimento.kill()

	if imediato or duracao_transicao <= 0.0:
		position = destino
		return

	_tween_movimento = create_tween()
	_tween_movimento.tween_property(self, "position", destino, duracao_transicao)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
