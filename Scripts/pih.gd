extends CharacterBody3D

@export var MoveSpeed: float = 15
@export var turn_speed: float = 2.0

@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@export var head_look_modifier: LookAtModifier3D
@onready var anim_player: AnimationPlayer = $AnimationPlayer

var player: CharacterBody3D = null

func _ready() -> void:
	player = get_tree().get_nodes_in_group("Player")[0]
	var players := get_tree().get_nodes_in_group("Player")
	#head movement
	if players.size() > 0:
		player = players[0]
		if head_look_modifier:
			head_look_modifier.target_node = head_look_modifier.get_path_to(player)
		
		if anim_player and anim_player.has_animation("run"):
			anim_player.play("run")
			
		
func _physics_process(_delta: float) -> void:
	#move body
	var to_player: Vector3 = player.global_position - global_position
	if Vector2(to_player.x, to_player.z).length() > 0.05:
		var target_angle := atan2(-to_player.x, -to_player.z)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * _delta)
	
	
	
	#chase
	navigation_agent.set_target_position(player.global_position)
	
	if navigation_agent.is_navigation_finished():
		return
		
	var next_postion: Vector3 = navigation_agent.get_next_path_position()
	velocity = global_position.direction_to(next_postion) * MoveSpeed
	
	if anim_player and anim_player.current_animation != "run":
		anim_player.play("run")
		
	move_and_slide()
