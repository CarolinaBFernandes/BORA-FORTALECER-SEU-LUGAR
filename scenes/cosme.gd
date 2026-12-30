extends Node2D

@export var velocidade_andar: float = 95.0
@export var anim_andar: String = "walking"
@export var anim_idle: String = "idle"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	ficar_parado()


func ficar_parado() -> void:
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim_idle):
		sprite.play(anim_idle)


func olhar_para(target_x: float) -> void:
	if sprite != null:
		sprite.flip_h = target_x < global_position.x


func andar_ate(destino_x: float, distancia_parada: float = 24.0) -> void:
	visible = true
	var lado: float = -1.0 if destino_x < global_position.x else 1.0
	var alvo := Vector2(destino_x - lado * distancia_parada, global_position.y)

	if sprite != null:
		sprite.flip_h = lado < 0.0
		if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim_andar):
			sprite.play(anim_andar)

	while is_inside_tree():
		var delta := get_process_delta_time()
		global_position = global_position.move_toward(alvo, velocidade_andar * delta)
		if global_position.distance_to(alvo) <= 2.0:
			break
		await get_tree().process_frame

	ficar_parado()
	olhar_para(destino_x)
