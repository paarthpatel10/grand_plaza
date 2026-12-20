extends "res://tests/test_case.gd"
## Tests for the Economy autoload, which owns the player's money.


func before_each() -> void:
	Economy.reset_money(5000)


func test_starts_from_data() -> void:
	# A brand-new Economy (like the one Godot creates at game start) takes its
	# starting money from data/balance.json, not from a number in the code.
	var fresh: Node = load("res://scripts/autoload/economy.gd").new()
	fresh._ready()
	check_eq(fresh.money, GameData.balance["starting_money"], "starting money comes from balance.json")
	fresh.free()


func test_spend_exact_leaves_zero() -> void:
	Economy.reset_money(1000)
	check_eq(Economy.try_spend(1000), true, "can spend exactly all the money")
	check_eq(Economy.money, 0, "money is 0 afterwards")


func test_cannot_overspend() -> void:
	Economy.reset_money(1200)
	check_eq(Economy.try_spend(1500), false, "can't spend more than you have")
	check_eq(Economy.money, 1200, "money unchanged after a refused spend")
	check_eq(Economy.can_afford(1500), false, "can_afford says no")
	check_eq(Economy.can_afford(1200), true, "can_afford says yes for the exact amount")


func test_negative_spend_refused() -> void:
	# Spending a negative amount would secretly ADD money; it must be refused.
	check_eq(Economy.try_spend(-500), false, "negative spend refused")
	check_eq(Economy.money, 5000, "money unchanged")


func test_signal_reports_change() -> void:
	var received := []  # an Array, because a lambda can add to it (it can't change a plain int outside)
	var listener := func(new_money: int, change: int) -> void: received.append([new_money, change])
	Economy.money_changed.connect(listener)
	Economy.try_spend(1000)
	Economy.try_spend(99999)  # refused, so it must NOT send a signal
	Economy.money_changed.disconnect(listener)
	check_eq(received, [[4000, -1000]], "one signal with the new total and the change")


func test_format() -> void:
	check_eq(Economy.format_money(0), "0", "zero")
	check_eq(Economy.format_money(999), "999", "under a thousand")
	check_eq(Economy.format_money(1000), "1,000", "one thousand")
	check_eq(Economy.format_money(5000), "5,000", "five thousand")
	check_eq(Economy.format_money(1234567), "1,234,567", "millions")
	check_eq(Economy.format_money(-1000), "-1,000", "negative")


func test_format_uses_symbol() -> void:
	GameData.balance["currency_symbol"] = "₹"
	var shown: String = Economy.format_money(5000)
	GameData.balance["currency_symbol"] = ""  # put it back for the other tests
	check_eq(shown, "₹5,000", "symbol from balance.json goes in front")


func test_earn_adds_and_signals() -> void:
	Economy.reset_money(1000)
	var received := []
	var listener := func(new_money: int, change: int) -> void: received.append([new_money, change])
	Economy.money_changed.connect(listener)
	Economy.earn(20)
	Economy.money_changed.disconnect(listener)
	check_eq(Economy.money, 1020, "a sale adds its price")
	check_eq(received, [[1020, 20]], "one signal with a positive change")


func test_earn_refuses_zero_and_negative() -> void:
	# A negative "earning" would secretly take money away; zero is pointless.
	Economy.earn(0)
	Economy.earn(-50)
	check_eq(Economy.money, 5000, "money unchanged")
