#!/usr/bin/env bash
#
# refresh-toolboxes.sh — pull the latest tt-vllm-toolboxes image and recreate
# the toolbox/distrobox container.
#
# Usage:
#   ./refresh-toolboxes.sh
#   ./refresh-toolboxes.sh <tag>   # pin a specific published tag, e.g. one
#                                  # listed at https://github.com/Kikobuf/tt-vllm-toolboxes/pkgs/container/tt-vllm-toolboxes

set -euo pipefail

REGISTRY="${TT_VLLM_TOOLBOXES_REGISTRY:-ghcr.io/kikobuf/tt-vllm-toolboxes}"
TAG="${1:-latest}"
CONTAINER_NAME="tt-vllm"

if command -v toolbox >/dev/null 2>&1; then
  TOOLCMD="toolbox"
elif command -v distrobox >/dev/null 2>&1; then
  TOOLCMD="distrobox"
else
  echo "Neither 'toolbox' nor 'distrobox' found on PATH. Install one first." >&2
  exit 1
fi

IMAGE="${REGISTRY}:${TAG}"

echo "==> Refreshing ${CONTAINER_NAME} (${IMAGE})"
docker pull "${IMAGE}" || podman pull "${IMAGE}"

if ${TOOLCMD} list 2>/dev/null | grep -q "${CONTAINER_NAME}"; then
  echo "    Removing existing container ${CONTAINER_NAME}"
  ${TOOLCMD} rm -f "${CONTAINER_NAME}" || true
fi

echo "    Creating ${CONTAINER_NAME}"
${TOOLCMD} create "${CONTAINER_NAME}" \
  --image "${IMAGE}" \
  -- --device /dev/tenstorrent --group-add video --security-opt seccomp=unconfined

echo "    Done. Enter with: ${TOOLCMD} enter ${CONTAINER_NAME}"
echo "    Then launch a server with: ./scripts/run_server.sh --model <id> --tt-device <device>"
