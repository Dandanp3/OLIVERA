// Texto com a fonte pixel do projeto (sPixFont, 5x7 com acentos)
function pix_width(_text) {
	pix_font_init();
	var _w = 0;
	for (var i = 1; i <= string_length(_text); i++) {
		var _index = global.pix_index[$ string_char_at(_text, i)];
		_w += (_index == undefined) ? 4 : global.pix_widths[_index] + 1;
	}
	return _w;
}

function pix_text(_x, _y, _text, _color, _shadow = -1) {
	pix_font_init();
	for (var i = 1; i <= string_length(_text); i++) {
		var _index = global.pix_index[$ string_char_at(_text, i)];
		if (_index == undefined) {
			_x += 4; // espaço
		} else {
			if (_shadow != -1) {
				draw_sprite_ext(sPixFont, _index, _x + 1, _y + 1, 1, 1, 0, _shadow, 1);
			}
			draw_sprite_ext(sPixFont, _index, _x, _y, 1, 1, 0, _color, 1);
			_x += global.pix_widths[_index] + 1;
		}
	}
}

// Quebra o texto em linhas que cabem em _width
function pix_wrap(_text, _width) {
	var _lines = [];
	var _line = "";
	var _words = string_split(_text, " ");
	for (var i = 0; i < array_length(_words); i++) {
		var _try = (_line == "") ? _words[i] : _line + " " + _words[i];
		if (_line != "" && pix_width(_try) > _width) {
			array_push(_lines, _line);
			_line = _words[i];
		} else {
			_line = _try;
		}
	}
	array_push(_lines, _line);
	return _lines;
}

// Desenha com quebra de linha, mostrando so os primeiros _count caracteres
function pix_text_box(_x, _y, _text, _width, _line_height, _count, _color, _shadow = -1) {
	var _lines = pix_wrap(_text, _width);
	for (var i = 0; i < array_length(_lines); i++) {
		if (_count > 0) pix_text(_x, _y + i * _line_height, string_copy(_lines[i], 1, floor(_count)), _color, _shadow);
		_count -= string_length(_lines[i]) + 1;
	}
}

// Tabela da fonte: caractere -> frame do sPixFont e largura de cada frame
function pix_font_init() {
	if (variable_global_exists("pix_index")) return;
	var _chars = "!\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~áÁàÀâÂãÃéÉêÊíÍóÓôÔõÕúÚüÜçÇñÑ";
	global.pix_widths = [1, 3, 5, 5, 5, 5, 3, 3, 3, 5, 5, 3, 5, 2, 5, 5, 3, 5, 5, 5, 5, 5, 5, 5, 5, 1, 2, 4, 5, 4, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 3, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 4, 5, 4, 5, 5, 3, 5, 5, 5, 5, 5, 4, 5, 5, 3, 4, 4, 3, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 3, 1, 3, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 3, 3, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5];
	global.pix_index = {};
	for (var i = 1; i <= string_length(_chars); i++) {
		global.pix_index[$ string_char_at(_chars, i)] = i - 1;
	}
}
