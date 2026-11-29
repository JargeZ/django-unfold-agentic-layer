<div align="center">

### Ваша админка Django Unfold — уже готовый MCP-сервер

**Одно Django-приложение — и AI-агенты работают со всеми вашими моделями, экшенами и правами. Out of the box.**

[![PyPI](https://img.shields.io/pypi/v/django-unfold-agentic-layer?style=flat-square)](https://pypi.org/project/django-unfold-agentic-layer/)
[![Python](https://img.shields.io/pypi/pyversions/django-unfold-agentic-layer?style=flat-square)](https://pypi.org/project/django-unfold-agentic-layer/)
[![Last commit](https://img.shields.io/github/last-commit/JargeZ/django-unfold-agentic-layer?style=flat-square)](https://github.com/JargeZ/django-unfold-agentic-layer/commits/main)
[![Stars](https://img.shields.io/github/stars/JargeZ/django-unfold-agentic-layer?style=flat-square)](https://github.com/JargeZ/django-unfold-agentic-layer/stargazers)
[![Issues](https://img.shields.io/github/issues/JargeZ/django-unfold-agentic-layer?style=flat-square)](https://github.com/JargeZ/django-unfold-agentic-layer/issues)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen?style=flat-square)](https://github.com/JargeZ/django-unfold-agentic-layer/pulls)
<br>
[![Django](https://img.shields.io/badge/Django-5.0+-092E20?style=flat-square&logo=django&logoColor=white)](https://www.djangoproject.com/)
[![Unfold](https://img.shields.io/badge/Unfold-0.91+-6366f1?style=flat-square)](https://unfoldadmin.com)
[![MCP](https://img.shields.io/badge/MCP-Streamable_HTTP-4f46e5?style=flat-square)](https://modelcontextprotocol.io)
[![Claude Code](https://img.shields.io/badge/Claude_Code-ready-D97757?style=flat-square&logo=anthropic&logoColor=white)](https://code.claude.com)

[English](README.md) · **Русский**

</div>

---

> [!WARNING]
> **Эксперимент. Пока не рекомендуется для продакшена.** Проект — эксперимент с большой долей вайб ~~кодинга~~ инженеринга. API и поведение могут меняться.
> А вот тестирование очень приветствуется — если что-то сломалось, [заведите issue](https://github.com/JargeZ/django-unfold-agentic-layer/issues)!

## Демо

Попробуйте на демо-админке Unfold: <https://django-formula-admin-agentic.fly.dev/admin/> (логин `demo` / `demo`).

```bash
claude mcp add --transport http unfold-mcp-demo "https://django-formula-admin-agentic.fly.dev/mcp/"
```

Затем в Claude Code выполните `/mcp`, выберите **Authenticate** и войдите как `demo` / `demo`. Подробнее о демо: [JargeZ/formula](https://github.com/JargeZ/formula#readme).

## Что это

Вы уже описали свои данные в админке: модели, `list_filter`, поиск, формы, экшены, права.
Это приложение отдаёт всё это Claude, Cursor или любому другому MCP-клиенту. Без написания инструментов и отдельного API.

Добавляете в `INSTALLED_APPS`, подключаете `urls.py` — и ваш проект отдаёт MCP-эндпоинт `/mcp`.
Без отдельного процесса, работает и под WSGI, и под ASGI.

- **Ваша админка вживую** — каждая зарегистрированная модель становится MCP-ресурсами (объект + список с вашими `list_filter`/поиском) и инструментами `create`/`update`/`delete`
- **Все ваши экшены** — каждый экшен админки и Unfold становится инструментом, его форма — параметрами
- **Ваши права** — агент видит и делает ровно то, что может его пользователь в админке; валидация идёт через форму модели
- **Стандартный MCP OAuth** — клиенты логинятся через ваш вход в админку + страницу подтверждения, только активные staff-пользователи
- **Документация Unfold для агентов** — 25 инструментов с официальной документацией Django Unfold, агенты перестают выдумывать настройки и импорты

## Установка

**Требования:** Python 3.13+, Django 5.2+, `django-unfold` 0.111+.

**1. Установите пакет** из git:

```bash
# uv
uv add "django-unfold-agentic-layer @ git+https://github.com/JargeZ/django-unfold-agentic-layer.git#subdirectory=packages/django-unfold-agentic-layer"

# poetry
poetry add "git+https://github.com/JargeZ/django-unfold-agentic-layer.git#subdirectory=packages/django-unfold-agentic-layer"
```

Зафиксировать ветку, тег или коммит: `.git@<ref>#subdirectory=…`.

**2. Добавьте в `settings.py`:**

```python
INSTALLED_APPS = [
    "unfold",  # до django.contrib.admin
    "django.contrib.admin",
    "django.contrib.auth",  # обязательно: /mcp аутентифицирует staff-пользователей
    "django.contrib.contenttypes",
    "django.contrib.sessions",  # обязательно: вход в админку в OAuth-флоу
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "django_unfold_agentic_layer",  # именно эта строка
    # ваши приложения
]
```

В `MIDDLEWARE` должны быть `SessionMiddleware` и `AuthenticationMiddleware` (в любом проекте с админкой они уже есть).

**3. Подключите URL** в корневом `urls.py` проекта:

```python
from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path("admin/", admin.site.urls),
    path("", include("django_unfold_agentic_layer.urls")),  # → /mcp, /mcp/…
]
```

> [!NOTE]
> Все маршруты приложения живут под `mcp/` и не пересекаются с вашими (например, django-oauth-toolkit на `/o/`).
> Нужен префикс? `path("agent/", include(...))` даст `/agent/mcp`.

**4. Примените миграции** (OAuth-клиенты и хэши токенов хранятся в собственных таблицах приложения):

```bash
python manage.py migrate
```

## Подключение клиентов

Клиенты логинятся сами через стандартный MCP OAuth: в браузере открывается вход в вашу админку, затем страница подтверждения.

**Claude Code**

```bash
claude mcp add --transport http unfold https://your-project.example/mcp
# затем в Claude Code: /mcp → unfold → Authenticate
```

**Cursor** — `.cursor/mcp.json`:

```json
{
  "mcpServers": {
    "unfold": { "url": "https://your-project.example/mcp" }
  }
}
```

**MCP Inspector** — для отладки:

```bash
npx @modelcontextprotocol/inspector
# Transport: Streamable HTTP, URL: http://localhost:8000/mcp
```

> [!TIP]
> Локальная разработка без OAuth — работает только при `DEBUG = True`:
>
> ```python
> UNFOLD_AGENTIC_LAYER_UNAUTHORIZED = True
> ```
>
> Запросы без токена выполняются от первого активного суперпользователя; фильтрация по правам при этом сохраняется.
>
> Каждый такой запрос пишет warning в лог (`django_unfold_agentic_layer.mcp`), а запрос не с loopback-адреса — ещё один.
> Кроме того, при старте приложение один раз пишет warning (`django_unfold_agentic_layer.config`): gunicorn и uvicorn не запускают system checks.

### HTTPS и reverse proxy

MCP OAuth требует `https` (обычный `http` работает только на `localhost`/`127.0.0.1`). Все OAuth-URL
строятся из входящего запроса стандартным `request.build_absolute_uri()` Django, поэтому за
TLS-терминирующим прокси (nginx, Traefik, балансировщик PaaS) сообщите Django исходную схему — той же
настройкой, на которую уже опираются админка и CSRF:

```python
# settings.py — только если прокси выставляет этот заголовок и вырезает его из клиентских запросов
SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")
USE_X_FORWARDED_HOST = True  # только если прокси переписывает Host
```

Без этого OAuth-эндпоинты отвечают `500` с `"error": "server_error"` и описанием именно этого
исправления, а не раздают нерабочие `http://` URL.

## Что получает агент

| Примитив | Пример | Что делает |
|---|---|---|
| Инструменты документации | `unfold_filters`, `unfold_search_docs` | Документация Django Unfold, включая все сторонние интеграции |
| Ресурс объекта | `dj-admin://blog/blogpost/42/` | Поля объекта в JSON + Markdown; FK/M2M — ссылками (до 100 на M2M-поле, с пометкой, если их больше) |
| Ресурс списка | `dj-admin://blog/blogpost/{?params}` | Ваши параметры `list_filter`/поиска, `limit`/`offset`/`order_by` |
| Инструменты | `create_blog_blogpost`, `update_blog_blogpost` | Через форму админки; ошибки возвращаются по полям |
| Инструмент | `delete_blog_blogpost` | Запрашивает подтверждение перед удалением |
| Инструменты экшенов | `run_blog_blogpost_publish_posts` | Все экшены админки/Unfold (bulk, list, row, detail) с их формами; `DANGER` запрашивают подтверждение |

По умолчанию пользователи и группы **не** доступны (настройка `MODELS`) — включайте их осознанно.
Всё проходит через собственные проверки админки `has_*_permission` на каждый запрос — агент не видит и не делает того,
чего его пользователь не может сделать в админке прямо сейчас; выдача или отзыв права применяются со следующего вызова.
Запись идёт так же, как в самих view админки: те же хуки `save_model`/`save_related`/`delete_model` в той же транзакции,
те же записи истории (в «Истории» объекта видно, что изменил агент и от какого пользователя), а удаление отклоняется,
если каскад задел бы объекты, которые пользователь удалять не вправе.

> [!IMPORTANT]
> Агент получает **ровно** права админки — вместе с её слабыми местами. Перед подключением агентов проверьте, что
> пользователь может сделать в браузере: actions без `permissions=` доступны пользователям только с view; `UserAdmin`
> разрешает любому с `change_user` поставить `is_superuser`; объектные права (например, django-guardian) работают, только
> если их проверяют ваши `get_queryset` и actions. Запустите `manage.py check --deploy` — он предупредит, если
> подтверждения не общие для всех workers.

## Доступ и сессии

- На странице подтверждения пользователь выбирает **scopes** логина поверх своих прав: `mcp:read` (ресурсы, выдаётся всегда), `mcp:write` (инструменты create/update и экшены) и `mcp:destructive` (инструменты delete и `DANGER`-экшены). Инструменты вне scopes даже не попадают в список, а каждый вызов перепроверяет свой scope.
- Войти могут только активные **staff**-пользователи с правом **`django_unfold_agentic_layer.use_mcp`** («Can use the admin through MCP» — выдаётся пользователю или группе; у суперпользователей есть всегда); `is_active`/`is_staff` и право перепроверяются на каждом запросе — снятие staff или права сразу отзывает токены. `REQUIRED_PERMISSION = False` пускает всех активных staff.
- Смена пароля пользователя отзывает его MCP-токены — так же, как Django разлогинивает его браузерные сессии (session auth hash; `SECRET_KEY_FALLBACKS` сохраняет их, пока старый ключ в нём).
- Страница входа (consent) проходит через `admin.site.admin_view`, поэтому действует `has_permission` вашего admin site — 2FA или IP-правила кастомного сайта защищают вход в MCP так же, как саму админку.
- Страница подтверждения показывает, куда уйдёт код, и предупреждает о том, что нельзя проверить: адрес не на вашем компьютере, собственная схема приложения (`cursor://`), имя клиента, которое он выбрал сам, — а суперпользователю советует завести отдельного пользователя с меньшими правами.
- Сессионная cookie Django **не** аутентифицирует `/mcp` — только `Bearer`-токен.
- Логин живёт `SESSION_TTL` (по умолчанию 1 день), refresh-токенов нет.
- Код авторизации одноразовый; повторное предъявление отзывает и выданный по нему токен (RFC 6749 §4.1.2).
- Клиенты и токены видны в админке — удаление = отзыв. Удалённый клиент увидит страницу с просьбой сбросить сохранённую
  авторизацию в MCP-клиенте (Claude Code: `/mcp` → сервер → Clear authentication) и подключиться заново.

## Настройки

Все необязательные — словарь `UNFOLD_AGENTIC_LAYER`, тот же паттерн переопределения, что у `UNFOLD` в самом Unfold:

```python
from datetime import timedelta

UNFOLD_AGENTIC_LAYER = {
    "SESSION_TTL": timedelta(hours=8),  # время жизни MCP-логина, по умолчанию 1 день
    # Алиас из CACHES, где хранятся уже принятые подтверждения опасных инструментов, —
    # чтобы одно подтверждение нельзя было переиграть в несколько запусков. По умолчанию
    # "default"; при нескольких воркерах нужен общий бэкенд (Redis, БД, Memcached), не LocMem.
    "CONFIRMATION_CACHE": "default",
    # MCP доступен только пользователям с правом use_mcp (суперпользователям всегда). По умолчанию True.
    "REQUIRED_PERMISSION": True,
    # Какие модели админки видны через MCP: записи "app_label" или "app_label.model".
    # INCLUDE None — все; EXCLUDE None — ваша модель пользователя и auth.group (чтобы агент
    # не мог выдать себе права); [] — ничего не исключать.
    "MODELS": {"INCLUDE": None, "EXCLUDE": None},
    # True: инструменты create/update и все экшены сначала спрашивают подтверждение у
    # пользователя — как всегда делают delete и DANGER-экшены. По умолчанию False.
    "CONFIRM_WRITES": False,
}
```

Полный список — в [`conf.py`](packages/django-unfold-agentic-layer/src/django_unfold_agentic_layer/conf.py).

### Логирование

Библиотека пишет логи в `django_unfold_agentic_layer` с разбивкой по областям. Настраиваются стандартным
[`LOGGING`](https://docs.djangoproject.com/en/stable/topics/logging/) Django — все сразу по родительскому имени или одна область по полному имени:

| Логгер | Что пишет |
|---|---|
| `django_unfold_agentic_layer.mcp` | Отклонённые вызовы `/mcp` (метод и статус на `WARNING`, тело ответа на `DEBUG`), предупреждения dev-режима |
| `django_unfold_agentic_layer.oauth` | OAuth: discovery, логин, consent, токены |
| `django_unfold_agentic_layer.tools` | Ошибки внутри обработчиков инструментов и ресурсов |
| `django_unfold_agentic_layer.builder` | Сборка MCP-сервера пользователя из реестра админки |
| `django_unfold_agentic_layer.config` | Небезопасные настройки, один раз при старте (warnings из system checks приложения) |

```python
LOGGING = {
    "version": 1,
    "handlers": {"console": {"class": "logging.StreamHandler"}},
    "loggers": {
        "django_unfold_agentic_layer": {"handlers": ["console"], "level": "INFO"},
        # В теле ответа могут быть данные админки: DEBUG включайте только на время отладки.
        "django_unfold_agentic_layer.mcp": {"level": "DEBUG"},
    },
}
```

## Чеклист для продакшна

- Работайте по **https** (за прокси — `SECURE_PROXY_SSL_HEADER`) и держите `ALLOWED_HOSTS` строгим: OAuth-адреса строятся из заголовка `Host`.
- Выдавайте `use_mcp` только тем, кто будет подключать агентов (`REQUIRED_PERMISSION`, включено по умолчанию), лучше отдельным пользователям ровно с теми правами, что нужны агенту, — не суперпользователям.
- Не открывайте пользователей и группы через MCP (`MODELS`, по умолчанию так и есть) без явной необходимости; сузьте `MODELS["INCLUDE"]` до нужного агентам.
- Для чувствительных данных подумайте о `CLOSED_CLIENT_REGISTRATION = True` и `CONFIRM_WRITES = True`.
- Укажите в `CONFIRMATION_CACHE` кеш, общий для всех workers, и запустите `manage.py check --deploy`.
- Никогда не включайте `UNFOLD_AGENTIC_LAYER_UNAUTHORIZED` вне локальной разработки.
- Ограничьте частоту запросов к `/mcp/register` и `/mcp/token` на прокси; собирайте логи `django_unfold_agentic_layer.*`.

## Планы

- [x] Admin actions (`@action`) как MCP-инструменты
- [ ] Submit-line экшены (`actions_submit_line`)
- [ ] Stateful-режим / SSE для уведомлений от сервера
- [ ] Настройка `allowed_hosts`/`allowed_origins` через settings
- [ ] Кастомный рендеринг полей

Подробнее — в [CLAUDE.md](CLAUDE.md) и [docs/specs](docs/specs/dynamic-admin-mcp-primitives.md).

## Разработка

Репозиторий — [uv workspace](https://docs.astral.sh/uv/concepts/projects/workspaces/), пакет лежит в `packages/django-unfold-agentic-layer/`.

```bash
uv sync
uv run pre-commit install   # проверка секретов (gitleaks, trufflehog), ruff и формата сообщений (Conventional Commits)
cd packages/django-unfold-agentic-layer
uv run pytest
cd ../..
uv run tox run-parallel -c packages/django-unfold-agentic-layer   # матрица CI: Python 3.13–3.14 × Django 5.2, 6.0, 6.1
```

Тесты поднимают одноразовый Django-проект (`django_test_app/`) и гоняют реальные MCP-запросы через `/mcp`.
Архитектура и соглашения — в [CLAUDE.md](CLAUDE.md).

> [!TIP]
> **Ведёте разработку с агентами?** Дайте каждому агенту свою изолированную одноразовую среду —
> посмотрите [**orca-recipes**](https://github.com/JargeZ/orca-recipes): Docker-окружения на каждый
> workspace для next-gen сред разработки (Claude Code, Cursor, OpenCode). Здесь уже настроено: `orca.yaml` + `dev.Dockerfile`.

## Участие

Issues и pull requests приветствуются!

## Благодарности

Вдохновлено проектом [rissets/mcp-django-unfold](https://github.com/rissets/mcp-django-unfold) — именно он подал идею сделать полноценный слой совместимости MCP для Django Unfold. Скиллы по работе с Unfold взяты из оригинального репозитория, вся остальная реализация полностью новая.

## Лицензия

[MIT](LICENSE)
