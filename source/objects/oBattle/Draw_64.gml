var _ink = make_color_rgb(64, 64, 72);
var _soft = make_color_rgb(208, 208, 200);
var _dark = make_color_rgb(40, 56, 72);

// entrada: a tela pisca antes de mostrar o campo
if (phase == "intro" && timer < 40) {
	var _flash = (timer > 32) ? 1 : abs(sin(timer / 40 * pi * 3));
	draw_sprite_ext(sPixel, 0, 0, 0, 320, 180, 0, c_black, _flash);
	exit;
}

// campo
var _slide = (phase == "intro") ? (90 - timer) * 5 : 0;
draw_sprite(sBattleBg, 0, 0, 0);
draw_sprite(sBattleBaseEnemy, 0, enemy_x - _slide, enemy_y);
draw_sprite(sBattleBasePlayer, 0, player_x + _slide, player_y);

// pokemons (ao desmaiar o sprite desce e some no chao)
if (img_enemy.ready && scale_enemy > 0 && drop_enemy < 80 && floor(blink_enemy / 4) % 2 == 0) {
	draw_sprite_part_ext(img_enemy.spr, 0, 0, 0, 96, (drop_enemy > 0) ? 80 - drop_enemy : 96, enemy_x - 48 * scale_enemy, enemy_y - 80 * scale_enemy + drop_enemy, scale_enemy, scale_enemy, c_white, 1);
}
if (img_player.ready && scale_player > 0 && drop_player < 80 && floor(blink_player / 4) % 2 == 0) {
	draw_sprite_part_ext(img_player.spr, 0, 0, 0, 96, (drop_player > 0) ? 80 - drop_player : 96, player_x - 48 * scale_player, player_y - 80 * scale_player + drop_player, scale_player, scale_player, c_white, 1);
}
if (vfx_sprite != -1) draw_sprite(vfx_sprite, vfx_frame, vfx_x, vfx_y);

// caixas de vida
for (var i = 0; i < 2; i++) {
	var _mon = (i == 0) ? enemy : player;
	var _scale = (i == 0) ? scale_enemy : scale_player;
	if (_scale < 1) continue;
	var _hp = (i == 0) ? show_hp_enemy : show_hp_player;
	var _status = (i == 0) ? show_status_enemy : show_status_player;
	var _x = (i == 0) ? 8 : 202;
	var _y = (i == 0) ? 12 : 88;

	draw_sprite((i == 0) ? sBattleBoxEnemy : sBattleBoxPlayer, 0, _x, _y);
	pix_text(_x + 8, _y + 3, _mon.name, _ink, _soft);
	var _lv = tr("Nv", "Lv") + string(_mon.level);
	pix_text(_x + 103 - pix_width(_lv), _y + 3, _lv, _ink, _soft);

	var _pct = _hp / _mon.stats[0];
	var _color = make_color_rgb(80, 208, 104);
	if (_pct <= 0.5) _color = make_color_rgb(248, 192, 40);
	if (_pct <= 0.2) _color = make_color_rgb(240, 80, 56);
	if (_hp > 0) draw_sprite_ext(sPixel, 0, _x + 53, _y + 18, max(1, round(48 * _pct)), 3, 0, _color, 1);

	if (_status != "") {
		var _tag = tr("ENV", "PSN");
		var _tag_color = make_color_rgb(168, 88, 176);
		if (_status == "par") { _tag = "PAR"; _tag_color = make_color_rgb(200, 160, 24); }
		if (_status == "brn") { _tag = tr("QUE", "BRN"); _tag_color = make_color_rgb(224, 96, 64); }
		if (_status == "frz") { _tag = tr("CON", "FRZ"); _tag_color = make_color_rgb(80, 160, 208); }
		if (_status == "slp") { _tag = tr("DOR", "SLP"); _tag_color = make_color_rgb(128, 128, 144); }
		draw_sprite_ext(sPixel, 0, _x + 8, _y + 15, 21, 9, 0, _tag_color, 1);
		pix_text(_x + 10, _y + 14, _tag, c_white);
	}
	if (_mon.is_player) {
		var _num = string(ceil(_hp)) + "/" + string(_mon.stats[0]);
		pix_text(_x + 103 - pix_width(_num), _y + 24, _num, _ink, _soft);
	}
}

// parte de baixo: texto, menu ou golpes
if (phase == "moves") {
	draw_sprite(sBattleMoves, 0, 0, 132);
	for (var i = 0; i < array_length(player.moves); i++) {
		var _mx = 20 + (i % 2) * 102;
		var _my = 141 + floor(i / 2) * 16;
		pix_text(_mx, _my, player.moves[i].data.name, _ink, _soft);
		if (i == move_index) draw_sprite(sBattleCursor, 0, _mx - 9, _my + 2);
	}
	var _slot = player.moves[move_index];
	pix_text(240, 141, "PP " + string(_slot.pp) + "/" + string(_slot.data.pp), (_slot.pp > 0) ? _ink : c_red, _soft);
	pix_text(240, 157, type_name(_slot.data.type), _ink, _soft);
} else {
	draw_sprite(sBattleText, 0, 0, 132);
	if (phase == "menu") {
		pix_text_box(14, 141, tr("O que ", "What will ") + player.name + tr(" vai fazer?", " do?"), 150, 15, 999, c_white, _dark);
		draw_sprite(sBattleMenu, 0, 180, 132);
		var _labels = [tr("LUTAR", "FIGHT"), tr("MOCHILA", "BAG"), "POKéMON", tr("FUGIR", "RUN")];
		for (var i = 0; i < 4; i++) {
			var _bx = 200 + (i % 2) * 60;
			var _by = 141 + floor(i / 2) * 16;
			pix_text(_bx, _by, _labels[i], _ink, _soft);
			if (i == menu_index) draw_sprite(sBattleCursor, 0, _bx - 9, _by + 2);
		}
	} else if (phase != "intro") {
		pix_text_box(14, 141, text, 292, 15, text_shown, c_white, _dark);
	}
}

if (phase == "outro") draw_sprite_ext(sPixel, 0, 0, 0, 320, 180, 0, c_black, timer / 30);
