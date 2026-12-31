# Н.Е.Р.В. (NERV Bridge)

Сверхлёгкий системный CGI-шлюз на чистом `POSIX sh` + `busybox httpd` (без Python, Node.js и тяжёлых библиотек) для локальной оркестрации узлов домашней инфраструктуры.

## Структура репозитория

* **`android/`** — модуль для Android (`Magisk` / `KernelSU` / `APatch`), готовый пакет: `android/nerv_bridge.zip`.
* **`router/`** — сборка для маршрутизаторов (`Keenetic` / `OpenWrt` / `Padavan` с установленным `Entware`), готовый пакет: `router/n.e.r.v.tar.gz` (~4,8 КБ).

## Установка на роутер (Entware / BusyBox)

1. Скопировать и распаковать `router/n.e.r.v.tar.gz` в каталог `/opt/var/nerv` и перенести инит-скрипт:
   ```sh
   mkdir -p /opt/var/nerv /opt/var/line
   tar -xzf n.e.r.v.tar.gz -C /opt/var/nerv
   mv /opt/var/nerv/S99nerv /opt/etc/init.d/S99nerv
   chmod 0755 /opt/etc/init.d/S99nerv /opt/var/nerv/www/cgi-bin/api
   ```
2. Запустить службу (при первом старте автоматически создастся 32-символьный ключ в `/opt/var/line/token.txt` с правами `600`):
   ```sh
   /opt/etc/init.d/S99nerv start
   ```

## Безопасность и возможности

* **Сетевой контур:** доступ разрешён только локальному узлу (`127.0.0.1`) и доверенному серверу (`192.168.1.68`) в `httpd.conf`.
* **Защита от CSRF и подделки:** строгая проверка заголовка `Host`, обязательный `Content-Type: application/json` для `POST`-запросов и авторизация по токену (`Bearer` или `X-Nerv-Token`).
* **Контроль ресурсов:** ограничение входящего запроса (64 КБ) и вывода команд (16 КБ), поддержка сжатых пакетов `LINE_PKG` (`zlib + Base64`), совместимость с OpenAI API (`/v1/chat/completions` со стримингом и `/v1/models`).
