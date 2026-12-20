extends Node
## GameClock: the heartbeat of the simulation. Real time is cut into small fixed
## steps called "ticks" (10 per second). Customers make their decisions and move
## once per tick, so the game behaves the same on a fast PC and a slow phone, and
## tests can step the simulation exactly.
##
## Speed controls (M5) only need to change `speed`: 0 = paused, 1 = normal, 2 = double.

## Sent once per tick. dt is the game time that tick covers, in seconds.
signal tick(dt: float)

## Never send more than this many ticks in one frame. After a long freeze (e.g. the
## browser tab was hidden) catching up hundreds of ticks at once would freeze it again.
const MAX_TICKS_PER_FRAME := 5

## 0 = paused, 1 = normal speed, 2 = double speed, ...
var speed := 1.0

## Game seconds per tick (0.1 s for 10 ticks per second).
var tick_length := 0.1

# Real time collected towards the next tick.
var _carry := 0.0


func _ready() -> void:
	tick_length = 1.0 / GameData.balance["ticks_per_second"]


func _process(delta: float) -> void:
	advance(delta)


## Turns real time into ticks. Separate from _process so tests can call it directly.
func advance(real_delta: float) -> void:
	_carry += real_delta * speed
	var sent := 0
	while _carry >= tick_length and sent < MAX_TICKS_PER_FRAME:
		_carry -= tick_length
		sent += 1
		tick.emit(tick_length)
	if _carry >= tick_length:
		_carry = fmod(_carry, tick_length)  # drop the time we couldn't catch up


## How far we are into the next tick, from 0 to 1. Views use it to draw customers
## smoothly between two ticks instead of jumping 10 times a second.
func tick_fraction() -> float:
	return clampf(_carry / tick_length, 0.0, 1.0)
