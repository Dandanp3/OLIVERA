// ===== EDITE AQUI A BATALHA =====
// species e moves usam o nome da PokeAPI (minusculo, com hifen). Ex: "mr-mime", "close-combat"
// vale qualquer pokemon ate a 5a geraçao (1 a 649). A lista completa fica no scrPokeData
function battle_config() {
	return {
		trainer_name: "Leaf",

		player: {
			species: "lucario",
			level: 100,
			moves: ["aura-sphere", "flash-cannon", "extreme-speed", "swords-dance"]
		},

		enemy: {
			species: "luxray",
			level: 100,
			moves: ["thunderbolt", "crunch", "iron-tail", "thunder-wave"]
		}
	};
}

// IV sempre no maximo e EV ignorado
function battle_iv() { return 31; }
function battle_ev() { return 0; }

// sprites que ja estao no projeto. Os outros sao baixados da PokeAPI na hora da batalha (precisa de internet)
function battle_local_sprites() {
	return {
		lucario: { front: sLucarioFront, back: sLucarioBack },
		luxray: { front: sLuxrayFront, back: sLuxrayBack }
	};
}
