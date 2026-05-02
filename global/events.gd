extends Node

# Card-related events
signal card_played(card: Card)
signal card_drag_started(card_ui:CardUI)
signal card_drag_ended(card_ui:CardUI)

#Player-related events
signal player_hand_drawn
signal player_hand_discarded
signal player_turn_ended
signal player_died
signal draw_cards_requested(amount: int)

#Enemy-related events
signal enemy_action_completed(enemy: Enemy)
signal enemy_turn_ended

#ui-related events
signal enemy_damaged(enemy: Enemy, amount: int)
