extends RefCounted
class_name PlayerState
## PlayerState
## -----------------------------------------------------------------------
## Classe base abstrata para os estados do Player. O estado apenas expõe o
## contrato de ciclo de vida e transição, sem tocar em sistemas externos.
## -----------------------------------------------------------------------

var player: CharacterBody2D = null
var state_machine: PlayerStateMachine = null
var state_name: String = ""


func enter() -> void:
	pass


func exit() -> void:
	pass


func physics_update(delta: float) -> void:
	pass


func handle_input() -> void:
	pass


func check_transitions() -> String:
	return ""
