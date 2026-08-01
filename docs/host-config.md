# Host Configuration

## 1. Base driver/firmware setup

Identical to `tt-metal-toolboxes` — install Tenstorrent's driver/firmware
stack via `tt-installer` on the host before doing anything else:

```bash
curl -fsSL https://github.com/tenstorrent/tt-installer/releases/download/v2.1.0/install.sh -O
chmod +x install.sh
./install.sh --install-container-runtime=no
```

Verify with `tt-smi` before proceeding — if the board isn't visible on bare
metal, no amount of container configuration will fix it.

## 2. Hugepages (vLLM-specific)

Tenstorrent's vLLM containers expect `/dev/hugepages-1G` to be available and
mounted in. Check current allocation:

```bash
grep Hugepagesize /proc/meminfo
cat /sys/kernel/mm/hugepages/hugepages-1048576kB/nr_hugepages
```

Allocate hugepages (example: 16 x 1GB pages = 16GB total):

```bash
echo 16 | sudo tee /sys/kernel/mm/hugepages/hugepages-1048576kB/nr_hugepages
```

### Making it persistent across reboots

Add to `/etc/sysctl.d/99-hugepages.conf`:

```
vm.nr_hugepages_1G = 16
```

Or add a kernel boot parameter (GRUB):

```
default_hugepagesz=1G hugepagesz=1G hugepages=16
```

Then:

```bash
sudo grub2-mkconfig -o /boot/grub2/grub.cfg   # or update-grub on Ubuntu/Debian
sudo reboot
```

How many pages you need scales with model size — check the specific model's
doc page under `tt-inference-server/docs/model_support/` for the tested
config, since larger models (e.g. `Qwen3-32B` on `p150x8`) need more than the
16GB example above.

## 3. HF_TOKEN

```bash
export HF_TOKEN=hf_xxxxxxxxxxxx
```

Required for gated models (most Llama checkpoints). Persist it in your shell
profile if you'll be launching servers repeatedly.

## 4. Multi-card / distributed setups

Same as `tt-metal-toolboxes` — configure eth routing via TT-Topology before
attempting a multi-card `--tt-device` value like `p150x8`:
https://github.com/tenstorrent/tt-topology

## 5. Virtual machines

Same IOMMU/vIOMMU requirements as `tt-metal-toolboxes` apply here too — see
that repo's [host-config.md](https://github.com/Kikobuf/tt-metal-toolboxes/blob/main/docs/host-config.md#5-virtual-machines)
for the full explanation, since it's identical regardless of which runtime
(native TT-Metal vs vLLM) you're running on top.
