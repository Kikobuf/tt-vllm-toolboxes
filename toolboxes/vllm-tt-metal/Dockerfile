# tt-vllm toolbox
#
# Thin wrapper around Tenstorrent's official vLLM-on-tt-metal image so it can
# be used with `toolbox`/`distrobox` the same way the AMD Strix Halo and
# Intel iGPU toolboxes are used. Tenstorrent already builds and publishes
# these images (see tenstorrent/tt-inference-server); we do not rebuild vLLM
# or tt-metal from source here.

# Tenstorrent never publishes a "latest" tag for this upstream image, so
# this default is just a point-in-time fallback (for local/manual builds
# without the build-arg set). CI auto-detects the current tag via
# scripts/get-latest-vllm-tag.sh rather than relying on this staying current.
ARG TT_INFERENCE_SERVER_TAG=0.14.0-80180b9-7678b70
FROM ghcr.io/tenstorrent/tt-inference-server/vllm-tt-metal-src-release-ubuntu-22.04-amd64:${TT_INFERENCE_SERVER_TAG}

LABEL org.opencontainers.image.source="https://github.com/Kikobuf/tt-vllm-toolboxes"
LABEL org.opencontainers.image.description="Tenstorrent vLLM TT-Metal image, packaged for toolbox/distrobox"

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
        sudo \
        curl \
        vim \
        htop \
        jq \
        && rm -rf /var/lib/apt/lists/*

# Convenience CLI for querying the model preset table at runtime
COPY --chown=root:root scripts/list-presets.sh /usr/local/bin/list-presets
RUN chmod +x /usr/local/bin/list-presets

# The upstream entrypoint (run_vllm_api_server.py) is preserved; this image
# only adds toolbox ergonomics on top. See scripts/run_server.sh for the
# recommended invocation pattern from the host side.
