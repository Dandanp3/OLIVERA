var _ok = keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_enter) || keyboard_check_pressed(ord("E"));
var _back = keyboard_check_pressed(ord("X")) || keyboard_check_pressed(vk_backspace);
var _dx = (keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D"))) - (keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A")));
var _dy = (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"))) - (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W")));

if (blink_player > 0) blink_player--;
if (blink_enemy > 0) blink_enemy--;

switch (phase) {
	case "intro": // tela pisca e os chaos deslizam
		timer++;
		if (timer >= 90) phase = "events";
		break;

	case "events":
		if (queue_pos >= array_length(queue)) {
			phase = "menu";
			menu_index = 0;
			break;
		}
		var _ev = queue[queue_pos];
		event_timer++;

		switch (_ev.kind) {
			case "msg":
				if (event_timer == 1) {
					text = _ev.text;
					text_shown = 0;
				}
				var _len = string_length(text);
				if (text_shown < _len) {
					text_shown++;
					if (_ok && event_timer > 1) text_shown = _len;
					if (text_shown >= _len) event_timer = 2; // começa a contar a pausa
				} else if (event_timer > 50 || _ok) {
					next_event();
				}
				break;

			case "send":
				if (_ev.is_player) scale_player = min(1, event_timer / 20);
				else scale_enemy = min(1, event_timer / 20);
				if (event_timer >= 20) next_event();
				break;

			case "hit":
				if (event_timer == 1) {
					// fisico = arranhao, especial = faisca (assets do zip)
					if (_ev.cat == 3) vfx_sprite = _ev.is_player ? sVfxSparkLeft : sVfxSparkRight;
					else if (_ev.power >= 60) vfx_sprite = _ev.is_player ? sVfxScratchHeavyLeft : sVfxScratchHeavyRight;
					else vfx_sprite = _ev.is_player ? sVfxScratchLightLeft : sVfxScratchLightRight;
					vfx_x = _ev.is_player ? player_x : enemy_x;
					vfx_y = (_ev.is_player ? player_y : enemy_y) - 32;
				}
				vfx_frame = floor(event_timer / 4);
				if (vfx_frame >= sprite_get_number(vfx_sprite)) {
					vfx_sprite = -1;
					if (_ev.is_player) blink_player = 24;
					else blink_enemy = 24;
					next_event();
				}
				break;

			case "hp":
				var _shown = _ev.is_player ? show_hp_player : show_hp_enemy;
				var _max = _ev.is_player ? player.stats[0] : enemy.stats[0];
				var _speed = max(1, _max / 90);
				_shown += clamp(_ev.hp - _shown, -_speed, _speed);
				if (_ev.is_player) show_hp_player = _shown;
				else show_hp_enemy = _shown;
				if (abs(_shown - _ev.hp) < 0.01 && event_timer > 24) next_event();
				break;

			case "status":
				if (_ev.is_player) show_status_player = _ev.status;
				else show_status_enemy = _ev.status;
				next_event();
				break;

			case "faint":
				if (_ev.is_player) drop_player = event_timer * 4;
				else drop_enemy = event_timer * 4;
				if (event_timer >= 24) next_event();
				break;

			case "end":
				var _end = [];
				if (_ev.player_won) {
					battle_msg(_end, tr("Você venceu ", "You defeated ") + trainer_name + "!");
				} else {
					battle_msg(_end, tr("Você perdeu para ", "You lost to ") + trainer_name + "...");
				}
				array_push(_end, { kind: "close" });
				start_queue(_end);
				break;

			case "close":
				phase = "outro";
				timer = 0;
				break;
		}
		break;

	case "menu": // 0 lutar, 1 mochila, 2 pokemon, 3 fugir
		if (_dx != 0) menu_index = floor(menu_index / 2) * 2 + ((_dx > 0) ? 1 : 0);
		if (_dy != 0) menu_index = (menu_index % 2) + ((_dy > 0) ? 2 : 0);
		if (_ok) {
			var _info = [];
			switch (menu_index) {
				case 0:
					if (battle_has_pp(player)) {
						phase = "moves";
					} else {
						start_queue(battle_turn(player, enemy, battle_struggle()));
					}
					break;
				case 1: battle_msg(_info, tr("A mochila está vazia!", "Your bag is empty!")); break;
				case 2: battle_msg(_info, tr("Você não tem outro pokémon!", "You have no other pokémon!")); break;
				case 3: battle_msg(_info, tr("Não dá pra fugir de uma batalha de treinador!", "There's no running from a trainer battle!")); break;
			}
			if (array_length(_info) > 0) start_queue(_info);
		}
		break;

	case "moves":
		var _target = move_index;
		if (_dx != 0) _target = floor(move_index / 2) * 2 + ((_dx > 0) ? 1 : 0);
		if (_dy != 0) _target = (move_index % 2) + ((_dy > 0) ? 2 : 0);
		if (_target < array_length(player.moves)) move_index = _target;

		if (_back) {
			phase = "menu";
		} else if (_ok) {
			if (player.moves[move_index].pp > 0) {
				start_queue(battle_turn(player, enemy, player.moves[move_index]));
			} else {
				var _no_pp = [];
				battle_msg(_no_pp, tr("Sem PP para esse golpe!", "There's no PP left for this move!"));
				start_queue(_no_pp);
			}
		}
		break;

	case "outro":
		timer++;
		if (timer >= 30) instance_destroy();
		break;
}
