extends Control


func onRoundStart():
	var main: Main = get_parent()
	get_node("%Blind").text = str(main.blind)
	get_node("%CurrentRoundEarnings").text = "0"
	get_node("slotmachinething").setRolls(1)
	get_node("%CurrentBalance").text = str(main.currentBalance)
	get_node("%CurrentRoundContainer/MoneyGained").text = "0"
	get_node("%CurrentRoundContainer/Multiplier").text = "0"
