extends Node
## Economy: owns the player's money. It's an autoload, so any script can use it
## by the name Economy (e.g. Economy.money).
##
## The money only changes through the functions below. That's what keeps it safe:
## try_spend() refuses anything you can't afford, so money can never go below zero.

## Sent every time the money changes. new_money is the new total; change is how
## much it moved (e.g. -1000 after building a Chai Stall). The money bar listens to this.
signal money_changed(new_money: int, change: int)

## The current money. Read it freely, but change it only with the functions below.
var money: int = 0


func _ready() -> void:
	reset_money(GameData.balance["starting_money"])


## Sets the money to an exact amount (game start, and later loading a save).
func reset_money(amount: int) -> void:
	money = amount
	money_changed.emit(money, 0)


func can_afford(amount: int) -> bool:
	return amount <= money


## Spends money if there is enough. Returns true if it was spent,
## or false (changing nothing) if there isn't enough money.
func try_spend(amount: int) -> bool:
	# A negative amount would secretly ADD money, so refuse it too.
	if amount < 0 or not can_afford(amount):
		return false
	money -= amount
	money_changed.emit(money, -amount)
	return true


## Adds money from a sale. Refuses zero or negative amounts (a negative "earning"
## would secretly take money away).
func earn(amount: int) -> void:
	if amount <= 0:
		return
	money += amount
	money_changed.emit(money, amount)


## Turns a number into display text: 5000 -> "5,000". The currency symbol comes
## from balance.json (empty for now), so ₹ or a coin can be added without code changes.
func format_money(amount: int) -> String:
	var digits := str(absi(amount))
	# Walk from the right, putting a comma before every group of 3 digits.
	var with_commas := ""
	var count := 0
	for i in range(digits.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			with_commas = "," + with_commas
		with_commas = digits[i] + with_commas
		count += 1
	var sign_text := "-" if amount < 0 else ""
	return sign_text + GameData.balance["currency_symbol"] + with_commas
