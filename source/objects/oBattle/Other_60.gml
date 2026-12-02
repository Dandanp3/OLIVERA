// sprite baixado da PokeAPI terminou de carregar (status negativo = sem internet)
var _id = async_load[? "id"];
var _loaded = async_load[? "status"] >= 0;
if (img_player.remote && img_player.spr == _id) img_player.ready = _loaded;
if (img_enemy.remote && img_enemy.spr == _id) img_enemy.ready = _loaded;
