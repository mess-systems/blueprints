**English** | [Русский](README.ru.md)

# Measurement: length of UI description formats in tokens

Reproducible measurement behind the article ["How many tokens a UI DSL really saves"](https://mess.systems/blog/generative-ui-dsl-tokens/) and [section 10.3](../README.md#103-measurements-and-drills) of the blueprint. Done on 2026-12-05. The script counts the length of finished texts in tokens. No model is called.

## Files

| File | What it is |
|---|---|
| `bench_tokens.py` | The script: block A (OpenUI samples, per scenario and in total), block B (36 pairs of A2UI Express and A2UI JSON), block C (a metric card) |
| `card/` | A metric card written by hand in five formats: `card.oui`, `card.express.a2ui`, `card.a2ui.json`, `card.jsonrender.json`, `card.toolcall.json` |
| `requirements.txt` | Dependencies: `tiktoken`, `tokenizers` (our run used tiktoken 0.14.0, tokenizers 0.23.3, Python 3.13) |
| `results.txt` | Output of the script in our run; the numbers in the article come from here |

## How to reproduce

```
git clone https://github.com/thesysdev/openui
git clone https://github.com/a2ui-project/a2ui
git -C openui checkout 1d0c9f5
git -C a2ui checkout aaf3b14
# save tokenizer.json of Qwen/Qwen2.5-7B-Instruct from Hugging Face as qwen_tok.json
pip install -r requirements.txt
python bench_tokens.py --openui ./openui --a2ui ./a2ui --qwen-tokenizer ./qwen_tok.json --card ./card
```

If `qwen_tok.json` is missing, the script skips the Qwen2.5 run and counts only `o200k_base`. If a clone is on another commit, the script prints a warning.

## How the measurement works

- Tokenizers: `o200k_base` from `tiktoken` and the Qwen2.5 BPE from `tokenizer.json`.
- Block A: the files `benchmarks/samples/*.oui`, `*.yaml`, `*.vercel.jsonl`, `*.c1.json` of the OpenUI repository. JSON is counted in two forms: indented (as it lies in the repository) and minified (`json.dumps` with the separators `,` and `:`).
- Block B: pairs `specification/proposals/express/examples/*.a2ui` and `catalogs/basic/v1/examples/*.json` of the A2UI repository, matched by file name without the numeric prefix. All messages of the example are taken from the JSON.
- Block C: the five files from `card/`.

The limits of the measurement are described in the article. The OpenUI and A2UI samples are not copied here: they are read from the clones above.

## License

[CC BY 4.0](../../LICENSE), like the rest of this repository. Attribution: "mess.systems blueprints (https://github.com/mess-systems/blueprints), CC BY 4.0".
