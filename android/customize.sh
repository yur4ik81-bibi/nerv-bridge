#!/system/bin/sh
ui_print "- Установка модуля Н.Е.Р.В. (Мост LINE v2.1)..."
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/www/index.cgi" 0 0 0755
set_perm "$MODPATH/www/cgi-bin/api" 0 0 0755
ui_print "- Права доступа настроены"
