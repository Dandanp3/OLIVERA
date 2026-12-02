// pokemons e treinadora vem do scrBattleConfig
randomize();
var _cfg = battle_config();
trainer_name = _cfg.trainer_name;
player = battle_make_mon(_cfg.player, true);
enemy = battle_make_mon(_cfg.enemy, false);

// o que aparece na tela (a vida desce aos poucos)
show_hp_player = player.hp;
show_hp_enemy = enemy.hp;
show_status_player = "";
show_status_enemy = "";
drop_player = 0; // animaçao de desmaiar
drop_enemy = 0;
scale_player = 0; // animaçao de sair da pokebola
scale_enemy = 0;
blink_player = 0;
blink_enemy = 0;

// sprites: usa os do projeto ou baixa da PokeAPI
load_sprite = function(_mon, _side) {
	var _local = battle_local_sprites();
	var _found = _local[$ _mon.species];
	if (_found != undefined) {
		return { spr: (_side == "back") ? _found.back : _found.front, ready: true, remote: false };
	}
	http_set_request_crossorigin("anonymous"); // necessario no HTML5
	var _url = "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/versions/generation-v/black-white/";
	if (_side == "back") _url += "back/";
	return { spr: sprite_add(_url + string(_mon.dex_id) + ".png", 1, false, false, 48, 80), ready: false, remote: true };
};
img_player = load_sprite(player, "back");
img_enemy = load_sprite(enemy, "front");

// fluxo: intro -> events -> menu -> moves -> events ... -> outro
phase = "intro";
timer = 0;
menu_index = 0;
move_index = 0;

vfx_sprite = -1;
vfx_frame = 0;
vfx_x = 0;
vfx_y = 0;

// posiçao dos pes de cada pokemon
enemy_x = 236;
enemy_y = 74;
player_x = 84;
player_y = 133;

queue = [];
queue_pos = 0;
event_timer = 0;
text = "";
text_shown = 0;

start_queue = function(_events) {
	queue = _events;
	queue_pos = 0;
	event_timer = 0;
	phase = "events";
};

next_event = function() {
	queue_pos++;
	event_timer = 0;
};

battle_msg(queue, trainer_name + tr(" quer batalhar!", " would like to battle!"));
array_push(queue, { kind: "send", is_player: false });
battle_msg(queue, trainer_name + tr(" enviou ", " sent out ") + enemy.name + "!");
array_push(queue, { kind: "send", is_player: true });
battle_msg(queue, tr("Vai, ", "Go! ") + player.name + "!");
