# Android Droidspaces Boot Builder

Public GitHub Actions build repository for LineageOS boot images with Droidspaces-oriented kernel configuration.

The repository keeps only lightweight build inputs:

- LineageOS build recipes
- Droidspaces kernel config fragment
- mkbootimg tools
- GitHub Actions workflows

It does not store ROM zips, source checkouts, unpacked boot images, or built boot images in git.

## Build

Run `.github/workflows/build-lineage-vendors-ready.yml` manually.

Inputs:

- `vendors`: optional comma-separated vendor_short values; empty builds all ready arm64 recipes.
- `devices`: optional comma-separated codenames or `vendor_short/codename` entries.
- `max_parallel`: maximum parallel GitHub runner jobs.

Each successful job publishes a GitHub Release containing:

- `<public-models>-lineage-<version>-<date>-droidspaces-boot.img`
- matching `.sha256`
- final kernel `.config`
- resolved recipe JSON

Release tags use:

```text
lineage-<version>-<date>-<public-models>-droidspaces-boot
```

## Droidspaces Kernel Target

The build merges `config/docker-required.fragment`, which is extended for Droidspaces requirements:

- namespaces and IPC
- cgroup device/pids/memory
- devtmpfs
- OverlayFS
- seccomp
- veth/bridge/netfilter/NAT
- Android paranoid network disabled where supported

`scripts/check-droidspaces-config.sh` blocks releases when hard Droidspaces requirements are not present in the final kernel `.config`.
