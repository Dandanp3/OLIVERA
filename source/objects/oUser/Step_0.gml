// INPUT: a ultima direçao apertada tem prioridade
var _right = keyboard_check(vk_right) || keyboard_check(ord("D"));
var _left = keyboard_check(vk_left) || keyboard_check(ord("A"));
var _down = keyboard_check(vk_down) || keyboard_check(ord("S"));
var _up = keyboard_check(vk_up) || keyboard_check(ord("W"));

if (keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D"))) last_key = DIR.RIGHT;
if (keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A"))) last_key = DIR.LEFT;
if (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"))) last_key = DIR.DOWN;
if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"))) last_key = DIR.UP;

// mesma ordem do enum DIR: baixo, cima, esquerda, direita
var _held = [_down, _up, _left, _right];
var _input = -1;
if (_held[last_key]) {
	_input = last_key;
} else {
	for (var i = 0; i < 4; i++) {
		if (_held[i]) {
			_input = i;
			break;
		}
	}
}

// DECISAO: so escolhe o que fazer quando esta parado em cima de um bloco
if (!moving) {
	if (game_is_busy()) { // dialogo, dex ou batalha
		state = STATE.LOCKED;
	} else if (_input == -1) {
		state = STATE.IDLE;
		turn_timer = 0;
	} else {
		// parado e olhando pra outro lado: primeiro só vira
		if (state != STATE.WALK && _input != dir) {
			turn_timer = turn_delay;
		}
		dir = _input;
		
		if (turn_timer > 0) {
			turn_timer--;
			state = STATE.IDLE;
		} else {
			var _next_x = x + dir_x[dir] * grid_size;
			var _next_y = y + dir_y[dir] * grid_size;
			
			if (place_meeting(_next_x, _next_y, solids)) {
				state = STATE.IDLE; // bloco ocupado
			} else {
				target_x = _next_x;
				target_y = _next_y;
				moving = true;
				
				// correr ou andar é decidido a cada bloco
				running = keyboard_check(vk_shift);
				move_speed = running ? run_speed : walk_speed;
				state = STATE.WALK;
			}
		}
	}
}

// MOVIMENTO: desliza ate o proximo bloco, sem parar no meio
if (moving) {
	x += clamp(target_x - x, -move_speed, move_speed);
	y += clamp(target_y - y, -move_speed, move_speed);
	
	if (x == target_x && y == target_y) {
		moving = false;
	}
}

// SPRITE
switch (dir) {
	case DIR.DOWN: face = 0; break;
	case DIR.UP: face = 1; break;
	case DIR.LEFT: face = 2; image_xscale = 1; break;
	case DIR.RIGHT: face = 2; image_xscale = -1; break; // o sprite de lado olha pra esquerda
}

if (state == STATE.WALK) {
	sprite_index = running ? run_sprites[face] : walk_sprites[face];
	image_speed = running ? run_anim_speed : 1;
} else {
	sprite_index = sIdleM;
	image_speed = 0;
	image_index = face;
}

// quem esta mais embaixo na tela aparece na frente
depth = -y;
