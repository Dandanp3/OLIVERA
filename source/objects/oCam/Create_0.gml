// referencia ao viewport 0
cam = view_camera[0];

// larg e alt da cam (320x180)
cam_width = camera_get_view_width(cam);
cam_height = camera_get_view_height(cam);

follow = oUser;

// vel de suavização, quanto menor, mais suave a camera
// 1 = instantaneo
spd = 0.1;

// posição real da camera (com casas decimais)
cam_x = camera_get_view_x(cam);
cam_y = camera_get_view_y(cam);

// quantos pixels de tela cada pixel do jogo ocupa (1280 / 320 = 4)
pixel_scale = view_wport[0] / cam_width;