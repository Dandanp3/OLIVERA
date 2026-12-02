draw_set_color(c_black);
draw_rectangle(x_pos, y_pos, x_pos + box_width, y_pos + box_height, false);
draw_set_color(c_white);
draw_rectangle(x_pos, y_pos, x_pos + box_width, y_pos + box_height, true);

// Renderiza o texto principal no idioma correto
var _full_text = dialogue_data[page].text[$ global.lang];
pix_text_box(x_pos + 8, y_pos + 8, _full_text, box_width - 16, 14, floor(draw_char), c_white);

// Renderiza as opções de escolha no idioma correto
if (is_waiting_for_choice) {
    var _choice_y = y_pos - (array_length(choices) * 16) - 8;
    draw_sprite_ext(sPixel, 0, x_pos, _choice_y - 4, 96, array_length(choices) * 14 + 6, 0, c_black, 1);
    for (var i = 0; i < array_length(choices); i++) {
        var _prefix = (i == selected_choice) ? "> " : "  ";
        
        // Acessa o idioma dentro de option_text
        var _option_string = choices[i].option_text[$ global.lang];
        
        pix_text(x_pos + 8, _choice_y + (i * 14), _prefix + _option_string, c_white);
    }
}