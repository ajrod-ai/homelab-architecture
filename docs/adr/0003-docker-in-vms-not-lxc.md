# 0003 Docker in VMs, not LXC

Status: Accepted. A standing rule since at least 2026-10-25, when the repo audit checked against it. HA path decided 2026-11-01.

## Context

Proxmox treats LXC as system containers that share the host kernel. Docker and other application containers are a different job. Proxmox's own guidance is to run those inside a QEMU VM, not in an LXC. A VM gives stronger isolation from the shared host kernel and can live-migrate. Docker inside an unprivileged LXC needs nesting turned on, plus a `keyctl` workaround, and Proxmox's own OCI application containers are still a tech preview.

Sources, docs version 9.3.1 (25 Nov 2026):

- [Proxmox Container Toolkit](https://pve.proxmox.com/pve-docs/chapter-pct.html)
- [Proxmox FAQ: LXC vs Docker](https://pve.proxmox.com/pve-docs/chapter-pve-faq.html)

The three cluster nodes have an integrated GPU. A known reset bug with that class of AMD chip means it can't be passed through to a VM. That creates one exception to the rule.

## Decision

- **Compose stacks run inside VMs.** Not Docker inside an LXC.
- **The exception is Plex.** The family uses it as their media server, so it runs as a native install in an LXC, with the integrated GPU mapped in for hardware transcoding.
- LXC is also used for small native services (the DNS pair).
- Hosting is tracked **per guest**, not per node. Docs say which guest runs a service. Which node a guest sits on is live state, and the cluster API is the record.
- The path to availability is **ZFS storage replication plus Proxmox HA**, not Ceph. Ceph's storage cost was too high for three small nodes.

## Consequences

- A VM is a clean isolation boundary, and it can live-migrate, which matches what Proxmox recommends.
- Plex only fails over if every node has the same device path and group ID. I checked that on 2026-11-11 and it holds.
- VMs cost more memory than containers. I shrank the ingress VM from 20 GB to 4 GB once I measured it.
- Single points of failure still need care. The ingress VM and the primary DNS share a node today. The DNS replica covers that gap, the ingress doesn't have one.
- HA isn't switched on yet. Some disks sit on storage that can't replicate and have to move first.

## What would change our mind

- Proxmox's OCI application containers leave tech preview and cover the isolation and live-migration cases.
- A node with a GPU that can be passed to a VM. Then Plex can move into a VM too.
- A workload with many tiny containers where VM overhead hurts.
- A real HA test showing that replication gaps are too wide for the apps on it.
