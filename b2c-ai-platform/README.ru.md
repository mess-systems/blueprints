**Русский** (английская и китайская версии ещё не написаны)

# Типовая архитектура: b2c-ai-platform

Как дать внешним пользователям доступ к общим языковым моделям через один аккаунт `auth.mess.systems`: вход по OIDC с PKCE, passkey или GitHub, вызовы моделей через `agentgateway`, учёт токенов и стоимости по каждому пользователю, квоты и лимиты, права по тарифу, оплата и защита от злоупотреблений. Первый клиент платформы — [Mess Harness](https://github.com/mess-systems/mess-harness), настольный клиент для Linux. Эта типовая архитектура фиксирует объём, карту возможностей, состав, пути запросов, данные учёта и прав, имена, учётные данные, права, сеть, аудит, срезы поставки, известные проблемы, альтернативы и открытые вопросы.

**Статус:** структура (скелет) черновика. Создано 2026-12-26. Разделы содержат заголовки и короткие пункты, полный текст ещё не написан. Нормативный английский текст ещё не написан. Компания mess.systems выдумана, это модельный состав, а не отчёт о внедрении. Имена ниже являются примерами в домене `mess.systems`. Факты о продуктах сверены с официальными источниками на 2026-12-26; где факт не проверен, стоит пометка «проверить».

**Коды возможностей.** Своего кода у типовой архитектуры нет: это сборка возможностей, как [`ai-enablement`](../ai-enablement/README.ru.md). Уже зарегистрированы в [стандарте именования](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/01-naming-conventions.md#43-коды-возможностей-уникальны-во-всех-доменах): `sso` (домен `iam`), `gateway`, `llm-traces`, `guard` (домен `ai`), `billing` (домен `biz`), `secrets` (домен `iam`). Новые коды регистрируются отдельным изменением стандарта после каталога возможностей.

**Плоскость.** Публичные части для внешних пользователей относятся к плоскости `ext` (партнёры, демо, публичные порталы). Поставщик идентичностей и секреты — `shared`. Предложение, требует решения (ADR-9, раздел 12).

**Связанные типовые архитектуры.** [`ai-enablement`](../ai-enablement/README.ru.md): шлюз моделей, виртуальные ключи, бюджеты, каталог цен, трассировки; здесь не повторяется. [`iam-access-management`](../iam-access-management/README.ru.md): классы доступов, MFA, внешние пользователи. [`iam-crypto`](../iam-crypto/README.ru.md): секреты и ключи в OpenBao. [`adlc-agent-evals`](../adlc-agent-evals/README.ru.md): стоимость из LLM-шлюза и оценки.

## 1. Объём

| Входит | Не входит |
|---|---|
| Аккаунт `auth.mess.systems`: OIDC/SSO с PKCE, вход по passkey или GitHub, подключение корпоративного IdP (Keycloak, Okta, Entra ID) | Управление доступами сотрудников: см. [`iam-access-management`](../iam-access-management/README.ru.md) |
| Общие модели через `agentgateway`: OpenAI-совместимый шлюз, виртуальные ключи, бюджеты | Настройка самого шлюза для сотрудников: см. [`ai-enablement`](../ai-enablement/README.ru.md) |
| Учёт токенов (ledger), квоты и rate-limits, отнесение стоимости на пользователя | Внутренний учёт затрат ИТ: см. модуль [`M-FIN-VENDOR`](https://github.com/mess-systems/capabilities) |
| Права по тарифу (entitlements), тарифы, платёжный коннектор | Выбор юридического лица, налоги, договоры с платёжным провайдером |
| Защита от злоупотреблений и мошенничества | Защита данных в запросах к моделям: см. [`ai-enablement`](../ai-enablement/README.ru.md), раздел 15 |
| Наблюдаемость вызовов в Langfuse | Методика оценок качества: см. [`adlc-agent-evals`](../adlc-agent-evals/README.ru.md) |
| Вход Mess Harness: «Sign in with mess.systems» вместо входа в аккаунт DeepSeek | Разработка самого клиента и его плагинов |
| Облачные сервисы, ради которых нужен аккаунт (хостинг linked-workspace или skills-registry), как условие открытия регистрации | Архитектура этих сервисов |

### 1.1 Цель

- Один аккаунт для всех публичных сервисов mess.systems.
- Каждый вызов модели привязан к пользователю, его стоимость учтена и ограничена квотой.
- Архитектура платформы описана целиком как витрина: идентичность, шлюз, учёт, тарифы, защита.

### 1.2 Акторы

| Актор | Что делает |
|---|---|
| Владелец платформы | заводит пользователей закрытого круга, задаёт квоты и тарифы, разбирает сигналы злоупотреблений |
| Пользователь закрытого круга | входит в `auth.mess.systems`, работает в Mess Harness в пределах квоты |
| Публичный пользователь (срез 3) | регистрируется сам, выбирает тариф, платит |
| Пользователь корпоративного IdP | входит через IdP своей организации (Keycloak, Okta, Entra ID) |
| Mess Harness | клиент OIDC, вызывает модели через шлюз |
| Облачный сервис (linked-workspace, skills-registry) | полагающаяся сторона (relying party) того же аккаунта |
| Платёжный провайдер | принимает оплату, присылает события об оплате и возврате |
| Провайдеры моделей | обслуживают запросы шлюза; ключи провайдеров только на шлюзе |

## 2. Состав

| Часть | Роль | Продукт | Радар |
|---|---|---|---|
| Аккаунт `auth.mess.systems` | OIDC-провайдер, passkey, вход через GitHub, брокеринг внешних IdP | Keycloak | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/keycloak.md) |
| Шлюз моделей | OpenAI-совместимая точка, проверка JWT или виртуального ключа, бюджеты, каталог цен | agentgateway | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/agentgateway.md) |
| Учёт и права | ledger потребления, entitlements, тарифы | PostgreSQL (предложение) | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/postgresql.md) |
| Сервис платформы | связывает аккаунт, учёт, права и оплату; личный кабинет | проверить: свой сервис на Cloudflare Workers или отдельный сервис | Cloudflare Workers: [Assess](https://github.com/mess-systems/tech-radar/blob/main/technologies/cloudflare-workers.md) |
| Платёжный коннектор | оплата, подписки, события провайдера | не выбран (раздел 12) | карточки нет |
| Защита от злоупотреблений | проверка при регистрации, лимиты частоты, сигналы | Cloudflare Turnstile (кандидат) и правила шлюза | [Assess](https://github.com/mess-systems/tech-radar/blob/main/technologies/cloudflare-turnstile.md) |
| Трассировки | трассы вызовов с пользователем, токены, стоимость | Langfuse | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/langfuse.md) |
| Секреты | ключи провайдеров, секреты клиентов OIDC, ключи платёжного коннектора | OpenBao | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/openbao.md) |
| Клиент | настольный клиент, вход через системный браузер | Mess Harness (форк DeepSeek Harness) | [Mess Harness Trial](https://github.com/mess-systems/tech-radar/blob/main/technologies/mess-harness.md); [DeepSeek Harness Trial](https://github.com/mess-systems/tech-radar/blob/main/technologies/deepseek-harness.md) |
| Публичный вход | TLS, защита от DDoS, маршрутизация к сервисам | Cloudflare | [Trial](https://github.com/mess-systems/tech-radar/blob/main/technologies/cloudflare.md) |

### Карта возможностей

Срезы: 1 — аккаунт для владельца и закрытого круга, вход Mess Harness, базовые квоты и учёт по пользователю; 2 — платёжный коннектор и тарифы; 3 — публичная регистрация, когда появится облачный сервис, ради которого нужен аккаунт.

| Возможность | Коротко | Срез |
|---|---|---|
| Аккаунт и вход (OIDC/SSO) | `auth.mess.systems`: Authorization Code с PKCE, passkey, GitHub | 1 |
| Федерация корпоративного IdP | вход через Keycloak, Okta, Entra ID организации | 1 (проект), включение позже |
| Вход клиента | Mess Harness: «Sign in with mess.systems», хранение grant, выход | 1 |
| Доступ к общим моделям | вызовы через `agentgateway`, ключи провайдеров только на шлюзе | 1 |
| Учёт токенов (metering, ledger) | запись каждого вызова: пользователь, модель, токены, стоимость | 1 |
| Квоты и rate-limits | предел на пользователя по токенам, стоимости и частоте запросов | 1 |
| Отнесение стоимости на пользователя | отчёт стоимости по пользователю, сверка с ledger | 1 |
| Наблюдаемость | трассы в Langfuse с идентификатором пользователя | 1 |
| Права по тарифу (entitlements) | какие модели и объёмы доступны пользователю по тарифу | 2 |
| Тарифы и биллинг | каталог тарифов, подписка, начисления | 2 |
| Платёжный коннектор | оплата, продление, возврат, события провайдера | 2 |
| Защита от злоупотреблений | базовые лимиты в срезе 1; проверка регистрации, сигналы и блокировка в срезе 3 | 1 (базово), 3 |
| Публичная регистрация | самостоятельная регистрация, подтверждение, удаление аккаунта | 3 |
| Личный кабинет | расход, остаток квоты, тариф, активные сессии | 2–3 |

### 2.1 Цель и задачи по частям

| Часть | Цель | Задачи | Готово, когда |
|---|---|---|---|
| Аккаунт | пользователь входит без пароля платформы | realm, клиент Mess Harness с PKCE, passkey, GitHub | вход и выход из Mess Harness проходят, токен проверяется шлюзом |
| Шлюз | каждый вызов привязан к пользователю | проверка JWT, маршрут моделей, бюджет | вызов без токена отклоняется, в трассе виден пользователь |
| Учёт | расход записан по каждому вызову | запись ledger, сверка с трассами | сумма ledger совпадает с отчётом Langfuse за период (допуск — открытый вопрос) |
| Квоты | расход не превышает предел | бюджет на пользователя, ответ при превышении | запрос сверх квоты отклоняется, клиент показывает причину |
| Права и тарифы | доступ соответствует тарифу | entitlements, платёжный коннектор | оплата меняет права, возврат их снимает |
| Защита | злоупотребление ограничено | лимиты частоты, проверка регистрации, сигналы | сценарии злоупотребления из матрицы 10.2 отклоняются |

### 2.2 Состав по этапам (срезам)

| Роль | Срез 1: закрытый круг | Срез 2: тарифы и оплата | Срез 3: публичная регистрация |
|---|---|---|---|
| Аккаунт | `auth.mess.systems`, пользователи заводятся вручную, регистрация закрыта | без изменений | самостоятельная регистрация, проверка Turnstile, удаление аккаунта |
| Клиент | Mess Harness с входом «Sign in with mess.systems» | показ тарифа и остатка | то же для публичных пользователей |
| Шлюз | проверка токена, бюджет на пользователя | список моделей по тарифу | лимиты частоты для публичных пользователей |
| Учёт | ledger, отчёт по пользователю | ledger связан с тарифом и начислениями | то же |
| Права и оплата | один уровень доступа для закрытого круга, без оплаты | тарифы, платёжный коннектор, entitlements | то же |
| Защита | лимиты частоты и квоты | сигналы по оплате (возвраты, спорные платежи) | проверка регистрации, обнаружение злоупотреблений |
| Облачный сервис | нет | нет | хостинг linked-workspace или skills-registry как relying party |

**Когда переходить к срезу 2.** Срез 1 работает для закрытого круга, учёт по пользователю сходится с трассами, решение о модели оплаты принято.

**Когда переходить к срезу 3.** Есть облачный сервис, ради которого людям нужен аккаунт; тарифы и оплата работают; защита от злоупотреблений проверена.

## 3. Путь запроса

- Схема компонентов: клиент, аккаунт, шлюз, учёт, права, оплата, защита, Langfuse, провайдеры моделей.
- Публичные части на Cloudflare, поставщик идентичностей и шлюз — место размещения решается (ADR-8, раздел 12).

### 3.1 Вход в Mess Harness

1. Пользователь нажимает «Sign in with mess.systems».
2. Клиент открывает системный браузер, Authorization Code с PKCE, возврат на loopback-адрес клиента ([RFC 8252](https://www.rfc-editor.org/rfc/rfc8252), [RFC 7636](https://www.rfc-editor.org/rfc/rfc7636)). Текущий вход в аккаунт DeepSeek в Mess Harness уже использует системный браузер, PKCE и loopback ([account.md](https://github.com/mess-systems/mess-harness/blob/main/docs/subsystems/account.md)).
3. `auth.mess.systems` проверяет пользователя: passkey, GitHub или корпоративный IdP.
4. Клиент обменивает код на токены и хранит grant в хранилище учётных данных клиента.
5. Выход: отзыв grant и выход из сессии ([RP-Initiated Logout](https://openid.net/specs/openid-connect-rpinitiated-1_0.html)).

### 3.2 Вызов модели с учётом

1. Клиент отправляет запрос на `agentgateway` с токеном доступа.
2. Шлюз проверяет JWT: издатель, аудитория, подпись по JWKS ([JWT authentication](https://agentgateway.dev/docs/standalone/latest/documentation/configuration/security/authentication/jwt-authn/)).
3. Шлюз определяет пользователя по утверждению токена и проверяет квоту и права.
4. Шлюз вызывает модель ключом провайдера.
5. После ответа шлюз учитывает токены; запись попадает в ledger; спан уходит в Langfuse с идентификатором пользователя.

### 3.3 Квота исчерпана

1. Расход пользователя достиг предела.
2. Следующий запрос отклоняется шлюзом; формат ответа и код проверяются на выбранной версии (см. раздел 11).
3. Клиент показывает причину и время сброса окна.
4. Окно бюджета фиксированное и выровнено по эпохе Unix ([Budget and spend limits](https://agentgateway.dev/docs/standalone/latest/llm/cost-controls/budget-limits/)).

### 3.4 Оплата и смена прав

1. Пользователь выбирает тариф на `app.model-access.x.mess.systems/billing` и переходит к оплате на странице платёжного провайдера. Чек приходит от `billing@mail.mess.systems`, ответы на него идут на `billing@mess.systems`.
2. Провайдер присылает событие; коннектор проверяет подпись события и идемпотентность.
3. Сервис платформы записывает платёж и меняет entitlement.
4. Квота и список моделей пользователя обновляются в шлюзе.
5. Возврат или отмена подписки снимает права по правилу тарифа.

### 3.5 Обнаружение злоупотребления

1. Сигналы: частота регистраций, частота запросов, расход токенов, повторяющиеся ошибки входа, платёжные споры.
2. Правило помечает пользователя или источник.
3. Действие: дополнительная проверка, снижение лимита, блокировка ключа или аккаунта.
4. Решение и действие записываются в журнал аудита.

## 4. Имена

Имена приведены к [стандарту именования](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/01-naming-conventions.md).

| Объект | Имя | Правило |
|---|---|---|
| Вход покупателей | `auth.mess.systems` | грамматика B [стандарта](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/01-naming-conventions.md#32-грамматика-b-публичная); единственный issuer покупателей `https://auth.mess.systems`, RP ID для WebAuthn `auth.mess.systems` ([развёртывание и арендаторы](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/07-deployment-and-tenants.md#31-вход-и-арендаторы)) |
| Закрытый пилот (срез 1, закрытый круг) | `auth.mess.systems` | отдельного стенда нет: пилот работает на рабочем issuer покупателей `https://auth.mess.systems` с RP ID `auth.mess.systems`, доступ по приглашению или списку допущенных; passkey, созданные в пилоте, продолжают работать после открытого запуска. Отдельные домены для стендов и недоверенного содержимого отложены и не решены |
| Продукт | `model-access` | код продукта в `catalog/products.yaml`, домен продукта `model-access.x.mess.systems` |
| API моделей для внешних пользователей | `https://api.model-access.x.mess.systems/v1` | у каждого продукта свой API, версия в пути; шлюз за API — внутренняя реализация по грамматике A и в публичное имя не входит ([шлюзы API](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/08-operations-objects.md#5-шлюзы-api)) |
| Личный кабинет и подписка | `app.model-access.x.mess.systems/account`, `app.model-access.x.mess.systems/billing` | оплата проходит на странице провайдера; возврат браузера сам по себе не активирует тариф |
| Зарезервированные имена | `auth.x.mess.systems`, `account.x.mess.systems` | зарезервированы и в рабочей зоне X не публикуются |
| Чеки и письма об оплате | `billing@mail.mess.systems`, ответы на `billing@mess.systems` | служебная почта отделена от веб-хостов ([`catalog/mail.yaml`](https://github.com/mess-systems/naming-standard/blob/main/catalog/mail.yaml)) |
| Новости | `news@updates.mess.systems` | отдельный поток рассылок |
| Поддержка покупателей | `support@mess.systems` | заявки направляются в очередь продукта `support_queue: model-access` |
| Папка типовой архитектуры | `b2c-ai-platform` | имя папки — возможность, а не продукт |

**Публичный DNS.** Из интернета доступны только продукты и несколько сервисов для доступа в сеть. Публичный DNS обслуживает только production: имена продуктов под `x.mess.systems`, сайт бренда, почтовые записи и сервисы доступа в сеть (`auth.mess.systems` и `vpn.mess.systems`). Тестовые стенды, непроизводственные окружения (`stg`, `tst`, `dev`, `sbx`) и внутренние инструменты публичных DNS-имён не имеют и доступны только по внутренним именам через частную сеть. `work.mess.systems` перенесён внутрь и в публичные имена не входит. Поэтому у закрытого пилота нет отдельного публичного имени стенда: он работает на `auth.mess.systems` по приглашению ([грамматика B](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/01-naming-conventions.md#32-грамматика-b-публичная), [окружения и DNS](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/07-deployment-and-tenants.md#3-окружения-и-dns)).

## 5. Аутентификация и учётные данные

### 5.1 Требования

1. Публичный клиент использует Authorization Code с PKCE.
2. Пароль платформы не обязателен: passkey или внешний вход.
3. Токен доступа короткоживущий; срок и refresh — по политике realm.
4. Шлюз принимает только токены своего издателя и своей аудитории.
5. Ключи провайдеров моделей не покидают шлюз.

### 5.2 Клиент и шлюз

| Кто вызывает | Что предъявляет | Кто выпускает | Отзыв |
|---|---|---|---|
| Mess Harness | токен доступа OIDC | `auth.mess.systems` | выход, отзыв сессии |
| Сервис платформы к шлюзу (если нужен) | виртуальный ключ или идентичность нагрузки | администратор шлюза, OpenBao | ротация |
| Шлюз к провайдеру | ключ провайдера | OpenBao | ротация |

- Альтернатива токену в клиенте: платформа выдаёт пользователю виртуальный ключ шлюза ([virtual keys](https://agentgateway.dev/docs/standalone/latest/llm/cost-controls/virtual-keys/)). Решение в ADR-2, раздел 12.

### 5.3 Что не хранится на устройстве и в конфигурации

- Ключи провайдеров моделей.
- Секреты клиентов OIDC в публичном клиенте.
- Ключи платёжного коннектора вне OpenBao.

## 6. Права

| Слой | Отвечает на вопрос | Где |
|---|---|---|
| Аутентификация | кто пользователь | `auth.mess.systems` |
| Entitlement | какой тариф и какие модели доступны | сервис платформы, хранилище прав |
| Квота | сколько ещё можно потратить | шлюз и ledger |
| Администрирование | кто управляет платформой | роли владельца платформы |

### 6.1 Данные: ledger, entitlements и персональные данные

**Ledger потребления.**

- Одна запись на вызов: идентификатор записи, пользователь, клиент, модель, токены входа и выхода, стоимость, время, идентификатор трассы.
- Записи только добавляются; исправления — отдельной записью.
- Источник: учёт шлюза и трассы Langfuse; правило сверки — открытый вопрос.

**Entitlements и тарифы.**

- Тариф: набор моделей, квота, период, цена.
- Entitlement: пользователь, тариф, начало и конец действия, источник (закрытый круг, оплата, промо).
- Платёж: идентификатор события провайдера, сумма, статус.

**Персональные данные.**

- Минимальный набор данных аккаунта; сроки хранения ledger и трасс; удаление аккаунта.
- Требования законодательства — вопрос к юристу, здесь не решаются.

## 7. Сеть

- Публичные поверхности за Cloudflare; внутренние связи — по [`net-mesh`](../net-mesh/README.ru.md).
- Публично доступны только продуктовые поверхности (`model-access.x.mess.systems`, `api.model-access.x.mess.systems`, `app.model-access.x.mess.systems`) и `auth.mess.systems`. Стенды, тестовые окружения и внутренние инструменты из интернета не публикуются (раздел 4).
- Исходящий трафик к провайдерам моделей только со шлюза.

## 8. TLS и шифрование

- TLS на всех публичных поверхностях; шифрование хранилищ учёта и прав; ключи по [`iam-crypto`](../iam-crypto/README.ru.md).

## 9. Аудит

| Журнал | Что видно | Где хранится |
|---|---|---|
| События аккаунта | вход, выход, регистрация, смена способа входа | `auth.mess.systems` |
| Ledger | потребление по вызовам | хранилище учёта |
| Трассы | вызов, пользователь, модель, токены, стоимость | Langfuse |
| Платежи | события провайдера, смена прав | сервис платформы |
| Защита | сигналы и действия | сервис платформы |

### 9.1 Нефункциональные требования

| Свойство | Требование |
|---|---|
| Безопасность | PKCE, проверка издателя и аудитории, секреты в OpenBao, рекомендации [RFC 9700](https://www.rfc-editor.org/rfc/rfc9700) |
| Учёт | ни один вызов не теряется для ledger; расхождение со шлюзом обнаруживается сверкой |
| Доступность | поведение клиента и шлюза при недоступности аккаунта или учёта |
| Задержка | проверка токена и квоты не добавляет заметной задержки; замеров нет, план в 10.3 |
| Приватность | в трассах только идентификатор пользователя, без лишних персональных данных |
| Стоимость эксплуатации | публичные части на Cloudflare; лимиты платформы учитываются ([Workers limits](https://developers.cloudflare.com/workers/platform/limits/)) |

## 10. Развёртывание

### 10.1 Порядок изменений

| # | Шаг | Где | Откат |
|---|---|---|---|
| 1 | Конфигурация realm и клиентов OIDC как код | Git | предыдущая версия |
| 2 | Маршруты и политики шлюза | Git | предыдущая версия |
| 3 | Схема хранилища учёта и прав | миграции | обратная миграция |
| 4 | Публичные части на Cloudflare | Git, CI | предыдущая версия Worker |

### 10.2 Матрица проверок

| Источник | Цель | Действие | Ожидание | Доказательство |
|---|---|---|---|---|
| Mess Harness | `auth.mess.systems` | вход с PKCE | токены выданы | журнал аккаунта |
| Клиент без токена | шлюз | вызов модели | отказ | ответ шлюза |
| Пользователь | шлюз | вызов модели | ответ, запись в ledger, трасса с пользователем | ledger, Langfuse |
| Пользователь сверх квоты | шлюз | вызов модели | отказ с понятной причиной | ответ шлюза, экран клиента |
| Платёжный провайдер | коннектор | повтор одного события | права изменены один раз | журнал платежей |
| Источник злоупотребления | регистрация | массовая регистрация | проверка или отказ | журнал защиты |

### 10.3 Замеры

- Замеров нет. План: задержка проверки токена и квоты, расхождение ledger и трасс, время обновления прав после оплаты.

## 11. Известные проблемы

**Превышение бюджета одним запросом.** Без оценки токенов до запроса запрос проходит, если бюджет ещё не исчерпан, даже если сам запрос его превысит; учёт происходит после ответа ([virtual keys, rate limiting](https://agentgateway.dev/docs/standalone/latest/llm/cost-controls/virtual-keys/)).

**Формат ответа при ограничении частоты.** В открытой задаче [agentgateway#4210](https://github.com/agentgateway/agentgateway/issues/4210) описано, что ответы 429 при ограничении частоты отличаются по формату от ответа при исчерпании бюджета. Проверить на выбранной версии.

**Бюджеты требуют базы данных.** Для бюджетов на ключ шлюзу нужна база данных ([per-key budgets](https://agentgateway.dev/docs/standalone/latest/documentation/llm/cost-controls/budget-limits/per-key/)).

**Вход в аккаунт DeepSeek остаётся в клиенте.** В Mess Harness вход в аккаунт DeepSeek сохранён и используется, только если его запустить ([README](https://github.com/mess-systems/mess-harness/blob/main/README.md)). Как он соседствует с «Sign in with mess.systems», решить. В [README настольного приложения](https://github.com/mess-systems/mess-harness/blob/main/apps/desktop/README.md) вход в аккаунт указан как неподключённый, кнопка входа отключена. Строка кнопки в локализации: «Sign in with a DeepSeek account».

## 12. Рассмотренные альтернативы

Кандидаты в ADR. Решения ещё не приняты.

| # | Решение | Варианты |
|---|---|---|
| ADR-1 | Поставщик идентичностей для `auth.mess.systems` | Keycloak (Adopt); ZITADEL (Assess); authentik (Trial) |
| ADR-2 | Что предъявляет клиент шлюзу | токен доступа OIDC (JWT); виртуальный ключ шлюза на пользователя, выданный после входа |
| ADR-3 | Поток входа для настольного клиента | системный браузер, PKCE и loopback ([RFC 8252](https://www.rfc-editor.org/rfc/rfc8252)); Device Authorization Grant ([RFC 8628](https://www.rfc-editor.org/rfc/rfc8628)) |
| ADR-4 | Где хранится ledger и entitlements | PostgreSQL рядом со шлюзом; Cloudflare D1 для публичной части |
| ADR-5 | Как ledger получает записи | из трасс Langfuse; из журнала или метрик шлюза; отдельный учётный прокси перед шлюзом |
| ADR-6 | Где применяются квоты по пользователю | бюджеты `agentgateway`; сервис платформы перед шлюзом |
| ADR-7 | Платёжный провайдер и модель оплаты | подписка; предоплата пакетами; оплата по факту; провайдер не выбран |
| ADR-8 | Размещение публичных частей | Cloudflare Workers; сервисы рядом со шлюзом |
| ADR-9 | Плоскость платформы | `ext`; продуктовая плоскость по правилам развёртывания продуктов |
| ADR-10 | Защита регистрации | Cloudflare Turnstile; приглашения; подтверждение почты |

## 13. Примеры

Файлы примеров ещё не написаны. Кандидаты: realm и клиент Mess Harness для Keycloak, политика JWT и бюджет на пользователя для `agentgateway`, схема ledger и entitlements, обработчик событий платёжного провайдера.

## 14. Открытые вопросы

1. Допуск при сверке ledger и трасс.
2. Нужен ли корпоративный IdP уже в срезе 1 или только проект подключения.
3. Какие данные аккаунта хранятся и сколько.
4. Отдельные домены для стендов и недоверенного содержимого: вопрос отложен до внешнего тестирования и не решён. Такие домены, если они понадобятся, не получают публичных DNS-имён: тестовые стенды доступны только по внутренним именам.
5. Открытые архитектурные решения перечислены в разделе 12.

## Связанные публичные проекты

- [mess-systems/mess-harness](https://github.com/mess-systems/mess-harness) — клиент, [описание входа в аккаунт](https://github.com/mess-systems/mess-harness/blob/main/docs/subsystems/account.md)
- [deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness) — исходный проект клиента
- [mess-systems/linked-workspace](https://github.com/mess-systems/linked-workspace), [mess-systems/skills-registry](https://github.com/mess-systems/skills-registry) — кандидаты в облачный сервис для среза 3
- [mess-systems/capabilities](https://github.com/mess-systems/capabilities), [mess-systems/requirements](https://github.com/mess-systems/requirements)
- [agentgateway](https://agentgateway.dev/), [Langfuse](https://langfuse.com/docs/observability/overview), [Keycloak](https://www.keycloak.org/)

## Источники

Проверено 2026-12-26.

- [agentgateway, виртуальные ключи и лимиты](https://agentgateway.dev/docs/standalone/latest/llm/cost-controls/virtual-keys/)
- [agentgateway, бюджеты на ключ](https://agentgateway.dev/docs/standalone/latest/documentation/llm/cost-controls/budget-limits/per-key/)
- [agentgateway, бюджеты и окна](https://agentgateway.dev/docs/standalone/latest/llm/cost-controls/budget-limits/)
- [agentgateway, проверка JWT](https://agentgateway.dev/docs/standalone/latest/documentation/configuration/security/authentication/jwt-authn/)
- [agentgateway, задача о формате 429](https://github.com/agentgateway/agentgateway/issues/4210)
- [Keycloak, руководство администратора (passkey, social login, identity brokering)](https://www.keycloak.org/docs/latest/server_admin/)
- [OpenID Connect Core 1.0](https://openid.net/specs/openid-connect-core-1_0.html)
- [OpenID Connect RP-Initiated Logout 1.0](https://openid.net/specs/openid-connect-rpinitiated-1_0.html)
- [RFC 7636, PKCE](https://www.rfc-editor.org/rfc/rfc7636)
- [RFC 8252, OAuth 2.0 for Native Apps](https://www.rfc-editor.org/rfc/rfc8252)
- [RFC 8628, Device Authorization Grant](https://www.rfc-editor.org/rfc/rfc8628)
- [RFC 9700, OAuth 2.0 Security Best Current Practice](https://www.rfc-editor.org/rfc/rfc9700)
- [WebAuthn Level 3](https://www.w3.org/TR/webauthn-3/)
- [NIST SP 800-63 Digital Identity Guidelines](https://pages.nist.gov/800-63-4/)
- [Langfuse, трассировки](https://langfuse.com/docs/observability/overview); [Langfuse, учёт по пользователям](https://langfuse.com/docs/observability/features/users)
- [OWASP Automated Threats to Web Applications](https://owasp.org/www-project-automated-threats-to-web-applications/)
- [OWASP LLM10:2025 Unbounded Consumption](https://genai.owasp.org/llmrisk/llm102025-unbounded-consumption/)
- [Cloudflare Workers](https://developers.cloudflare.com/workers/); [Cloudflare Turnstile](https://developers.cloudflare.com/turnstile/); [Cloudflare D1](https://developers.cloudflare.com/d1/)
- [Стандарт именования](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/01-naming-conventions.md)
- [Шаблон типовой архитектуры](https://github.com/mess-systems/blueprints/blob/main/TEMPLATE.ru.md)
