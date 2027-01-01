# How to write a good blueprint

## Examples to follow

| Blueprint | Why follow it |
|---|---|
| [`iam-access-management`](../iam-access-management/README.ru.md) | Connects catalog requirements to rules and to the check matrix in 10.2; the detailed reference is in a separate file |
| [`device-workstation-stages`](../device-workstation-stages/README.ru.md) | Stages with measurable transition conditions, a recovery path, the choice between rebuilding and backing up, and configuration examples |
| [`data-sql-access`](../data-sql-access/README.ru.md) | Step-by-step request path, exact names from the naming standard, and audit across linked OpenBao, Keycloak and Wazuh logs |
| [`infra-backup`](../infra-backup/README.ru.md) | The requirements table at the beginning connects each requirement to a section and a check; an internal draft was rewritten as a general architecture |

Do not copy outdated details from older blueprints: the heading «Границы» and bare URLs in the list of sources.

## Before and after

### Style

- Bad: «В данном контуре осуществляется нащупывание границ ответственности, а данные читаются лениво».
- Good: «Платформенная команда отвечает за хранилище копий. Агент загружает данные через lazy loading».
- Bad: a long opening paragraph listing fifteen questions.
- Good: one paragraph on the capability the document describes, followed by tables.

### Verifiability

- Bad: «Периодически проводятся учения по восстановлению».
- Good: «Для систем класса 1 учение проводится раз в квартал. Восстановленная услуга запускается в изолированной сети, в протокол записываются фактические RTO и RPO».

### Requirements

- Bad: backups are not encrypted at the simple stage and the offsite copy comes later, although [T-INFRA-006](https://github.com/mess-systems/requirements/blob/main/catalog/infra/T-INFRA-006.md) requires both encryption and a separate site.
- Good: mandatory requirements are met from the first stage; later stages add convenience and automation.

### Sources

- Bad: «Proxmox шифрует все копии. Источник: pve.proxmox.com».
- Bad: `- Proxmox VE: https://pve.proxmox.com/pve-docs/vzdump.1.html` — in published text, a source is a Markdown link.
- Good: «Proxmox VE описывает шифрование копий на стороне клиента для хранилищ PBS ([Proxmox VE, vzdump](https://pve.proxmox.com/pve-docs/vzdump.1.html))». The same page goes into «Источники» as `- [Proxmox VE, vzdump](https://pve.proxmox.com/pve-docs/vzdump.1.html)`.

### Scrubbing

The examples below are fictional.

- Bad: «Узел `backup-node.example.lab` копирует VM 123 на `/home/user/backups`, пароль лежит по реальному пути секрета».
- Good: «Узел Proxmox VE копирует виртуальные машины на NAS под сервисной учётной записью. Ключ шифрования хранится в OpenBao по пути `<mount>/infra/backup/<env>/<application>`».
- Bad: leaving numbers, dates and details of a specific home setup in a "live example" section.
- Good: turning the observation into a general rule: «Временные файлы проверки размещаются на отдельном томе».

## Common mistakes

1. Carrying over an internal draft almost unchanged and removing only the obvious names.
2. Linking to a requirement without meeting it, or postponing a mandatory condition to a later stage.
3. Working from an old local copy of the naming standard or the tech radar.
4. Inventing a new name instead of using the form in the standard.
5. Adding a component that has no tech radar card without marking this.
6. Stating a product feature from memory, or generalizing a feature of one mode to all modes.
7. Using arbitrary products in examples instead of the mess.systems stack.
8. Forgetting to update one of the three indexes.
9. Leaving in a commit or an example something that was removed from the main text.
10. Publishing or opening a pull request before the exact text is approved.

## Definition of done

- [ ] The branch was created from the latest `origin/main` in a separate worktree.
- [ ] All template sections, stages and transition conditions are present; placeholders are removed.
- [ ] Every related requirement has been read and is met, and has a check in 10.2.
- [ ] Names and secret paths match the current Russian version of the naming standard.
- [ ] Tech radar rings have been checked; missing cards are marked.
- [ ] Product facts are verified against official sources; all sources are clickable Markdown links.
- [ ] There are no measurements that were not taken; examples are marked as examples.
- [ ] The text is simple and contains no forbidden words; diagrams use straight arrows and English labels.
- [ ] The blueprint is added to all three indexes.
- [ ] Links, template and examples have been checked; the list of scrub findings is ready, including commits.
- [ ] The local commit uses the correct author and `git commit -s`.
- [ ] The result has been shown to Pavel; nothing has been sent outside without his approval.
