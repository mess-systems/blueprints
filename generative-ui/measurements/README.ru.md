[English](README.md) | **Русский**

# Замер: длина форматов описания UI в токенах

Воспроизводимый замер к статье [«Сколько токенов экономит DSL для интерфейса»](https://mess.systems/ru/blog/generative-ui-dsl-tokens/) и [разделу 10.3](../README.ru.md#103-замеры-и-учения) типовой архитектуры. Сделан 2026-12-05. Скрипт считает длину готовых текстов в токенах. Модели не вызываются.

## Что внутри

| Файл | Что это |
|---|---|
| `bench_tokens.py` | Скрипт замера: блок A (образцы OpenUI, по сценариям и суммарно), блок B (36 пар A2UI Express и A2UI JSON), блок C (карточка показателя) |
| `card/` | Карточка показателя, записанная вручную в пяти форматах: `card.oui`, `card.express.a2ui`, `card.a2ui.json`, `card.jsonrender.json`, `card.toolcall.json` |
| `requirements.txt` | Зависимости: `tiktoken`, `tokenizers` (в нашем прогоне tiktoken 0.14.0, tokenizers 0.23.3, Python 3.13) |
| `results.txt` | Вывод скрипта в нашем прогоне, числа статьи взяты отсюда |

## Как воспроизвести

```
git clone https://github.com/thesysdev/openui
git clone https://github.com/a2ui-project/a2ui
git -C openui checkout 1d0c9f5
git -C a2ui checkout aaf3b14
# tokenizer.json модели Qwen/Qwen2.5-7B-Instruct с Hugging Face сохранить как qwen_tok.json
pip install -r requirements.txt
python bench_tokens.py --openui ./openui --a2ui ./a2ui --qwen-tokenizer ./qwen_tok.json --card ./card
```

Если `qwen_tok.json` не найден, скрипт пропускает прогон Qwen2.5 и считает только `o200k_base`. Если клон стоит на другом коммите, скрипт печатает предупреждение.

## Как устроен замер

- Токенизаторы: `o200k_base` из `tiktoken` и BPE Qwen2.5 из `tokenizer.json`.
- Блок A: файлы `benchmarks/samples/*.oui`, `*.yaml`, `*.vercel.jsonl`, `*.c1.json` из репозитория OpenUI. JSON считается в двух видах: с отступами (как лежит в репозитории) и минифицированный (`json.dumps` с разделителями `,` и `:`).
- Блок B: пары `specification/proposals/express/examples/*.a2ui` и `catalogs/basic/v1/examples/*.json` из репозитория A2UI, сопоставление по имени файла без числового префикса. В JSON берутся все сообщения примера.
- Блок C: пять файлов из `card/`.

Ограничения замера описаны в статье. Образцы OpenUI и A2UI здесь не копируются: они читаются из клонов выше.

## Лицензия

[CC BY 4.0](../../LICENSE), как и весь репозиторий. Атрибуция: «mess.systems blueprints (https://github.com/mess-systems/blueprints), CC BY 4.0».
