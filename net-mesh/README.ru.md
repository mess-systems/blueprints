[English](README.md) | **Русский** | [简体中文](README.zh-CN.md)

# Типовая архитектура: net-mesh

Частная сеть mess.systems на NetBird: как связаны люди, серверы, устройства площадок и продукты. Доступность задают группы в поставщике идентичностей и политики сети, а не место в сети и не имя. Эта типовая архитектура фиксирует топологию, пути запросов, имена и DNS, группы и политики, подключение узлов, межсетевой экран хоста, публикацию продуктов, периметры организаций, развёртывание, известные проблемы и открытые вопросы.

**Статус:** черновик, развивается. Создано 2026-10-31. Перевод информативный; нормативный текст [английский](README.md). Все конфигурации это примеры с вымышленными именами в домене `mess.systems`, а не работающая система.

**Коды возможностей.** Координатор сети это `mesh` в домене `net` [стандарта именования](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/01-naming-conventions.md#43-коды-возможностей-уникальны-во-всех-доменах), имя сервиса `mesh.net.shared`. Шлюзы выхода в интернет это `egress` (домен `net`), внутренний DNS это `dns` (домен `net`), поставщик идентичностей (identity provider) это `sso` (домен `iam`), хранилище секретов это `secrets` (домен `iam`).

<a name="1-границы"></a>

## 1. Охват

| Входит | Не входит |
|---|---|
| Координатор сети: management, signal, relay, его имена, развёртывание и резервное копирование | Агенты рабочих мест и базовые настройки устройств: см. типовую архитектуру [`endpoint`](../endpoint/) |
| Подключение устройств людей, серверов и устройств площадок без агента | Сам поставщик идентичностей: возможность `sso` |
| Группы, политики, проверки состояния устройства (posture checks) и раздельный DNS (split DNS) сети | Внутренние зоны и записи DNS: возможность `dns` |
| Правила межсетевого экрана хоста, которые уживаются с клиентом сети | Внешний доступ к продуктам кроме прокси сети: возможность `ingress` |
| Публикация экземпляров продуктов через обратный прокси сети | Доступ агентов к инструментам по MCP: см. типовую архитектуру [`obs-mcp-readonly`](../obs-mcp-readonly/) |

## 2. Состав

| Часть | Роль | Продукт | Радар |
|---|---|---|---|
| Сеть | Координатор (management, signal, relay), клиент на каждом узле, политики, обратный прокси | NetBird | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/netbird.md) |
| Туннель | Шифрованный транспорт между узлами | WireGuard (внутри NetBird) | |
| Поставщик идентичностей | Вход людей, утверждение (claim) с группами для сети | Keycloak | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/keycloak.md) |
| Секреты | Токен служебного пользователя сети, ключ шифрования состояния | OpenBao | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/openbao.md) |
| Фронтальный прокси | TLS перед координатором, сквозной TLS (passthrough) к прокси сети | Traefik | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/traefik.md) |
| Сертификаты | Публичные сертификаты координатора и опубликованных продуктов | ACME (Let's Encrypt) | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/acme.md) |
| Сеть как код | Группы, политики, сети, DNS, настройки учётной записи | OpenTofu с провайдером `netbirdio/netbird` | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/opentofu.md) |
| Настройка хостов | Установка клиента, подключение серверов, межсетевой экран хоста | Ansible | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/ansible.md) |
| Межсетевой экран хоста | Правила вне сети | nftables | |
| Мониторинг | Метрики координатора и прокси | Prometheus, Grafana | [Prometheus](https://github.com/mess-systems/tech-radar/blob/main/technologies/prometheus.md), [Grafana](https://github.com/mess-systems/tech-radar/blob/main/technologies/grafana.md): Adopt |
| Маршрутизаторы площадок | Нижележащая сеть площадок, устройства без агента за маршрутизирующим узлом | MikroTik, Keenetic | [MikroTik](https://github.com/mess-systems/tech-radar/blob/main/technologies/mikrotik.md), [Keenetic](https://github.com/mess-systems/tech-radar/blob/main/technologies/keenetic.md): Adopt |
| Публичный DNS | Wildcard-запись для опубликованных продуктов | Публичный DNS организации |  |
| Аудит | Локальные источники журналов | Wazuh | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/wazuh.md) |

### 2.1 Цель и задачи по частям

Сотрудник открывает внутренний сервис. Клиент запрашивает у Management список разрешённых узлов. Signal координирует установление соединения, затем трафик идёт напрямую между узлами, а при отсутствии прямого пути через Relay. Маршрутизирующий узел открывает доступ к устройствам, на которых нельзя запустить клиент.

### 2.2 Состав по этапам

1. Начните с одной корпоративной установки и защищённых резервных копий. Разделяйте установки только если продукт требует раздельного администрирования, изоляции или восстановления.
2. Администратор проверяет разрешённые и запрещённые пути до расширения развёртывания и восстанавливает чистую резервную копию в изолированной среде.
3. Если восстановление не укладывается в целевые показатели, скорректируйте процедуру восстановления.

<a name="3-топология"></a>

## 3. Путь запроса

```mermaid
flowchart TB
  subgraph CP["Coordinator, plane shared"]
    TR[Traefik<br/>TLS, passthrough] --> NB[NetBird server<br/>management, signal, relay]
    TR --> PX[NetBird proxy<br/>products under x.mess.systems]
  end
  KC[Keycloak<br/>sso.iam.shared] -.->|"OIDC, groups claim"| NB
  subgraph People
    STD[std and eng devices]
    PAW[paw devices]
  end
  subgraph Servers["Server peers by plane"]
    ZS[zone-shared<br/>OpenBao, Grafana, Prometheus, DNS]
    ZC[zone-corp]
    ZE[zone-eng]
  end
  subgraph Site["Site dc1"]
    RP[Routing peers<br/>router-dc1]
    DEV[Devices without an agent<br/>router admin, resolver]
    RP --- DEV
  end
  STD & PAW & ZS & ZC & ZE & RP -.->|"control: management and signal"| NB
  STD <==>|"WireGuard, direct or relayed"| ZS
  PX ==>|"mesh tunnel"| ZC
  V[Visitor on the internet] -->|"HTTPS"| PX
```

- Каждый узел держит управляющее соединение с координатором. Данные идут от узла к узлу: напрямую, если позволяет NAT, иначе через relay.
- Координатор раздаёт только то, что разрешают политики. Узел, не попавший ни в одну политику, не видит других узлов.
- Публичный DNS может именовать координатор, конечную точку SSO и опубликованные фронтенды продуктов, а серверы бэкенда и устройства площадок остаются приватными.

<a name="4-пути-запросов"></a>

```mermaid
flowchart LR
  P[Person on a std device] -->|"SSO login, groups"| M[mesh.net.shared]
  P ==>|"policy app-dashboards-user -> svc-shared-obs-grafana"| G[svc-shared-obs-grafana<br/>dashboards.obs.shared]
  A[Admin on a paw device] ==>|"policy tier-t1-platform-ops -> zone-shared,<br/>posture-client-current"| Z[zone-shared]
  S[Server in zone-corp] ==>|"policy zone-corp -> svc-shared-iam-openbao"| O[svc-shared-iam-openbao<br/>secrets.iam.shared]
  A ==>|"network site-dc1"| R[router-dc1] --> D[Device without an agent]
  V[Visitor] -->|"HTTPS"| X[arch.x.mess.systems<br/>mesh proxy] ==> I[Product instance peer]
```

- **Человек к сервису.** Человек входит в клиент NetBird через Keycloak. Claim с группами помещает узел в группы `role-*`, `tier-*` и `app-*`. Политика от группы приложения к группе узлов сервиса открывает один порт одного сервиса, а не плоскость.
- **Администратор к поверхности управления.** Административные пути начинаются от групп `tier-*`. В них состоят только учётные записи `-adm`, и входят они только с устройств `paw`. Политика также несёт проверку состояния устройства.
- **Сервер к серверу.** Серверы попадают в группы зоны и сервиса через автогруппы ключа подключения (setup key). Политики между группами сервисов односторонние и называют порт.
- **Человек к устройству без агента.** Маршрутизирующий узел площадки пересылает трафик на отдельные адреса, опубликованные как сетевые ресурсы. Ресурс недоступен, пока его не назовёт политика.
- **Посетитель к продукту.** Прокси сети завершает HTTPS для имён продуктов в `x.mess.systems` и передаёт запрос через сеть узлу экземпляра. См. [публикацию продуктов](#9-публикация-продуктов).

<a name="5-имена-и-dns"></a>

## 4. Имена

| Объект | Имя | Правило |
|---|---|---|
| Координатор, внутреннее имя | `mesh.net.shared.svc.mess.systems` | Грамматика A стандарта именования |
| Координатор, публичное имя | `netbird.mess.systems` | Записанное исключение в `catalog/dns-exceptions.yaml` стандарта именования: координатор должен быть доступен до подъёма сети |
| Координатор продукта, если его выделят | `mesh.net.platform.prd.svc.mess.systems` | [Платформа продукта и корпоративные сервисы](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/07-deployment-and-tenants.md#124-платформа-продукта-и-корпоративные-сервисы) |
| Опубликованные продукты | `<product>.x.mess.systems`, поверхности `<surface>.<product>.x.mess.systems` | Подзона витрины, [грамматика B: публичная](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/01-naming-conventions.md#32-грамматика-b-публичная) |
| Серверы | `<site>-<plane>-<domain>-<product>-<env>-<nn>` | [Формы объектов](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/01-naming-conventions.md#5-формы-объектов). Имя хоста ничего не даёт; права дают группы |
| Устройства людей | `<profile>-<form>-<asset-id>` | Имена рабочих мест, см. типовую архитектуру `endpoint` |

- **Раздельный DNS.** Одна группа серверов имён (nameserver group) на площадку (`svc-mess-systems-dc1`, [DNS в mesh](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/04-identity-conventions.md#43-dns-в-mesh)) с доменом сопоставления `svc.mess.systems` отправляет внутренние имена во внутренний резолвер (`dns.net.shared`). В управляемом режиме по умолчанию запросы проходят через резолвер NetBird. Он выбирает подходящий сервер имён для домена, иначе основной сервер, а если основной не настроен, исходный вышестоящий DNS. Домены поиска выключены, короткие имена не разрешаются. [DNS](https://docs.netbird.io/manage/dns) · [Internal DNS Servers](https://docs.netbird.io/manage/dns/internal-dns-servers)
- **Один источник записей.** Записи сервисов живут во внутренней зоне DNS, а не в собственных зонах (custom zones) NetBird. Собственная зона допустима только для короткоживущей среды без внутреннего DNS. Она не должна пересекаться с `svc.mess.systems` и с доменом узлов.
- **Имена узлов.** Узлы остаются в собственном домене узлов NetBird. Устройства людей не получают записей в `svc.mess.systems`.
- **Внутренние сертификаты.** Сервисы за сетью получают сертификаты внутреннего УЦ (`pki.iam.shared`) по ACME. Сеть не заменяет TLS.

<a name="10-периметры-организаций"></a>

### Организация и её установка

- Одна установка обслуживает данные, сеть и учётные записи одной организации, её имя описывает назначение и среду и не содержит названия организации. [Имена систем](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/07-deployment-and-tenants.md#1-два-контура).
- Первая установка корпоративная, продукты витрины пользуются ею и ссылаются на неё, пока она обслуживает корпоративные и продуктовые сервисы (`mesh.net.shared`).
- Когда ячейкам продукта понадобится свой координатор, вторая установка получает продуктовое имя `mesh.net.platform.prd.svc.mess.systems`. Группы, политики и код копируются стеком, а не разделяются.
- Организация-заказчик со своим экземпляром продукта получает свою установку на своей стороне, названную по собственному стандарту заказчика.

<a name="7-подключение-узлов"></a>

## 5. Аутентификация и учётные данные

### 5.1 Требования

Одноразовые ключи подключают машины и не заменяют вход сотрудников и учётные данные рабочих нагрузок.

### 5.2 Подключение узлов

| Узел | Как подключается | Сессия |
|---|---|---|
| Устройство человека | Клиент NetBird, вход через SSO в Keycloak | Вход узла истекает через 24 часа; человек входит снова |
| Сервер | Ansible создаёт одноразовый ключ подключения с именем хоста, клиент подключается, ключ удаляется | Не истекает: узлы с ключом подключения не подпадают под истечение входа |
| Маршрутизирующий узел | Как сервер, плюс членство в `router-<site-code>` | Как у сервера |
| Короткоживущий узел CI или тестов | Эфемерный ключ подключения | Management удаляет его через 10 минут без связи |

- Ключи подключения одноразовые и создаются по запросу. Многоразовые ключи не хранятся.
- Отзыв ключа подключения не отключает уже подключённые узлы. Вывод сервера из сети это удаление узла с записью в журнале изменений.
- Автогруппы применяются только к узлам, подключившимся после создания ключа. Перенос сервера в другую зону это изменение групп в OpenTofu.
- Ключ подключения называется именем хоста, для которого выпущен, например `dc1-shared-data-postgres-prd-01`. Эфемерный ключ для группы короткоживущих узлов называется `<application>-<env>-ephemeral` ([сети, ресурсы и ключи mesh](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/04-identity-conventions.md#42-сети-ресурсы-и-ключи-mesh)).
- Персональный токен доступа (personal access token) для OpenTofu и Ansible принадлежит служебному пользователю NetBird `svc-shared-net-iac`, названному по репозиторию инфраструктуры как кода сети. Токен хранится в OpenBao и попадает в запуск переменной окружения.
- Серверы, которые аутентифицируются в OpenBao по адресу источника, должны обращаться к нему напрямую как узлы сети. Маршрутизирующий узел с маскарадингом (masquerade) скрывает настоящий источник: OpenBao видит адрес маршрутизатора.

### 5.3 Что не кладётся на устройство и в конфигурацию

Секреты не хранятся на устройствах в открытом виде, не включаются в шаблоны и код, не выводятся в журналы и не передаются незащищённо.

<a name="6-группы-и-политики"></a>

## 6. Права

Формы групп следуют разделу [группы mesh VPN](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/04-identity-conventions.md#4-группы-mesh-vpn) стандарта именования; имена политик, правил и проверок состояния следуют разделу [политики, правила и проверки состояния mesh](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/04-identity-conventions.md#41-политики-правила-и-проверки-состояния-mesh).

| Группа | Содержит | Откуда берётся |
|---|---|---|
| `tier-*`, `role-*`, `app-<capability>-<access>`, `app-<product>-<access>` | Узлы людей | Claim с группами из Keycloak (синхронизация групп из JWT) |
| `zone-<plane>` | Серверные узлы и сетевые ресурсы плоскости | Автогруппы ключа подключения, группы ресурсов |
| `svc-<application>` | Узлы одного сервиса | Автогруппы ключа подключения |
| `site-<code>` | Узлы одной площадки | Автогруппы ключа подключения |
| `egress-<plane>` | Выходные узлы (exit nodes) плоскости | Задаются в OpenTofu |
| `router-<site-code>` | Маршрутизирующие узлы площадки | Задаются в OpenTofu |

Правила политик:

- Политика называется `<subject-group> -> <target-group>`, одна политика на пару групп, например `tier-t1-platform-ops -> zone-shared`. Если паре нужны два протокола, имя заканчивается на ` (udp)` или ` (tcp)`: `role-developers -> svc-shared-net-dns (udp)`. Политика называет протокол и порты; `all` не используется вне плоскости координатора.
- Правило называется именами служб IANA своих портов (`ssh-https`, `domain`) или `<protocol>-<port>`, если у порта такого имени нет (`tcp-8200`). Проверка состояния называется `posture-<what>-<condition>`: `posture-client-current`.
- Политика учётной записи Default (All к All) сохраняет имя продукта и выключена. Группа All никогда не бывает ни источником, ни назначением.
- Люди попадают к сервисам через группы приложений и группу узлов сервиса. Плоскости (`zone-*`) бывают назначением только для административных групп `tier-*`.
- Политики односторонние. Двусторонняя политика допустима, только когда соединения открывают обе стороны.
- Административные политики несут проверки состояния: минимальная версия клиента, версия ОС там, где это важно.
- Метка никогда не бывает входом авторизации. Имя устройства, имя хоста или тег не открывают путь.

## 7. Сеть

<a name="8-межсетевой-экран-хоста"></a>

### Сетевой экран

- Клиент NetBird держит собственную таблицу nftables `netbird`. Он вставляет разрешающие правила для своего интерфейса в чужие базовые цепочки с хуками input и forward и восстанавливает их при изменении таблиц.
- Правила хоста организации живут в отдельной таблице, которую доставляет Ansible. Файл никогда не выполняет `flush ruleset`.
- Трафик сети фильтруют политики сети. Таблица хоста отвечает за LAN, прямой порт WireGuard (UDP 51820), аварийный SSH из сети управления площадки и сборщики площадки, которые снимают метрики по LAN.
- Пример: [`examples/nftables-hostfw.example.nft`](examples/nftables-hostfw.example.nft).

<a name="9-публикация-продуктов"></a>

### Продукты

Экземпляры продуктов публикует обратный прокси сети той же установки. NetBird Cloud не используется.

| Экземпляр | Доступ | Как |
|---|---|---|
| `arch.x.mess.systems` | Публичное демо, только чтение | Сервис прокси без аутентификации; служебные пути закрыты |
| `app.arch.x.mess.systems` | Только сотрудники | Доступ только из сети NetBird по [группе доступа продукта](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/04-identity-conventions.md#34-группы-доступа-продукта) `app-arch-user` или SSO через Keycloak по той же группе |

`arch` здесь обозначает продукт витрины, то есть совокупности продуктов, публикуемых в подзоне `x.mess.systems`.

- DNS: wildcard-запись `*.arch.x.mess.systems` на каждый продукт и ещё одна на каждую непродуктивную среду, типа CNAME на прокси, только DNS (без проксирования CDN); вершина домена продукта `arch.x.mess.systems` получает отдельную запись. Wildcard покрывает ровно одну метку ([записи DNS](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/08-operations-objects.md#6-записи-dns)). Сайт витрины `x.mess.systems` публикуется отдельно.
- Сертификаты: ACME с `tls-alpn-01`, запасной вариант `http-01`. CDN перед прокси может срезать `acme-tls/1`.
- Каждый экземпляр это отдельный сервис прокси, нацеленный на один узел или один сетевой ресурс. У хоста экземпляра нет публичного адреса и входящих портов. Порты 443 и 80 слушает только прокси.
- Доступ только из сети NetBird требует кластера прокси с возможностью private и исключает SSO, пароль, PIN и аутентификацию заголовком на том же сервисе. Бэкенд получает `X-NetBird-User` и `X-NetBird-Groups`.
- SSO на прокси выполняет вход через Keycloak по имени `sso.mess.systems`, записанному исключению в `catalog/dns-exceptions.yaml` стандарта именования; каноническое имя остаётся `sso.iam.shared.svc.mess.systems`.
- Необязательные ограничения сервиса: диапазоны адресов, страны.

## 8. TLS и шифрование

WireGuard шифрует трафик оверлейной сети, TLS защищает обращения к сервисам Management и Signal. Шифрованный оверлей сам по себе не реализует автоматический mTLS рабочих нагрузок, его настраивают отдельно. [Защита трафика между сервисами](https://github.com/mess-systems/requirements/blob/main/catalog/net/T-NET-002.md)

## 9. Аудит

Администратор разбирает неудачный вход или изменение конфигурации. В Community Edition собирайте доступные события входа у поставщика удостоверений, записи активности NetBird о добавленных узлах и изменённых политиках, а также журналы хостов или фронт-прокси в Wazuh. Сопоставляйте события по пользователю и времени. Для встроенной передачи событий и журналов сетевых потоков требуется Enterprise. [Wazuh](https://github.com/mess-systems/tech-radar/blob/main/technologies/wazuh.md) · [NetBird audit](https://docs.netbird.io/manage/activity) · [0.84.1 · Activity](https://github.com/netbirdio/netbird/blob/v0.84.1/management/server/activity/codes.go#L16-L39) · [Community / Enterprise](https://docs.netbird.io/selfhosted/enterprise)

| Свидетельство | Признак | Хранение |
| --- | --- | --- |
| Локальные источники журналов | Действующее лицо и изменение политики отслеживаются по автору и времени | Wazuh с ограниченным доступом |
| Проверка конфигурации | Разница политик связывает установку и проверяющего | Закрытая история изменений |

<a name="11-развёртывание"></a>

## 10. Развёртывание

- **Установка.** Одна Linux-ВМ в плоскости shared с объединённым контейнером сервера NetBird за Traefik. Публичные порты: TCP 80 и 443, UDP 3478. Поставщик идентичностей Keycloak; локальные пользователи остаются только для аварийных учётных записей (`breakglass-mesh-01`).
- **Как код.** Группы, политики, проверки состояния, сети, группы серверов имён и настройки учётной записи живут в стеке OpenTofu. Состояние и планы шифруются ключом transit в OpenBao. Метки ресурсов в snake_case, как требует раздел [инфраструктура как код и раннеры](https://github.com/mess-systems/naming-standard/blob/main/i18n/ru/07-deployment-and-tenants.md#127-инфраструктура-как-код-и-раннеры). Ключ transit называется по имени приложения, `shared-net-netbird`. Изменения проходят ревью; веб-консоль в повседневной работе только для чтения.
- **Хосты.** Ansible ставит клиент из репозитория пакетов, подключает серверы и доставляет межсетевой экран хоста.
- Ежедневно создаётся защищённая согласованная резервная копия базы данных, конфигурации и ключей. Учебное восстановление проводится на чистой изолированной виртуальной машине. [Backup](https://docs.netbird.io/selfhosted/maintenance/backup)
- **Обновление.** По одному релизу, после чтения примечаний к выпуску, с предварительной резервной копией. Клиенты обновляет Ansible и управление устройствами из типовой архитектуры `endpoint`.
- Prometheus на площадке собирает метрики с экспортёров узлов, с сервера на порту 9090 и с прокси на порту 8080 по локальной сети площадки, независимо от сети NetBird. По умолчанию прокси слушает только loopback. Перед сбором по локальной сети задайте `NB_PROXY_HEALTH_ADDRESS` на приватный интерфейс мониторинга и порт. С помощью файрвола хоста ограничьте доступ к неаутентифицированным метрикам, разрешив его только коллектору. Сохраните дашборды Grafana. [Observability](https://docs.netbird.io/selfhosted/observability) · [0.84.1 · Proxy](https://github.com/netbirdio/netbird/blob/v0.84.1/proxy/cmd/proxy/cmd/root.go#L115)
- Community Edition покрывает сеть, политики и маршрутизацию, Enterprise добавляет одобрение узлов, SCIM, проверки состояния из EDR и MDM, журнал трафика, потоковую выгрузку событий и active-active для Management и Signal, подробности в разделе 14. [Community / Enterprise](https://docs.netbird.io/selfhosted/enterprise)

### 10.1 Порядок изменений

| Номер | Изменение | Место | Откат |
| --- | --- | --- | --- |
| 1 | Сравнение разрешающих и запрещающих случаев | Изолированный тест с проверкой | Отклонение ошибочного плана |
| 2 | Пилотное включение на двух узлах | Две совместимые рабочие станции | Возврат политики при неожиданном доступе |
| 3 | Расширение только после успешных проверок | Остальные совместимые устройства | Возврат к сохранённой конфигурации |

### 10.2 Матрица проверок

| Источник | Цель | Действие | Ожидание | Свидетельство |
| --- | --- | --- | --- | --- |
| Одобренный узел | Явно разрешённый порт сервиса | Обращение к нужному сервису | Доступ разрешён | Положительная проверка сохранена [Сегментация и запрет по умолчанию](https://github.com/mess-systems/requirements/blob/main/catalog/net/T-NET-001.md) |
| Узел вне разрешённой группы | Тот же сервис и порт | Попытка доступа | Запрещено | Отказ зафиксирован [Сегментация и запрет по умолчанию](https://github.com/mess-systems/requirements/blob/main/catalog/net/T-NET-001.md) |
| Тестовая нагрузка | Внешний пункт назначения вне списка | Проверка контроля исходящего трафика | Отклонено межсетевым экраном исходящего трафика | Событие межсетевого экрана [Сегментация и запрет по умолчанию](https://github.com/mess-systems/requirements/blob/main/catalog/net/T-NET-001.md) |
| Защищённая резервная копия | Изолированная среда восстановления | Восстановление с проверкой входа и отказов | Измеренные RTO и RPO | Сравнение с согласованными целями и запись замечаний учения [Цели восстановления](https://github.com/mess-systems/requirements/blob/main/catalog/infra/T-INFRA-005.md) · [Учебное восстановление](https://github.com/mess-systems/requirements/blob/main/catalog/infra/T-INFRA-007.md) |

### 10.3 Замеры и учения

Измеренных результатов нет. До учения RTO задаётся как допустимое время простоя сервиса, а RPO как допустимый интервал потерянных данных в бизнес-терминах. После проверок фиксируются фактическое время восстановления и реальный потерянный интервал, регламент обновляется.

<a name="12-известные-проблемы"></a>

## 11. Известные проблемы

**Маршрутизирующий узел и сервисы на нём.** Политика сетевого ресурса покрывает трафик, пересылаемый через маршрутизирующий узел. Сервису, который работает на самом маршрутизирующем узле, нужна политика между узлами; клиентам в пользовательском режиме (userspace) нужно ещё включить локальную пересылку.

**Отказоустойчивость, а не балансировка.** Два маршрутизирующих узла в одной группе дают переключение при отказе. С включённым маскарадингом переключение сбрасывает TCP-соединения. Выключить маскарадинг можно только на Linux, и тогда в LAN нужен обратный маршрут к диапазону сети.

**Поддержка раздельного DNS.** Домены сопоставления работают штатно в macOS, Windows 10 и новее и в Linux с systemd-resolved. Остальные системы используют пересылку DNS NetBird.

**Разрешённые группы JWT.** Неверное имя claim или список разрешённых групп закрывает вход всем, включая администраторов. Сначала проверить claim с группами на тестовой учётной записи; держать аварийного локального пользователя.

**Проверка по публичному адресу.** Проверка публичного адреса узла работает, только когда фронтальный прокси передаёт адрес клиента и координатор доверяет этому прокси.

**Signal и relay перезапускаются вместе.** В объединённом контейнере сервера перезапуск signal перезапускает и relay. Прямые соединения сохраняются, соединения через relay обрываются.

**Обратный прокси в бете.** Поведение и настройки прокси могут меняться между релизами.

Во время сбоя Management или Signal новые соединения могут не устанавливаться. Существующие прямые соединения могут продолжать работать.

## 12. Рассмотренные альтернативы

| Вариант | Радар | Почему не сейчас |
| --- | --- | --- |
| Копирование рабочего состояния между установками | [OpenTofu](https://github.com/mess-systems/tech-radar/blob/main/technologies/opentofu.md) | Идентификаторы групп могут указывать на чужие ресурсы |
| Переключение на резервный маршрутизирующий узел для защиты Management | [NetBird](https://github.com/mess-systems/tech-radar/blob/main/technologies/netbird.md) | Координатор остаётся единой точкой отказа |

## 13. Примеры

| Файл | Что показывает |
|---|---|
| [`examples/opentofu-providers.example.tf`](examples/opentofu-providers.example.tf) | Закрепление версии провайдера, адрес management, шифрование состояния и планов ключом transit в OpenBao |
| [`examples/opentofu-groups-policies.example.tf`](examples/opentofu-groups-policies.example.tf) | Группы IdP по имени, группы зон, площадок, сервисов и маршрутизаторов, проверка состояния, выключенная политика Default, политики администраторов, пользователей и сервисов |
| [`examples/opentofu-networks-dns.example.tf`](examples/opentofu-networks-dns.example.tf) | Сеть площадки с группой маршрутизирующих узлов, узкие ресурсы, политики к резолверу по группам, раздельный DNS для `svc.mess.systems`, настройки учётной записи |
| [`examples/ansible-netbird-server-peer.example.yml`](examples/ansible-netbird-server-peer.example.yml) | Установка клиента и подключение сервера одноразовым ключом, который удаляется после использования |
| [`examples/nftables-hostfw.example.nft`](examples/nftables-hostfw.example.nft) | Таблица межсетевого экрана хоста рядом с таблицей NetBird, сборщики площадки по LAN, без `flush ruleset` |

Все пять примеров являются шаблонами. Автономные проверки пройдены с OpenTofu и провайдером 0.0.11, Ansible и nftables. Изменения не применялись.

<a name="14-открытые-вопросы"></a>

## 14. Четыре решения по настройке NetBird 0.84.1

Таблица отделяет детали реализации от проектных решений. Лицензирование проверяется по актуальной матрице функций. [NetBird 0.84.1](https://github.com/netbirdio/netbird/releases/tag/v0.84.1)

| Вопрос | Рекомендация | Основание | Ограничение |
| --- | --- | --- | --- |
| Какая редакция нужна? | Начните с Community Edition для маршрутизации, политик и базовых проверок состояния узлов. Выберите Enterprise, если нужны одобрение узлов, интеграция с EDR/MDM или журналирование сетевых потоков. | Матрица функций относит эти три возможности только к Enterprise. [Community / Enterprise](https://docs.netbird.io/selfhosted/enterprise) · [0.84.1 · Posture](https://github.com/netbirdio/netbird/blob/v0.84.1/management/server/posture/checks.go#L12-L67) | Перед использованием дополнительных функций подтверждается лицензирование. |
| Включать ли отложенные соединения на рабочих станциях, серверах и маршрутизирующих узлах? | NetBird по умолчанию включает отложенные соединения для учётных записей, созданных в версии 0.74.0 или новее. Для смешанного парка используйте постоянные соединения. Для этого явно отключите отложенные соединения в Management. Пробуйте отложенный режим только на изолированной паре совместимых рабочих станций с редким трафиком. | В версии 0.84.1 локальная переменная `NB_LAZY_CONN` переопределяет настройку Management. [0.84.1 · PeerLazyDefault](https://github.com/netbirdio/netbird/blob/v0.84.1/client/internal/conn_mgr.go#L111-L130) · [NB_LAZY_CONN](https://github.com/netbirdio/netbird/blob/v0.84.1/client/internal/lazyconn/env.go#L24-L51) · [Lazy connections](https://docs.netbird.io/manage/peers/lazy-connection) | Смешанная пара может многократно закрывать и открывать соединение, а трафик со стороны без отложенного режима может теряться на несколько секунд после каждого закрытия. |
| Когда разделять координаторы и как держать политики установок согласованными? | Отдельная установка NetBird для продукта оправдана только при необходимости раздельного администрирования, восстановления или изоляции. | Провайдер OpenTofu настраивает отдельные цели Management API и не предполагает синхронизацию установок. [0.84.1 · GetAccountPolicies](https://github.com/netbirdio/netbird/blob/v0.84.1/management/server/store/sql_store_policy.go#L47-L58) · [0.0.11 · management_url](https://github.com/netbirdio/terraform-provider-netbird/blob/v0.0.11/docs/index.md#schema) · [0.0.11 · netbird_policy](https://github.com/netbirdio/terraform-provider-netbird/blob/v0.0.11/docs/resources/policy.md#schema) | Группы сопоставляются отдельно для каждой установки, расхождения эффективных разрешений и запретов блокируют изменения. |
| Как сохранить доступность координатора в Community Edition? | Защищённое согласованное резервное копирование базы, конфигурации и ключей шифрования плюс изолированные учебные восстановления. | Active-active для Management и Signal доступен только в Enterprise, избыточность маршрутизирующих узлов не повышает доступность координатора. [0.84.1 · SQL](https://github.com/netbirdio/netbird/blob/v0.84.1/management/server/store/sql_store.go) · [HA](https://docs.netbird.io/selfhosted/maintenance/scaling/high-availability) · [Backup](https://docs.netbird.io/selfhosted/maintenance/backup) | При учебном восстановлении фиксируются время восстановления и объём потерянных данных. Если любой показатель превышает согласованный предел, схема пересматривается. |

Устройство должно быть зарегистрировано в Fleet и недавно выходить на связь. NetBird нужен доступ к API Fleet с правом чтения Hosts и Policies. Выбираются целевые группы и политика. Проверяется, что неуправляемому устройству доступ запрещён. [Fleet](https://docs.netbird.io/manage/access-control/endpoint-detection-and-response/fleetdm-edr) · [EDR / MDM](https://docs.netbird.io/manage/access-control/endpoint-detection-and-response)

Для проверки по сертификату нужны Management и клиент версии не ниже 0.81.0, удостоверяющий центр и действующий сертификат устройства с пригодным закрытым ключом. Выпуск NetBird 0.84.1 поддерживает такую проверку, но провайдер OpenTofu netbirdio/netbird версии 0.0.11 описывает только версию клиента, ОС, местоположение, диапазон адресов и процессы. Проверка ведётся отдельно через панель управления, расхождения регулярно сверяются. Используйте выделенный корневой или промежуточный удостоверяющий центр для сертификатов устройств, а для iOS и Android, которые не могут подтвердить владение сертификатом устройства, назначьте отдельную политику с поддерживаемыми проверками. [CA](https://docs.netbird.io/manage/access-control/posture-checks/device-certificates) · [0.84.1 · CertificateCheck](https://github.com/netbirdio/netbird/blob/v0.84.1/management/server/posture/certificate.go#L10-L20) · [0.0.11 · netbird_posture_check](https://github.com/netbirdio/terraform-provider-netbird/blob/v0.0.11/docs/resources/posture_check.md#schema)

Администратор проверяет две рабочие станции с отложенным режимом и рабочую станцию в паре с сервером без отложенного режима. После простоя проверьте, доходит ли первый пакет и нет ли потерь при повторных подключениях. Повторите проверку при недоступном Signal. Если трафик теряется, задайте `NB_LAZY_CONN=off` на обоих концах и повторите проверку. [Lazy connections](https://docs.netbird.io/manage/peers/lazy-connection)

Проверьте единый источник политик. При развёртывании политик сопоставляйте идентификаторы групп отдельно для каждой установки. Храните учётные данные провайдера, состояние и планы OpenTofu раздельно для каждой установки. Сравнивайте фактические разрешённые и запрещённые пути и останавливайте развёртывание при необъяснимых расхождениях. [0.0.11 · management_url](https://github.com/netbirdio/terraform-provider-netbird/blob/v0.0.11/docs/index.md#schema) · [0.0.11 · netbird_policy](https://github.com/netbirdio/terraform-provider-netbird/blob/v0.0.11/docs/resources/policy.md#schema)

Отказоустойчивость маршрутизации на уровне пиров и active-active для Management и Signal представляют разные возможности. [HA](https://docs.netbird.io/selfhosted/maintenance/scaling/high-availability)

## Источники

- [NetBird, быстрый старт self-hosted](https://docs.netbird.io/selfhosted/selfhosted-quickstart)
- [NetBird, Keycloak с self-hosted NetBird (claim с группами)](https://docs.netbird.io/selfhosted/identity-providers/keycloak)
- [NetBird, резервное копирование и восстановление self-hosted установки](https://docs.netbird.io/selfhosted/maintenance/backup)
- [NetBird, внешний обратный прокси](https://docs.netbird.io/selfhosted/external-reverse-proxy)
- [NetBird, корпоративная лицензия self-hosted](https://docs.netbird.io/selfhosted/enterprise)
- [NetBird, сети (networks)](https://docs.netbird.io/manage/networks)
- [NetBird, управление доступом и политики](https://docs.netbird.io/manage/access-control)
- [NetBird, проверки состояния устройства](https://docs.netbird.io/manage/access-control/posture-checks)
- [Internal DNS Servers](https://docs.netbird.io/manage/dns/internal-dns-servers)
- [NetBird, ключи подключения](https://docs.netbird.io/manage/peers/register-machines-using-setup-keys)
- [NetBird, собственные домены обратного прокси](https://docs.netbird.io/manage/reverse-proxy/custom-domains)
- [NetBird, аутентификация в обратном прокси](https://docs.netbird.io/manage/reverse-proxy/authentication)
- [NetBird, API ключей подключения](https://docs.netbird.io/api/resources/setup-keys)
- [NetBird, установка на Linux](https://docs.netbird.io/get-started/install/linux)
- [Клиент NetBird, менеджер nftables](https://github.com/netbirdio/netbird/tree/main/client/firewall/nftables)
- [Провайдер NetBird для OpenTofu и Terraform](https://github.com/netbirdio/terraform-provider-netbird)
- [OpenTofu, шифрование состояния и планов](https://opentofu.org/docs/language/state/encryption/)
- [Стандарт именования mess.systems](https://github.com/mess-systems/naming-standard)
- [Технологический радар mess.systems, NetBird](https://github.com/mess-systems/tech-radar/blob/main/technologies/netbird.md)
