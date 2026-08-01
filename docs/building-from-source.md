# Building From Source (Advanced)

This repo consumes Tenstorrent's published `tt-inference-server` images by
default rather than rebuilding vLLM from source. Only go this route if you
need to patch the fork itself (e.g. testing an unmerged PR against
`tenstorrent/vllm`).

## Why this is different from tt-metal-toolboxes' source option

`tt-metal-toolboxes` offers a source build because tracking `tt-metal` main
for a not-yet-released fix is a common, low-risk need. Rebuilding
`tenstorrent/vllm` + `tt-metal` together from source is a heavier lift — both
repos need to be built and pinned to compatible commits, and Tenstorrent's own
README notes the vLLM fork tracks specific `tt-metal` releases (see the
"TT-Metalium Release" / "vLLM Tenstorrent Repo Release" columns in the
featured models table upstream). Mismatched pins between the two are a common
source of subtle bugs, so this path is intentionally not the default.

## If you still need it

1. Clone both repos at compatible pinned commits (check the upstream
   `tt-metal` README's "Featured Models" table for which vLLM fork commit
   pairs with which `tt-metal` release):

   ```bash
   git clone https://github.com/tenstorrent/tt-metal.git
   git clone https://github.com/tenstorrent/vllm.git
   ```

2. Build `tt-metal` from source first (see `tt-metal-toolboxes`'
   `docs/building.md` — same process).

3. Follow the vLLM TT plugin README for environment setup:
   https://github.com/tenstorrent/vllm/blob/dev/plugins/vllm-tt-plugin/README.md

4. If you get a working combination, consider contributing it back as a
   documented preset in this repo's `docs/model-presets.md`, noting both
   commit SHAs used.

This process is not automated by this repo's tooling — treat it as a manual,
advanced path rather than something `refresh-toolboxes.sh` or
`run_server.sh` support directly.
