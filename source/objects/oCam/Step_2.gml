// so executa se o jogador existir na tela
if (instance_exists(follow)) {
	// define o alvo (centro do jogador/tela)
	// subtraindo metade da largura/altura da câmera para alinhar o centro da tela com o X/Y 
	var _x_to = follow.x - (cam_width / 2);
	var _y_to = follow.y - (cam_height / 2)
	
	// trava a camera no limite da room
	_x_to = clamp(_x_to, 0, room_width - cam_width)
	_y_to = clamp(_y_to, 0, room_height - cam_height)
	
	// movendo a cam ate o alvo
	cam_x = lerp(cam_x, _x_to, spd);
	cam_y = lerp(cam_y, _y_to, spd);
	
	// aplica a posiçao alinhada ao pixel da tela, pra imagem nao tremer nem borrar
	camera_set_view_pos(cam, round(cam_x * pixel_scale) / pixel_scale, round(cam_y * pixel_scale) / pixel_scale);
}
