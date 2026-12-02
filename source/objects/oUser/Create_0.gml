global.lang = "pt";

// State machine
enum STATE {
	IDLE,
	WALK,
	LOCKED
}

// direçoes do player
enum DIR {
	DOWN,
	UP,
	LEFT,
	RIGHT
}

state = STATE.IDLE;

// tudo que bloqueia o player
solids = [oWall, oNPCFather];

// MOVIMENTO POR BLOCO
grid_size = 16;
walk_speed = 1; // pixels por frame andando
run_speed = 2; // pixels por frame correndo (segurando Shift)
move_speed = walk_speed; // velocidade do passo atual
running = false;
moving = false; // true enquanto desliza de um bloco pro outro

// alinha no bloco (a origem do sprite fica no meio dos pes)
x = floor(x / grid_size) * grid_size + grid_size / 2;
y = ceil(y / grid_size) * grid_size;
target_x = x;
target_y = y;

// direçao atual e quanto cada direçao anda (mesma ordem do enum DIR)
dir = DIR.DOWN;
last_key = DIR.DOWN;
dir_x = [0, 0, -1, 1];
dir_y = [1, -1, 0, 0];

// toque rapido so vira o player, segurar faz andar (em frames)
turn_delay = 6;
turn_timer = 0;

// sprites de andar, na ordem do face
walk_sprites = [sDownM, sUpM, sSideM];

// sprites de correr, na mesma ordem (baixo, cima, lado)
// TODO: trocar pelos sprites de corrida quando existirem
run_sprites = [sDownM, sUpM, sSideM];
run_anim_speed = 2; // acelera a animaçao de andar; voltar pra 1 com os sprites novos

// variavel de rastreio de direçao
// 0 = baixo, 1 = cima, 2 = lado
face = 0;

// Instancia a Pokédex automaticamente e invis
if (!instance_exists(oDex)) {
    instance_create_depth(0, 0, -9999, oDex);
}