#!/usr/bin/env bash
#
# run_server.sh — thin wrapper around Tenstorrent's official vLLM-on-tt-metal
# container so launching a model server matches the ergonomics of the other
# toolbox repos in this family.
#
# Usage:
#   ./run_server.sh --model <hf-model-id> --tt-device <device> [--tag <image-tag>] [--port <port>]
#
# Example:
#   ./run_server.sh --model meta-llama/Llama-3.2-1B-Instruct --tt-device n150

set -euo pipefail

IMAGE_REPO="ghcr.io/tenstorrent/tt-inference-server"
TAG="latest"
PORT="8000"
MODEL=""
TT_DEVICE=""

usage() {
  echo "Usage: $0 --model <hf-model-id> --tt-device <device> [--tag <image-tag>] [--port <port>]"
  echo ""
  echo "  --model      Hugging Face model ID (e.g. meta-llama/Llama-3.2-1B-Instruct)"
  echo "  --tt-device  Target device (n150, n300, p150, p150x2, p150x8, ...)"
  echo "  --tag        tt-inference-server image tag (default: latest)"
  echo "  --port       Host port to publish (default: 8000)"
  echo ""
  echo "See docs/model-presets.md for known-good model/device combinations."
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --model) MODEL="$2"; shift 2 ;;
    --tt-device) TT_DEVICE="$2"; shift 2 ;;
    --tag) TAG="$2"; shift 2 ;;
    --port) PORT="$2"; shift 2 ;;
    -h|--help) usage ;;
    *) echo "Unknown argument: $1" >&2; usage ;;
  esac
done

if [[ -z "$MODEL" || -z "$TT_DEVICE" ]]; then
  echo "Error: --model and --tt-device are required." >&2
  usage
fi

if [[ -z "${HF_TOKEN:-}" ]]; then
  echo "Warning: HF_TOKEN is not set. Gated models (e.g. Llama) will fail to download." >&2
fi

if [[ ! -e /dev/hugepages-1G ]]; then
  echo "Warning: /dev/hugepages-1G not found. See docs/host-config.md to allocate hugepages." >&2
fi

# Sanitize model name for use as a volume ID
VOLUME_ID="volume_id_$(echo "$MODEL" | tr '/' '-' | tr '[:upper:]' '[:lower:]')"

echo "==> Launching ${MODEL} on ${TT_DEVICE} (image tag: ${TAG})"

docker run \
  --env "HF_TOKEN=${HF_TOKEN:-}" \
  --ipc host \
  --publish "${PORT}:8000" \
  --device /dev/tenstorrent \
  --mount type=bind,src=/dev/hugepages-1G,dst=/dev/hugepages-1G \
  --volume "${VOLUME_ID}:/home/container_app_user/cache_root" \
  "${IMAGE_REPO}/vllm-tt-metal-src-release-ubuntu-22.04-amd64:${TAG}" \
  --model "${MODEL}" \
  --tt-device "${TT_DEVICE}"
