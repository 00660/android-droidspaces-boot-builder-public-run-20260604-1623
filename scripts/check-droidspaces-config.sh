#!/usr/bin/env bash
set -euo pipefail

CONFIG_FILE="${1:?usage: check-droidspaces-config.sh <kernel .config>}"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "missing config file: $CONFIG_FILE" >&2
  exit 2
fi

value_of() {
  local key="$1"
  local line
  line="$(grep -E "^${key}=" "$CONFIG_FILE" || true)"
  if [[ -n "$line" ]]; then
    printf '%s' "${line#*=}"
    return
  fi
  if grep -Eq "^# ${key} is not set$" "$CONFIG_FILE"; then
    printf 'n'
    return
  fi
  printf ''
}

require_y() {
  local key="$1" value
  value="$(value_of "$key")"
  if [[ "$value" != "y" ]]; then
    echo "missing required Droidspaces kernel option: $key=y (actual: ${value:-absent})" >&2
    return 1
  fi
}

require_n() {
  local key="$1" value
  value="$(value_of "$key")"
  if [[ -n "$value" && "$value" != "n" ]]; then
    echo "Droidspaces requires $key disabled (actual: $value)" >&2
    return 1
  fi
}

warn_y() {
  local key="$1" value
  value="$(value_of "$key")"
  if [[ "$value" != "y" ]]; then
    echo "warning: optional Droidspaces feature is not built in: $key=y (actual: ${value:-absent})" >&2
  fi
}

require_any_y() {
  local label="$1"
  shift
  local key value
  for key in "$@"; do
    value="$(value_of "$key")"
    if [[ "$value" == "y" ]]; then
      return 0
    fi
  done
  echo "missing required Droidspaces kernel capability: $label (expected one of: $*)" >&2
  return 1
}

failed=0

for key in \
  CONFIG_IKCONFIG \
  CONFIG_IKCONFIG_PROC \
  CONFIG_SYSCTL \
  CONFIG_SYSVIPC \
  CONFIG_POSIX_MQUEUE \
  CONFIG_NAMESPACES \
  CONFIG_PID_NS \
  CONFIG_UTS_NS \
  CONFIG_IPC_NS \
  CONFIG_CGROUPS \
  CONFIG_CGROUP_DEVICE \
  CONFIG_CGROUP_PIDS \
  CONFIG_MEMCG \
  CONFIG_DEVTMPFS \
  CONFIG_OVERLAY_FS \
  CONFIG_TMPFS_POSIX_ACL \
  CONFIG_TMPFS_XATTR \
  CONFIG_SECCOMP \
  CONFIG_SECCOMP_FILTER \
  CONFIG_NET_NS \
  CONFIG_VETH \
  CONFIG_BRIDGE \
  CONFIG_NETFILTER \
  CONFIG_NF_CONNTRACK \
  CONFIG_NF_NAT \
  CONFIG_NETFILTER_XTABLES \
  CONFIG_NETFILTER_XT_MATCH_ADDRTYPE \
  CONFIG_IP_NF_IPTABLES \
  CONFIG_IP_NF_FILTER \
  CONFIG_IP_NF_NAT; do
  require_y "$key" || failed=1
done

require_any_y \
  "iptables/nftables MASQUERADE target" \
  CONFIG_NETFILTER_XT_TARGET_MASQUERADE \
  CONFIG_IP_NF_TARGET_MASQUERADE \
  CONFIG_NFT_MASQ || failed=1

require_n CONFIG_ANDROID_PARANOID_NETWORK || failed=1

for key in \
  CONFIG_CGROUP_SCHED \
  CONFIG_FAIR_GROUP_SCHED \
  CONFIG_CGROUP_FREEZER \
  CONFIG_CGROUP_NET_PRIO \
  CONFIG_FW_LOADER \
  CONFIG_FW_LOADER_USER_HELPER \
  CONFIG_FW_LOADER_COMPRESS \
  CONFIG_BRIDGE_NETFILTER \
  CONFIG_NETFILTER_ADVANCED \
  CONFIG_NF_TABLES \
  CONFIG_NF_CONNTRACK_NETLINK \
  CONFIG_NF_NAT_REDIRECT \
  CONFIG_IP_ADVANCED_ROUTER \
  CONFIG_IP_MULTIPLE_TABLES \
  CONFIG_NF_CONNTRACK_IPV4 \
  CONFIG_NF_NAT_IPV4 \
  CONFIG_NETFILTER_XT_TARGET_TCPMSS \
  CONFIG_NETFILTER_XT_TARGET_REJECT \
  CONFIG_NETFILTER_XT_TARGET_LOG \
  CONFIG_NETFILTER_XT_MATCH_CONNTRACK \
  CONFIG_NETFILTER_XT_MATCH_MULTIPORT \
  CONFIG_NETFILTER_XT_MATCH_RECENT \
  CONFIG_IP_SET \
  CONFIG_IP_SET_HASH_IP \
  CONFIG_IP_SET_HASH_NET \
  CONFIG_NETFILTER_XT_SET; do
  warn_y "$key"
done

if [[ "$failed" -ne 0 ]]; then
  exit 1
fi

echo "Droidspaces hard requirements are enabled in $CONFIG_FILE"
