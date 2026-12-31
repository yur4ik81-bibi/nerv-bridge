#!/system/bin/sh
# N.E.R.V. Bridge — супервизор (Android / Magisk / KernelSU / APatch)
MODDIR=${0%/*}

BB=""
for p in /data/adb/magisk/busybox /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox \
         /system/bin/busybox /system/xbin/busybox; do
  [ -x "$p" ] && BB="$p" && break
done
[ -z "$BB" ] && BB="$(command -v busybox 2>/dev/null)"
[ -z "$BB" ] && { log -t NERV "busybox not found"; exit 1; }

export PATH="/data/adb/magisk:/data/adb/ksu/bin:/data/adb/ap/bin:/system/bin:/system/xbin:$PATH"
umask 077

i=0
while [ "$(getprop sys.boot_completed)" != "1" ] || [ ! -d /data/media/0/Android ]; do
  "$BB" sleep 2
  i=$((i+1))
  [ $i -gt 300 ] && break
done

BASE_DIR="/data/media/0/line"
BACKUP_DIR="/data/media/0/nerv_backup"
NODE_DIR="$BASE_DIR/node"
TOKEN_FILE="$BASE_DIR/token.txt"
UPSTREAM_FILE="/data/adb/nerv_upstream.conf"
SUP_PID_FILE="/data/adb/nerv_sup.pid"
HTTPD_PID_FILE="/data/adb/nerv_httpd.pid"

mkdir -p "$BASE_DIR" "$NODE_DIR" "$BACKUP_DIR"
chown media_rw:media_rw "$NODE_DIR" "$BACKUP_DIR" 2>/dev/null
chmod 775 "$NODE_DIR" "$BACKUP_DIR" 2>/dev/null
chmod 755 "$BASE_DIR"

if [ -f "$BASE_DIR/upstream.conf" ] && [ ! -f "$UPSTREAM_FILE" ]; then
  "$BB" cp "$BASE_DIR/upstream.conf" "$UPSTREAM_FILE" 2>/dev/null
  "$BB" rm -f "$BASE_DIR/upstream.conf"
fi
if [ -f "$UPSTREAM_FILE" ]; then
  chown 0:0 "$UPSTREAM_FILE"
  chmod 600 "$UPSTREAM_FILE"
fi

if [ ! -s "$TOKEN_FILE" ]; then
  TOK=$("$BB" dd if=/dev/urandom bs=16 count=1 2>/dev/null \
        | "$BB" md5sum 2>/dev/null \
        | "$BB" awk '{print $1}')
  [ -z "$TOK" ] && TOK=$("$BB" date +%s 2>/dev/null | "$BB" md5sum | "$BB" awk '{print $1}')
  printf "%s" "$TOK" > "$TOKEN_FILE"
fi
chown 0:0 "$TOKEN_FILE"
chmod 600 "$TOKEN_FILE"

dumpsys deviceidle whitelist +com.termux      >/dev/null 2>&1
dumpsys deviceidle whitelist +com.termux.boot >/dev/null 2>&1

for pf in "$SUP_PID_FILE" "$HTTPD_PID_FILE"; do
  if [ -f "$pf" ]; then
    OLD_PID=$(cat "$pf" 2>/dev/null)
    [ -n "$OLD_PID" ] && [ -d "/proc/$OLD_PID" ] && kill "$OLD_PID" 2>/dev/null
    rm -f "$pf"
  fi
done
"$BB" sleep 1

"$BB" setsid sh -c '
  BB="$1"; MODDIR="$2"; SUP_PF="$3"; HTTPD_PF="$4"
  echo "$$" > "$SUP_PF" 2>/dev/null
  while true; do
    "$BB" httpd -f -p 127.0.0.1:8765 -h "$MODDIR/www" -c "$MODDIR/httpd.conf" >/dev/null 2>&1 &
    PID=$!
    echo "$PID" > "$HTTPD_PF" 2>/dev/null
    echo -1000 > "/proc/$PID/oom_score_adj" 2>/dev/null
    wait "$PID"
    "$BB" sleep 2
  done
' sh "$BB" "$MODDIR" "$SUP_PID_FILE" "$HTTPD_PID_FILE" </dev/null >/dev/null 2>&1 &
