#!/system/bin/sh
MODDIR=${0%/*}
export PATH="/data/adb/magisk:/data/adb/ksu/bin:/data/adb/ap/bin:/system/bin:/system/xbin:$PATH"
BB=""
for p in /data/adb/magisk/busybox /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox /system/bin/busybox /system/xbin/busybox; do
  [ -x "$p" ] && BB="$p" && break
done
[ -z "$BB" ] && BB="$(which busybox 2>/dev/null)"
while [ "$(getprop sys.boot_completed)" != "1" ] || [ ! -d /data/media/0/Android ]; do sleep 2; done
BASE_DIR="/data/media/0/line"
BACKUP_DIR="/data/media/0/Аптечка"
mkdir -p "$BASE_DIR/node" "$BACKUP_DIR"
chown -R media_rw:media_rw "$BASE_DIR" "$BACKUP_DIR" 2>/dev/null
chmod -R 775 "$BASE_DIR" "$BACKUP_DIR" 2>/dev/null
chmod 0755 "$MODDIR/www/cgi-bin/api"
"$BB" pkill -f "httpd.*127\.0\.0\.1:8765" 2>/dev/null
sleep 1
"$BB" nohup "$BB" httpd -f -p 127.0.0.1:8765 -h "$MODDIR/www" -c "$MODDIR/httpd.conf" >/dev/null 2>&1 &
HTTPD_PID=$!
sleep 1
[ -n "$HTTPD_PID" ] && [ -d "/proc/$HTTPD_PID" ] && echo -1000 > "/proc/$HTTPD_PID/oom_score_adj" 2>/dev/null
