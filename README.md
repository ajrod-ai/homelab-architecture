# homelab-architecture

How I run a family homelab like a small production shop, and why I made each call.

I'm a technical seller with an identity background (OIDC and SAML, 6+ years), not a full-time engineer. I run this lab to stay hands-on with the same problems customers bring to architecture workshops: who gets in, how you prove a backup works, and where private data is allowed to go. This repo is the writeup. It holds no live configs.

## Goals

1. **Reliability.** A bad night shouldn't turn into a lost weekend.
2. **Security.** Nothing is exposed until identity is in front of it.
3. **Privacy.** Private data stays in the house unless there's a reason.
4. **Low operating effort.** The family uses it. They shouldn't have to know how it works.

## What's in the lab

| Piece | What it does |
|---|---|
| Proxmox cluster, 3 nodes | Runs the guests. ZFS mirrors on every node. |
| Docker inside VMs | Every Compose stack runs in a VM. |
| Media server (Plex) | Family streaming. The one LXC exception, with the iGPU mapped in for transcoding. |
| One reverse proxy | The only web ingress, inside and outside. |
| One internal DNS authority | Pi-hole, with a replica. Every internal name comes from one typed list. |
| Authentik | The OIDC provider. Family apps sign in through it. |
| Self-hosted Git | Holds every stack. Changes go PR, merge, then pull on the host. |
| Encrypted offsite backups | Nightly restic to object storage. Restores are tested, not assumed. |
| Monitoring | Uptime Kuma with push heartbeats from every backup job. |
| n8n | Automation glue and release-feed alerts. |
| A separate GPU box | Bare-metal Linux for local AI. Not part of the cluster. |

The diagram is in [docs/architecture.md](docs/architecture.md). Names and addresses are placeholders (`node-1`, `example.com`, `10.0.10.0/24`).

## Decisions

Each one has the context, what I chose, what it costs, and what would change my mind.

- [0001 OIDC in the app, not a gate in front of it](docs/adr/0001-oidc-in-the-app-not-a-gate.md)
- [0002 One DNS authority, one ingress](docs/adr/0002-one-dns-authority-one-ingress.md)
- [0003 Docker in VMs, not LXC](docs/adr/0003-docker-in-vms-not-lxc.md)
- [0004 Secrets outside git, pinned images, deploy by pull](docs/adr/0004-secrets-outside-git-pinned-images.md)
- [0005 A backup counts after a tested restore](docs/adr/0005-backups-count-after-a-tested-restore.md)
- [0006 Local AI for private work, cloud for everyday work](docs/adr/0006-local-ai-for-private-cloud-for-everyday.md)

## Examples

Generic skeletons with pinned example tags and `${VAR}` placeholders:

- [examples/app-with-oidc](examples/app-with-oidc): an app behind the reverse proxy with OIDC settings and file-based secrets.
- [examples/backup-job](examples/backup-job): the nightly backup pattern, with a database dump first and a heartbeat last.

## What's not done

- Proxmox HA with ZFS replication is the chosen path. It isn't switched on yet.
- The restore drill has passed once. I repeat it yearly and after any key change.
- Recovery times in my notes are goals until a drill measures them.

## Licence

MIT. See [LICENSE](LICENSE).
