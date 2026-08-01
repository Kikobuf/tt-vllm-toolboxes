# Model Presets

Tenstorrent qualifies models per-device via model spec JSONs bundled in
`tt-inference-server`. Not every model runs on every board, and new
combinations get "uplifted" (validated + perf-tuned) over time. This file is
a snapshot — always cross-check against the upstream docs before assuming a
combination not listed here works:

https://github.com/tenstorrent/tt-inference-server/tree/main/docs/model_support

## Known-good combinations

| `--model`                             | `--tt-device` | Board       | Notes                              |
| ---------------------------------------- | --------------- | ------------- | ------------------------------------- |
| `meta-llama/Llama-3.2-1B-Instruct`       | `n150`          | Wormhole      | Smallest, good first smoke test      |
| `meta-llama/Llama-3.2-1B-Instruct`       | `n300`          | Wormhole      | Also supported                        |
| `gemma-3-1b-it`                          | `n150`          | Wormhole      |                                        |
| `Qwen3-32B`                              | `p150x8`        | Blackhole     | Multi-card, largest listed config     |

## How to read `--tt-device` values

- `n150` / `n300` — single Wormhole card configs (n300 has 2 chips on one card)
- `p150` / `p150x2` / `p150x8` — Blackhole card counts (p150x8 = 8 cards)
- Multi-card values imply tensor-parallel sharding across that many chips —
  make sure your host actually has that many cards before trying to launch

## Finding new/updated presets

Inside the `tt-inference-server` repo, each supported model has its own doc
page under `docs/model_support/llm/` or `docs/model_support/vlm/`, named
`<model>_<device>.md`, e.g.:

```
docs/model_support/llm/Qwen3-32B_p150x8.md
docs/model_support/llm/gemma-3-1b-it_n150.md
```

These pages include the exact `docker run` invocation Tenstorrent tested with,
including the specific image tag — useful if `scripts/run_server.sh` fails
with a newer/older tag than what was validated for that model.

## Contributing new presets

If you get a model/device combo working that isn't listed above, please open
a PR adding a row to this table — this file only reflects combos confirmed by
this repo's maintainer/contributors, separate from (but sourced from) the
upstream list.
