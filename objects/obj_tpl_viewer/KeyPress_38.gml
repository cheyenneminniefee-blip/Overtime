// UP — jump back 10 templates
if (array_length(global.templates) == 0) exit;
tpl_index = (tpl_index - 10 + array_length(global.templates)) % array_length(global.templates);
scr_tpl_viewer_show();
