// cada filho reescreve essa estrutura
my_dialogue = [
	{
		text: {
			pt: "Olá, mundo!",
			en: "Hello, world!"
		}
	}
];

// cada frame do sprite idle é uma direção, então não anima (0 = olhando pra baixo)
image_speed = 0;
image_index = 0;

// alinha no bloco de 16x16, igual o player
x = floor(x / 16) * 16 + 8;
y = ceil(y / 16) * 16;

// quem esta mais embaixo na tela aparece na frente
depth = -y;

interact_distance = 24;