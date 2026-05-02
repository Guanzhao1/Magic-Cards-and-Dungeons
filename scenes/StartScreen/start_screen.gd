extends Node2D

const GAME_SCENE_PATH = "res://Game.tscn"

# 固定初始牌组
var starting_deck_paths: Array[String] = [
	"res://characters/mage/cards/mage_arcane_recovery.tres",
	"res://characters/mage/cards/mage_arcane_recovery.tres",
	"res://characters/mage/cards/mage_attack.tres",
	"res://characters/mage/cards/mage_shield.tres",
	"res://characters/mage/cards/mage_attack.tres",
	"res://characters/mage/cards/mage_shield.tres",
	"res://characters/mage/cards/mage_attack.tres",
	"res://characters/mage/cards/mage_shield.tres",
	"res://characters/mage/cards/mage_attack.tres",
	"res://characters/mage/cards/mage_shield.tres",

]

func _ready():
	var start_btn = $StartButton
	var exit_btn = $ExitButton

	start_btn.pressed.connect(_on_start_pressed)
	exit_btn.pressed.connect(_on_exit_pressed)

func _on_start_pressed():
	reset_deck_to_starting_array()
	EnemyQueue.reset_enemies()
	get_tree().change_scene_to_file("res://scenes/Map/Map.tscn")

func _on_exit_pressed():
	get_tree().quit()

func reset_deck_to_starting_array():
	print("=== 开始用固定数组重置卡组 ===")
	
	var deck_path = "res://characters/mage/mage_starting_deck.tres"
	var deck = load(deck_path)
	
	if deck == null:
		print("错误：无法加载卡组文件")
		return
	
	if not deck.has_method("clear") or not deck.has_method("add_card"):
		print("错误：卡组不支持 clear / add_card")
		return
	
	deck.clear()
	print("已清空当前卡组")
	
	for card_path in starting_deck_paths:
		var card = load(card_path)
		if card != null:
			deck.add_card(card)
			print("添加卡牌: ", card.cardName if "cardName" in card else card_path)
		else:
			print("警告：无法加载卡牌: ", card_path)
	
	ResourceSaver.save(deck, deck_path)
	print("重置后卡组大小: ", deck.cards.size())
	print("=== 卡组重置完成 ===")
