event_inherited();

my_dialogue = [
	{
		text: {
			pt: "Oi! Eu sou a Leaf. Meu pokémon está doido pra lutar!",
			en: "Hi! I'm Leaf. My pokémon is itching for a fight!"
		}
	},
	{
		text: {
			pt: "Quer batalhar comigo?",
			en: "Want to battle me?"
		},
		choices: [
			{
				option_text: { pt: "Sim", en: "Yes" },
				action: function() {
					instance_create_depth(0, 0, -10000, oBattle);
				}
			},
			{
				option_text: { pt: "Não", en: "No" },
				action: noone
			}
		]
	}
];
