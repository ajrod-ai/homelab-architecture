# 0003 Docker in VMs, not LXC

Status: Accepted. A standing rule since at least 2026-10-25, when the repo audit checked against it. HA path decided 2026-11-01.

## Context

The three cluster nodes have an integrated GPU. A known reset bug with that class of AMD chip means it can't be passed through to a VM. So the one guest that needs the integrated GPU for acceleration has to be a container-style guest (LXC) with a device mapping, not a VM.

That left two kinds of guest to choose between. I wanted one rule that keeps the rest predictable.

## Decision

- **Compose stacks run inside VMs.** Not Docker inside an LXC.
- LXC is for small native services (the DNS pair) and for the one guest that needs the integrated GPU through a device mapping.
- Hosting is tracked **per guest**, not per node. Docs say which guest runs a service. Which node a guest sits on is live state, and the cluster API is the record.
- The path to availability is **ZFS storage replication plus Proxmox HA**, not Ceph. Ceph's storage cost was too high for three small nodes.

## Consequences

- A VM is a clean unit for snapshot backup, restore, and moving between nodes.
- The GPU-mapped guest only fails over if every node has the same device path and group ID. I checked that on 2026-11-11 and it holds.
- VMs cost more memory than containers. I shrank the ingress VM from 20 GB to 4 GB once I measured it.
- Single points of failure still need care. The ingress VM and the primary DNS share a node today. The DNS replica covers that gap, the ingress doesn't have one.
- HA isn't switched on yet. Some disks sit on storage that can't replicate and have to move first.

## What would change our mind

- A node with a GPU that can be passed to a VM. Then the exception goes away.
- A workload with many tiny containers where VM overhead hurts.
- A real HA test showing that replication gaps are too wide for the apps on it.

The notes record the rule and the GPU constraint. They don't record a longer argument for the rule, so treat the reasoning here as the constraint plus the operating benefits, not a full comparison.
