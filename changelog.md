### v2.1
- Выровнена версия модуля в манифесте (`v2.1`, `versionCode=210`).
- Добавлен OpenAI-совместимый шлюз (`/v1/models`, `/v1/chat/completions`) с поддержкой SSE-стриминга.
- Добавлена распаковка сжатых пакетов `LINE_PKG` (`zlib` + `base64`) через `busybox gunzip`.
