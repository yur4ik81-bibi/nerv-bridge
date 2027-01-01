#!/system/bin/sh
API="${0%/*}/cgi-bin/api"
[ -x "$API" ] && exec "$API"
printf "Status: 500\r\nContent-Type: text/plain\r\nConnection: close\r\n\r\napi not found"
