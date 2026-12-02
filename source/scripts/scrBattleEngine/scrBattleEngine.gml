// Regras de batalha da 5a geraçao. Nada aqui desenha na tela:
// battle_turn() resolve o turno e devolve uma fila de eventos que o oBattle anima.
// Indices de status: 0 hp, 1 atk, 2 def, 3 sp.atk, 4 sp.def, 5 speed, 6 precisao, 7 evasao
// Categorias de golpe: 1 status, 2 fisico, 3 especial

// true se algo na tela deve travar o player
function game_is_busy() {
	return instance_exists(oBattle) || instance_exists(oDialogueManager) || (instance_exists(oDex) && oDex.is_open);
}

function tr(_pt, _en) {
	return (global.lang == "pt") ? _pt : _en;
}

// Status = floor((2*Base + IV + floor(EV/4)) * Nivel / 100) + 5   (HP: + Nivel + 10). Natureza neutra
function battle_calc_stat(_index, _base, _level) {
	var _core = floor((2 * _base + battle_iv() + floor(battle_ev() / 4)) * _level / 100);
	if (_index == 0) {
		return (_base == 1) ? 1 : _core + _level + 10; // base 1 = Shedinja
	}
	return _core + 5;
}

function battle_make_mon(_cfg, _is_player) {
	poke_data_init();
	var _data = global.pokedex[$ _cfg.species];
	if (_data == undefined) show_error("Pokemon nao encontrado: " + _cfg.species, true);

	var _stats = [];
	for (var i = 0; i < 6; i++) {
		array_push(_stats, battle_calc_stat(i, _data.base[i], _cfg.level));
	}

	var _moves = [];
	for (var i = 0; i < min(4, array_length(_cfg.moves)); i++) {
		var _move = global.movedex[$ _cfg.moves[i]];
		if (_move == undefined) show_error("Golpe nao encontrado: " + _cfg.moves[i], true);
		array_push(_moves, { data: _move, pp: _move.pp });
	}

	return {
		is_player: _is_player,
		species: _cfg.species,
		dex_id: _data.dex_id,
		name: _data.name,
		types: _data.types,
		level: _cfg.level,
		stats: _stats,
		hp: _stats[0],
		moves: _moves,
		stages: [0, 0, 0, 0, 0, 0, 0, 0],
		status: "",
		sleep_turns: 0,
		toxic_count: 0,
		flinched: false
	};
}

function battle_type_mult(_type, _def_types) {
	var _mult = 1;
	if (_type == "") return _mult; // Struggle nao tem tipo
	for (var i = 0; i < array_length(_def_types); i++) {
		var _factor = global.typechart[$ _type + ">" + _def_types[i]];
		if (_factor != undefined) _mult *= _factor;
	}
	return _mult;
}

function battle_has_type(_mon, _type) {
	for (var i = 0; i < array_length(_mon.types); i++) {
		if (_mon.types[i] == _type) return true;
	}
	return false;
}

function battle_stage_stat(_mon, _index, _stage) {
	if (_stage >= 0) return floor(_mon.stats[_index] * (2 + _stage) / 2);
	return floor(_mon.stats[_index] * 2 / (2 - _stage));
}

function battle_speed(_mon) {
	var _speed = battle_stage_stat(_mon, 5, _mon.stages[5]);
	return (_mon.status == "par") ? floor(_speed / 4) : _speed;
}

// Formula oficial. _roll vai de 85 a 100
function battle_damage(_atk, _def, _move, _crit, _roll) {
	var _a = (_move.cat == 2) ? 1 : 3;
	var _d = (_move.cat == 2) ? 2 : 4;
	var _stage_a = _atk.stages[_a];
	var _stage_d = _def.stages[_d];
	if (_crit) { // critico ignora o que prejudica o atacante
		_stage_a = max(0, _stage_a);
		_stage_d = min(0, _stage_d);
	}
	var _attack = max(1, battle_stage_stat(_atk, _a, _stage_a));
	var _defense = max(1, battle_stage_stat(_def, _d, _stage_d));

	var _dmg = floor(2 * _atk.level / 5 + 2);
	_dmg = floor(floor(_dmg * _move.power * _attack / _defense) / 50) + 2;
	if (_crit) _dmg *= 2;
	_dmg = floor(_dmg * _roll / 100);
	if (_move.type != "" && battle_has_type(_atk, _move.type)) _dmg = ceil(_dmg * 1.5 - 0.5); // STAB
	var _mult = battle_type_mult(_move.type, _def.types);
	_dmg = floor(_dmg * _mult);
	if (_atk.status == "brn" && _move.cat == 2) _dmg = floor(_dmg / 2);
	return (_mult == 0) ? 0 : max(1, _dmg);
}

// ---------- eventos ----------
function battle_msg(_q, _text) { array_push(_q, { kind: "msg", text: _text }); }

function battle_label(_mon) {
	return _mon.is_player ? _mon.name : _mon.name + tr(" inimigo", " (foe)");
}

function battle_set_hp(_q, _mon, _hp) {
	_mon.hp = clamp(_hp, 0, _mon.stats[0]);
	array_push(_q, { kind: "hp", is_player: _mon.is_player, hp: _mon.hp });
}

function battle_set_status(_q, _mon, _status) {
	_mon.status = _status;
	array_push(_q, { kind: "status", is_player: _mon.is_player, status: _status });
}

function battle_check_faint(_q, _mon) {
	if (_mon.hp > 0) return false;
	array_push(_q, { kind: "faint", is_player: _mon.is_player });
	battle_msg(_q, battle_label(_mon) + tr(" desmaiou!", " fainted!"));
	return true;
}

function battle_change_stage(_q, _mon, _index, _amount) {
	var _names = ["HP", tr("Ataque", "Attack"), tr("Defesa", "Defense"), tr("Ataque Esp.", "Sp. Atk"), tr("Defesa Esp.", "Sp. Def"), tr("Velocidade", "Speed"), tr("Precisão", "Accuracy"), tr("Evasão", "Evasion")];
	var _old = _mon.stages[_index];
	var _new = clamp(_old + _amount, -6, 6);
	_mon.stages[_index] = _new;
	var _start = _names[_index] + tr(" de ", " of ") + battle_label(_mon);
	if (_new == _old) {
		battle_msg(_q, _start + tr(" não muda mais!", " won't change anymore!"));
	} else if (_amount > 0) {
		battle_msg(_q, _start + ((_amount > 1) ? tr(" subiu muito!", " rose sharply!") : tr(" subiu!", " rose!")));
	} else {
		battle_msg(_q, _start + ((_amount < -1) ? tr(" caiu muito!", " harshly fell!") : tr(" caiu!", " fell!")));
	}
}

// devolve true se conseguiu aplicar
function battle_try_ailment(_q, _mon, _ailment) {
	if (_mon.hp <= 0 || _mon.status != "") return false;
	if (_ailment == "brn" && battle_has_type(_mon, "fire")) return false;
	if (_ailment == "frz" && battle_has_type(_mon, "ice")) return false;
	if ((_ailment == "psn" || _ailment == "tox") && (battle_has_type(_mon, "poison") || battle_has_type(_mon, "steel"))) return false;

	battle_set_status(_q, _mon, _ailment);
	var _text = "";
	switch (_ailment) {
		case "par": _text = tr(" foi paralisado!", " was paralyzed!"); break;
		case "brn": _text = tr(" foi queimado!", " was burned!"); break;
		case "frz": _text = tr(" congelou!", " was frozen solid!"); break;
		case "psn": _text = tr(" foi envenenado!", " was poisoned!"); break;
		case "tox": _text = tr(" foi gravemente envenenado!", " was badly poisoned!"); _mon.toxic_count = 0; break;
		case "slp": _text = tr(" dormiu!", " fell asleep!"); _mon.sleep_turns = irandom_range(1, 3); break;
	}
	battle_msg(_q, battle_label(_mon) + _text);
	return true;
}

// ---------- golpes ----------
function battle_struggle() {
	return {
		data: {
			id: "struggle", name: "Struggle", type: "", cat: 2, power: 50, acc: 0, pp: 1, prio: 0,
			ailment: "", ail_chance: 0, min_hits: 1, max_hits: 1, drain: 0, heal: 0, crit: 0,
			flinch: 0, stat_chance: 0, on_self: false, changes: []
		},
		pp: 1
	};
}

function battle_has_pp(_mon) {
	for (var i = 0; i < array_length(_mon.moves); i++) {
		if (_mon.moves[i].pp > 0) return true;
	}
	return false;
}

// Dano fixo: devolve -1 quando o golpe usa a formula normal
function battle_fixed_damage(_atk, _def, _move) {
	switch (_move.id) {
		case "seismic-toss": return _atk.level;
		case "night-shade": return _atk.level;
		case "sonic-boom": return 20;
		case "dragon-rage": return 40;
		case "super-fang": return max(1, floor(_def.hp / 2));
	}
	return -1;
}

// IA: normalmente escolhe o maior dano esperado, as vezes um golpe qualquer
function battle_ai_choose(_atk, _def) {
	if (!battle_has_pp(_atk)) return battle_struggle();
	var _best = undefined;
	var _best_score = -1;
	var _usable = [];
	for (var i = 0; i < array_length(_atk.moves); i++) {
		var _slot = _atk.moves[i];
		if (_slot.pp > 0) {
			array_push(_usable, _slot);
			var _score = 0;
			if (_slot.data.power > 0) {
				_score = battle_damage(_atk, _def, _slot.data, false, 92) * ((_slot.data.acc == 0) ? 100 : _slot.data.acc);
			}
			if (_score > _best_score) {
				_best_score = _score;
				_best = _slot;
			}
		}
	}
	return (irandom(99) < 80) ? _best : _usable[irandom(array_length(_usable) - 1)];
}

function battle_can_act(_q, _mon) {
	if (_mon.status == "slp") {
		if (_mon.sleep_turns > 0) {
			_mon.sleep_turns--;
			battle_msg(_q, battle_label(_mon) + tr(" está dormindo.", " is fast asleep."));
			return false;
		}
		battle_set_status(_q, _mon, "");
		battle_msg(_q, battle_label(_mon) + tr(" acordou!", " woke up!"));
	}
	if (_mon.status == "frz") {
		if (irandom(99) >= 20) {
			battle_msg(_q, battle_label(_mon) + tr(" está congelado!", " is frozen solid!"));
			return false;
		}
		battle_set_status(_q, _mon, "");
		battle_msg(_q, battle_label(_mon) + tr(" descongelou!", " thawed out!"));
	}
	if (_mon.flinched) {
		battle_msg(_q, battle_label(_mon) + tr(" recuou e não atacou!", " flinched!"));
		return false;
	}
	if (_mon.status == "par" && irandom(99) < 25) {
		battle_msg(_q, battle_label(_mon) + tr(" está paralisado e não se moveu!", " is paralyzed! It can't move!"));
		return false;
	}
	return true;
}

function battle_apply_changes(_q, _atk, _def, _move) {
	var _target = _move.on_self ? _atk : _def;
	if (_target.hp <= 0) return;
	for (var i = 0; i < array_length(_move.changes); i++) {
		var _change = _move.changes[i];
		battle_change_stage(_q, _target, _change[0], _change[1]);
	}
}

function battle_status_move(_q, _atk, _def, _move) {
	var _worked = false;
	if (_move.heal > 0 && _atk.hp < _atk.stats[0]) {
		battle_set_hp(_q, _atk, _atk.hp + floor(_atk.stats[0] * _move.heal / 100));
		battle_msg(_q, battle_label(_atk) + tr(" recuperou vida!", " regained health!"));
		_worked = true;
	}
	if (array_length(_move.changes) > 0) {
		battle_apply_changes(_q, _atk, _def, _move);
		_worked = true;
	}
	if (_move.ailment != "" && !_move.on_self) {
		// Thunder Wave respeita a imunidade de tipo
		var _immune = (_move.id == "thunder-wave") && (battle_type_mult(_move.type, _def.types) == 0);
		if (!_immune && battle_try_ailment(_q, _def, _move.ailment)) _worked = true;
	}
	if (!_worked) battle_msg(_q, tr("Mas falhou!", "But it failed!"));
}

function battle_use_move(_q, _atk, _def, _slot) {
	var _move = _slot.data;
	if (!battle_can_act(_q, _atk)) return;

	_slot.pp = max(0, _slot.pp - 1);
	battle_msg(_q, battle_label(_atk) + tr(" usou ", " used ") + _move.name + "!");

	// precisao (0 = nunca erra)
	if (_move.acc > 0) {
		var _stage = clamp(_atk.stages[6] - _def.stages[7], -6, 6);
		var _acc = _move.acc * ((_stage >= 0) ? (3 + _stage) / 3 : 3 / (3 - _stage));
		if (irandom(99) >= _acc) {
			battle_msg(_q, tr("Mas errou!", "But it missed!"));
			return;
		}
	}

	if (_move.cat == 1) {
		battle_status_move(_q, _atk, _def, _move);
		return;
	}

	var _mult = battle_type_mult(_move.type, _def.types);
	if (_mult == 0) {
		battle_msg(_q, tr("Não afeta ", "It doesn't affect ") + battle_label(_def) + "...");
		return;
	}
	var _fixed = battle_fixed_damage(_atk, _def, _move);
	if (_move.power <= 0 && _fixed < 0) {
		battle_msg(_q, tr("Mas falhou!", "But it failed!")); // golpe com regra especial nao programada
		return;
	}

	// quantos acertos (2 a 5: 35/35/15/15%)
	var _hits = _move.min_hits;
	if (_move.min_hits == 2 && _move.max_hits == 5) {
		var _r = irandom(99);
		_hits = (_r < 35) ? 2 : ((_r < 70) ? 3 : ((_r < 85) ? 4 : 5));
	}

	var _total = 0;
	var _done = 0;
	var _crit_odds = [16, 8, 4, 3, 2];
	while (_done < _hits && _def.hp > 0) {
		var _crit = false;
		if (_fixed < 0) {
			_crit = (_move.crit >= 5) || (irandom(_crit_odds[min(4, _move.crit)] - 1) == 0);
		}
		var _dmg = (_fixed >= 0) ? _fixed : battle_damage(_atk, _def, _move, _crit, irandom_range(85, 100));
		_dmg = min(_dmg, _def.hp);
		_total += _dmg;
		_done++;
		array_push(_q, { kind: "hit", is_player: _def.is_player, cat: _move.cat, power: _move.power });
		battle_set_hp(_q, _def, _def.hp - _dmg);
		if (_crit) battle_msg(_q, tr("Acerto crítico!", "A critical hit!"));
	}
	if (_fixed < 0) {
		if (_mult > 1) battle_msg(_q, tr("É super eficaz!", "It's super effective!"));
		if (_mult < 1) battle_msg(_q, tr("Não é muito eficaz...", "It's not very effective..."));
	}
	if (_hits > 1) battle_msg(_q, tr("Acertou ", "Hit ") + string(_done) + tr(" vez(es)!", " time(s)!"));

	// recuo e dreno
	if (_move.id == "struggle") {
		battle_set_hp(_q, _atk, _atk.hp - max(1, floor(_atk.stats[0] / 4)));
		battle_msg(_q, battle_label(_atk) + tr(" se feriu com o recuo!", " is hit with recoil!"));
	} else if (_move.drain < 0) {
		battle_set_hp(_q, _atk, _atk.hp - max(1, floor(_total * abs(_move.drain) / 100)));
		battle_msg(_q, battle_label(_atk) + tr(" se feriu com o recuo!", " is hit with recoil!"));
	} else if (_move.drain > 0) {
		battle_set_hp(_q, _atk, _atk.hp + max(1, floor(_total * _move.drain / 100)));
		battle_msg(_q, battle_label(_def) + tr(" teve a energia drenada!", " had its energy drained!"));
	}

	// efeitos extras
	if (_def.hp > 0) {
		if (_move.type == "fire" && _def.status == "frz") {
			battle_set_status(_q, _def, "");
			battle_msg(_q, battle_label(_def) + tr(" descongelou!", " thawed out!"));
		}
		if (_move.ailment != "" && irandom(99) < _move.ail_chance) battle_try_ailment(_q, _def, _move.ailment);
		if (irandom(99) < _move.flinch) _def.flinched = true;
	}
	if (_atk.hp > 0 && irandom(99) < _move.stat_chance) battle_apply_changes(_q, _atk, _def, _move);
}

function battle_end_of_turn(_q, _mon) {
	if (_mon.hp <= 0) return;
	var _max = _mon.stats[0];
	var _dmg = 0;
	if (_mon.status == "brn" || _mon.status == "psn") _dmg = max(1, floor(_max / 8));
	if (_mon.status == "tox") {
		_mon.toxic_count = min(15, _mon.toxic_count + 1);
		_dmg = max(1, floor(_max / 16)) * _mon.toxic_count;
	}
	if (_dmg > 0) {
		battle_msg(_q, battle_label(_mon) + ((_mon.status == "brn") ? tr(" sofreu com a queimadura!", " was hurt by its burn!") : tr(" sofreu com o veneno!", " was hurt by poison!")));
		battle_set_hp(_q, _mon, _mon.hp - _dmg);
	}
}

// Resolve um turno inteiro. Se alguem desmaiar, a fila termina com o evento "end"
function battle_turn(_player, _enemy, _player_slot) {
	var _q = [];
	var _enemy_slot = battle_ai_choose(_enemy, _player);

	var _player_first = (irandom(1) == 0); // empate de velocidade
	var _sp = battle_speed(_player);
	var _se = battle_speed(_enemy);
	if (_player_slot.data.prio != _enemy_slot.data.prio) {
		_player_first = (_player_slot.data.prio > _enemy_slot.data.prio);
	} else if (_sp != _se) {
		_player_first = (_sp > _se);
	}

	_player.flinched = false;
	_enemy.flinched = false;

	var _mons = _player_first ? [_player, _enemy] : [_enemy, _player];
	var _slots = _player_first ? [_player_slot, _enemy_slot] : [_enemy_slot, _player_slot];

	// passos 0 e 1: ataques. passos 2 e 3: dano de status
	for (var i = 0; i < 4; i++) {
		var _me = _mons[i % 2];
		var _other = _mons[1 - (i % 2)];
		if (i < 2) {
			battle_use_move(_q, _me, _other, _slots[i]);
		} else {
			battle_end_of_turn(_q, _me);
		}
		var _other_out = battle_check_faint(_q, _other);
		var _me_out = battle_check_faint(_q, _me);
		if (_other_out || _me_out) {
			var _loser = _other_out ? _other : _me;
			array_push(_q, { kind: "end", player_won: !_loser.is_player });
			return _q;
		}
	}
	return _q;
}
