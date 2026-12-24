#!/usr/bin/env python3
"""按 tailnet hostname 解析节点当前 IPv4（改自 talos-prod 的 talos/scripts/talnet-ip.py）。

桥接会重建 tailnet 设备，IP 不是稳定事实，所以运行时从 `tailscale status --json` 取。
用法：python3 scripts/talnet-ip.py [tailscale-hostname]，默认 talos-poc-cp。
"""
import json
import subprocess
import sys


def main() -> int:
    name = sys.argv[1] if len(sys.argv) > 1 else "talos-poc-cp"
    out = subprocess.run(["tailscale", "status", "--json"], capture_output=True, text=True, check=True)
    ts = json.loads(out.stdout)
    devs = list((ts.get("Peer") or {}).values())
    if ts.get("Self"):
        devs.append(ts["Self"])
    found = [d for d in devs
             if d.get("HostName") == name or str(d.get("HostName", "")).startswith(name + "-")]
    found.sort(key=lambda d: (bool(d.get("Online")), str(d.get("HostName", "")).count("-")),
               reverse=True)
    for d in found:
        for addr in d.get("TailscaleIPs") or []:
            if ":" not in addr:
                print(addr)
                return 0
    print("tailnet device not found: " + name, file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
