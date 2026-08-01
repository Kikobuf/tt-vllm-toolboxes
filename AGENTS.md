# AGENTS.md

Context for AI coding agents (Claude Code, etc.) working on this repo.

## What this repo is

Containerized `toolbox`/`distrobox` wrapper around Tenstorrent's **official**
vLLM-on-TT-Metal images (`tenstorrent/tt-inference-server`), not a from-scratch
build. Sibling repo `tt-metal-toolboxes` covers the native TT-Metal path
without vLLM.

## Key facts to keep in mind when editing

- Tenstorrent already publishes prebuilt images at
  `ghcr.io/tenstorrent/tt-inference-server/vllm-tt-metal-src-release-*`. This
  repo wraps those images; it does not rebuild vLLM or tt-metal from source
  by default. Don't add a from-source build path to the main workflow — that
  belongs in `docs/building-from-source.md` as an explicitly advanced,
  manual-only option.
- Model support is per model+device combo, defined by Tenstorrent's model
  spec JSONs (`--tt-device n150`, `n300`, `p150`, `p150x2`, `p150x8`, etc.).
  Never assume a model works on a device without checking
  `docs/model-presets.md` or the upstream model_support docs.
- Hugepages (`/dev/hugepages-1G`) are vLLM-specific and not needed by the
  native `tt-metal-toolboxes` repo — don't remove this from host-config docs
  thinking it's redundant with the other repo.
- `HF_TOKEN` is required for gated model downloads (most Llama checkpoints).
- Multi-card configs (`p150x8` etc.) still require TT-Topology eth routing on
  the host — this is shared with `tt-metal-toolboxes` and documented there;
  link to it rather than duplicating.

## Things NOT to do

- Don't merge this repo's scope with `tt-metal-toolboxes`. They're
  intentionally separate (vLLM/OpenAI-API serving vs. native TT-Metal demos).
- Don't claim a model/device combo works without a corresponding row in
  `docs/model-presets.md` or an upstream doc page confirming it.
- Don't silently bump the wrapped `tt-inference-server` tag in the Dockerfile
  without checking the upstream release notes for breaking changes to the
  `run.py` CLI or model spec JSON format.
