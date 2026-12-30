# nerv-bridge

Автономный root-модуль для Android (Magisk / KernelSU / APatch), разворачивающий локальный HTTP/CGI-мост и OpenAI-совместимый API-шлюз на `127.0.0.1:8765` без внешних зависимостей (исключительно на встроенном `busybox` и `/system/bin/sh`).

## Основные возможности
1. **Локальный RPC-интерфейс (`POST /cgi-bin/api`):**
   - `action: "exec"` — выполнение команд в `/system/bin/sh` с таймаутом 20 секунд; поддержка сжатых пакетов `LINE_PKG:<base64(zlib)>`.
   - `action: "memory"` — сборка состояния локального узла (`core_mini.md`, `device.txt`, `network.txt`, `settings.txt`).
   - `action: "backup"` — создание архива `.tar.gz` рабочего каталога в резервную папку.
2. **OpenAI-совместимый API (`/v1/models`, `/v1/chat/completions`):**
   - Поддержка обычных JSON-ответов и потоковой передачи SSE (`"stream": true`).
   - Проксирование запросов во внешний LLM-апстрим при наличии `/data/media/0/line/upstream.conf` (`UPSTREAM_URL` и `UPSTREAM_KEY`) или автономный локальный ответ `nerv-local`.
3. **Защита и живучесть:**
   - Привязка строго к локальному интерфейсу `127.0.0.1:8765`.
   - Защита процесса `busybox httpd` от выгрузки ядром (`oom_score_adj = -1000`).
   - Опциональная авторизация по токену из `/data/media/0/line/token.txt` (`Authorization: Bearer` / `X-Nerv-Token`).
