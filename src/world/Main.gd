extends Node
## Main
## -----------------------------------------------------------------------
## Raiz da cena principal do jogo. Nesta etapa (Etapa 4) é intencionalmente
## MÍNIMA: apenas monta a árvore-base (World, PlayerSpawn, RoomContainer,
## Effects, UI) e expõe as referências que o RoomLoader (Etapa 5) e o
## Player (Etapa 6) vão precisar.
##
## Ainda NÃO instancia o Player nem carrega nenhuma sala — isso é
## responsabilidade do RoomLoader, que ainda não existe.
## -----------------------------------------------------------------------

@onready var world: Node2D = $World
@onready var player_spawn: Marker2D = $PlayerSpawn
@onready var room_container: Node2D = $RoomContainer
@onready var effects: Node2D = $Effects
@onready var ui: CanvasLayer = $UI

var room_loader: RoomLoader = null
var player_scene: PackedScene = preload("res://src/player/player/Player.tscn")


func _ready() -> void:
	# Disponibiliza este nó (e o container de salas) para outros sistemas
	# sem que eles precisem fazer get_node com caminho absoluto frágil.
	GameManager.current_room = room_container

	room_loader = RoomLoader.new()
	room_loader.configure(self)
	add_child(room_loader)

	var player_instance: Node = player_scene.instantiate()
	player_instance.global_position = player_spawn.global_position
	add_child(player_instance)

	room_loader.load_room("Room_Vespera_01")

