# Tenstorrent vLLM Toolboxes

Pre-built `toolbox`/`distrobox` containers for serving LLMs on **Tenstorrent**
accelerators (Wormhole n150/n300, Blackhole p150, QuietBox/LoudBox) through
Tenstorrent's official **vLLM fork** — giving you an OpenAI-compatible API
server, continuous batching, and paged attention on top of TT-Metal, instead
of the native `tt-metal` model-demo scripts.

This is the "familiar interface" counterpart to
[`tt-metal-toolboxes`](https://github.com/Kikobuf/tt-metal-toolboxes), which
wraps the native TT-Metalium/TT-NN stack directly. Use **this** repo if you
want to hit a `v1/chat/completions`-style endpoint the way you would with any
other vLLM deployment.

Companion projects:
- [`amd-strix-halo-toolboxes`](https://github.com/kyuz0/amd-strix-halo-toolboxes) — same idea, for AMD Ryzen AI Max "Strix Halo" iGPUs
- `intel-igpu-toolboxes` — same idea, for Intel Arc / integrated GPUs
- [`tt-metal-toolboxes`](https://github.com/Kikobuf/tt-metal-toolboxes) — native TT-Metal, no vLLM layer

---

## Table of Contents

- [How This Differs From tt-metal-toolboxes](#how-this-differs-from-tt-metal-toolboxes)
- [Supported Hardware](#supported-hardware)
- [Quick Start](#quick-start)
- [Model Presets](#model-presets)
- [Host Configuration](#host-configuration)
- [Running the Server](#running-the-server)
- [Distributed / Multi-Device](#distributed--multi-device)
- [Building Locally](#building-locally)
- [Keeping Updated](#keeping-updated)
- [Troubleshooting](#troubleshooting)
- [References](#references)

---

## How This Differs From tt-metal-toolboxes

Tenstorrent already publishes **official prebuilt Docker images** for this
path via their `tt-inference-server` repo
(`ghcr.io/tenstorrent/tt-inference-server/vllm-tt-metal-src-release-*`), driven
by a `run.py` orchestrator CLI. So unlike the native TT-Metal repo, most of the
"build hell" here is already solved upstream. What this toolbox layer adds:

- `toolbox`/`distrobox` wrapper scripts, matching the UX of the other
  toolbox repos in this family (`toolbox create` / `toolbox enter`)
- a model-preset table mapping common HF model IDs → the correct
  `--tt-device` flag, so you don't have to dig through per-model docs pages
  to find out n150 vs n300 vs p150x8
- a single `docs/host-config.md` covering hugepages + `/dev/tenstorrent`
  passthrough, which upstream docs spread across several pages

## Supported Hardware

Same boards as `tt-metal-toolboxes`, but note that model support is qualified
**per model + per device combo** via Tenstorrent's model spec JSONs — not
every model runs on every board. Check [Model Presets](#model-presets) below
before assuming a combination works.

## Quick Start

**Prerequisites:** host driver/firmware installed via `tt-installer` (same as
`tt-metal-toolboxes` — see [Host Configuration](#host-configuration)), plus
`/dev/hugepages-1G` available on the host.

```bash
toolbox create tt-vllm \
  --image ghcr.io/kikobuf/tt-vllm-toolboxes:latest \
  -- --device /dev/tenstorrent --group-add video --security-opt seccomp=unconfined

toolbox enter tt-vllm
```

*(Ubuntu users: use `distrobox create` / `distrobox enter` instead of `toolbox`.)*

### Launch a model server

Inside the toolbox, using the bundled wrapper script:

```bash
./scripts/run_server.sh \
  --model meta-llama/Llama-3.2-1B-Instruct \
  --tt-device n300
```

This is a thin wrapper around Tenstorrent's official image + `run.py`
orchestrator — see [`scripts/run_server.sh`](scripts/run_server.sh) for what
it does under the hood, or call `docker run` directly if you prefer (see
[Running the Server](#running-the-server)).

---

## Model Presets

Model → device compatibility is defined by Tenstorrent's model spec JSONs and
changes as new models get "uplifted" (their term for validated + optimized on
a given board). The table below is a snapshot — always check
[`docs/model-presets.md`](docs/model-presets.md) or the
[upstream model support docs](https://github.com/tenstorrent/tt-inference-server/tree/main/docs/model_support)
for the current list before assuming a combination works.

| Model                          | Recommended `--tt-device` | Notes                          |
| --------------------------------- | ---------------------------- | --------------------------------- |
| `meta-llama/Llama-3.2-1B-Instruct` | `n150`                        | Smallest, good first test         |
| `meta-llama/Llama-3.2-1B-Instruct` | `n300`                        | Also supported                    |
| `gemma-3-1b-it`                    | `n150`                        |                                    |
| `Qwen3-32B`                        | `p150x8`                      | Blackhole, multi-card             |

## Host Configuration

Same base driver/firmware setup as `tt-metal-toolboxes` — run `tt-installer`
on the host first. Additionally, the vLLM path needs:

### Hugepages

Tenstorrent's vLLM containers mount `/dev/hugepages-1G` for performance:

```bash
# check current hugepage config
grep Hugepagesize /proc/meminfo
cat /sys/kernel/mm/hugepages/hugepages-1048576kB/nr_hugepages

# allocate 1GB hugepages (example: 16 pages = 16GB)
echo 16 | sudo tee /sys/kernel/mm/hugepages/hugepages-1048576kB/nr_hugepages
```

See [`docs/host-config.md`](docs/host-config.md) for the full setup,
including making hugepage allocation persistent across reboots.

### HF_TOKEN

Most model pulls go through Hugging Face — set `HF_TOKEN` before launching:

```bash
export HF_TOKEN=hf_xxxxxxxxxxxx
```

---

## Running the Server

Direct `docker run` invocation (what `scripts/run_server.sh` wraps), following
Tenstorrent's official container interface. Tenstorrent doesn't publish a
`latest` tag for this image, so swap in a real tag — run
`scripts/get-latest-vllm-tag.sh` to fetch the current one, rather than
hardcoding the one-time example below:

```bash
docker run \
  --env "HF_TOKEN=$HF_TOKEN" \
  --ipc host \
  --publish 8000:8000 \
  --device /dev/tenstorrent \
  --mount type=bind,src=/dev/hugepages-1G,dst=/dev/hugepages-1G \
  --volume volume_id_llama32-1b:/home/container_app_user/cache_root \
  ghcr.io/tenstorrent/tt-inference-server/vllm-tt-metal-src-release-ubuntu-22.04-amd64:<tag> \
  --model meta-llama/Llama-3.2-1B-Instruct \
  --tt-device n150
```

Once running, the server exposes a standard OpenAI-compatible API on port 8000:

```bash
curl http://localhost:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model": "meta-llama/Llama-3.2-1B-Instruct", "messages": [{"role":"user","content":"hello"}]}'
```

## Distributed / Multi-Device

For larger models (e.g. `Qwen3-32B` on `p150x8`), the `--tt-device` flag itself
encodes the multi-card topology (e.g. `p150x8` = 8x Blackhole p150). Multi-card
chassis still need TT-Topology eth routing configured on the host first — see
[`tt-metal-toolboxes`'s host config doc](https://github.com/Kikobuf/tt-metal-toolboxes/blob/main/docs/host-config.md#4-multi-card-systems-quietbox--loudbox--galaxy)
for that step, since it's identical across both repos.

## Building Locally

This repo doesn't rebuild Tenstorrent's vLLM images from source by default —
it consumes their published `ghcr.io/tenstorrent/tt-inference-server` images
directly, since maintaining a parallel from-source vLLM build would duplicate
work Tenstorrent already does well. If you need a from-source vLLM build
(e.g. to patch the fork), see
[`docs/building-from-source.md`](docs/building-from-source.md).

## Keeping Updated

```bash
./refresh-toolboxes.sh
```

Pulls the latest tagged release from `ghcr.io/tenstorrent/tt-inference-server`
and recreates the toolbox container.

---

## Troubleshooting

- **Container starts but model fails to load** → check the model is actually
  supported on the `--tt-device` you specified; see
  [Model Presets](#model-presets).
- **Slow first request / OOM on load** → confirm hugepages are allocated
  correctly (see [Host Configuration](#host-configuration)).
- **`/dev/tenstorrent` not found** → host driver not installed; run
  `tt-installer` (same as `tt-metal-toolboxes`).
- **Model downloads fail** → check `HF_TOKEN` is set and has access to the
  model repo (some Llama checkpoints are gated).

---

## References

- [tenstorrent/tt-inference-server](https://github.com/tenstorrent/tt-inference-server) — upstream vLLM images + run.py orchestrator
- [tenstorrent/vllm](https://github.com/tenstorrent/vllm) — the vLLM fork itself
- [vLLM TT-Metal integration tech report](https://github.com/tenstorrent/tt-metal/blob/main/tech_reports/LLMs/vLLM_integration.md)
- [Model support docs](https://github.com/tenstorrent/tt-inference-server/tree/main/docs/model_support)
- [Tenstorrent Developer Hub](https://tenstorrent.com/developers)
- [Tenstorrent Discord](https://discord.gg/tenstorrent)

## Support

Hobby project, same spirit as `amd-strix-halo-toolboxes`, `intel-igpu-toolboxes`,
and `tt-metal-toolboxes`. Issues and PRs welcome.
