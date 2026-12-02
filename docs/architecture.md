# Architecture

All names and addresses are placeholders. The real lab differs in detail, not in shape.

## Overview

```mermaid
flowchart TB
    internet((Internet))
    cf["Public edge<br/>tunnel + access policy on admin paths"]
    internet --> cf

    subgraph lan["Home network 10.0.10.0/24"]
        direction TB
        gw["Gateway<br/>DHCP and fixed IPs only"]
        dns["dns-1 + dns-2<br/>single DNS authority"]
        ingress["ingress-vm<br/>reverse proxy, the only web ingress"]

        subgraph cluster["Proxmox cluster"]
            direction TB
            node1["node-1"]
            node2["node-2"]
            node3["node-3"]
            subgraph guests["Guests"]
                identity["identity-vm<br/>OIDC provider"]
                appvm["app-vm<br/>Docker Compose apps"]
                autovm["automation-vm<br/>Git server, n8n, monitoring"]
            end
        end

        nas[("nas<br/>local backups")]
        gpu["gpu-box<br/>bare-metal Linux, local AI"]
    end

    b2[("Offsite object storage<br/>encrypted restic repos")]

    cf --> ingress
    gw -. leases .-> dns
    dns -- "all names resolve to" --> ingress
    ingress --> appvm
    ingress --> identity
    ingress --> autovm
    appvm -- "OIDC sign-in" --> identity
    autovm -- "PR, merge, pull" --> appvm
    autovm -- "PR, merge, pull" --> identity
    appvm -. "nightly vzdump" .-> nas
    appvm == "nightly restic" ==> b2
    autovm == "nightly restic" ==> b2
    identity == "nightly restic" ==> b2
    autovm -- "private jobs" --> gpu
    node1 --- guests
    node2 --- guests
    node3 --- guests
```

How to read it:

- **Ingress.** Every web request, from inside or outside, lands on one reverse proxy. Public names reach it through a tunnel, so nothing forwards a port from the internet.
- **DNS.** The gateway hands out leases and fixed IPs. It doesn't serve names. The DNS pair answers everything, and the replica is overwritten from the primary.
- **Identity.** Family apps send people to the OIDC provider and take the result. Admin-only web tools sit behind an access policy at the edge instead.
- **Deploys.** Each host's compose folder is a clone of a repo. A change is a pull request, a merge, then a pull on the host.
- **Backups.** The NAS is a convenience copy. The offsite repos are the ones I trust, because they've been restored.
- **GPU box.** It isn't in the cluster. It serves private, high-volume jobs and nothing depends on it being up.

## Sign-in flow

```mermaid
sequenceDiagram
    autonumber
    actor U as Family member
    participant A as App
    participant P as OIDC provider
    participant G as Social login

    U->>A: Open the app or the phone client
    A->>U: Redirect to the provider
    U->>P: Authorize
    P->>G: Sign in with an approved address
    G-->>P: Identity
    P->>P: Check allowlist and group
    P-->>A: ID token with group claim
    A-->>U: Signed in, app keeps its own session
```

The app does the OIDC work itself. No proxy sits in front and rewrites requests, so phone clients behave. The reasoning is in [ADR 0001](adr/0001-oidc-in-the-app-not-a-gate.md).

## Address plan

| Range | Use |
|---|---|
| `10.0.10.0/24` | Servers and infrastructure guests |
| `10.0.20.0/24` | Trusted client devices |
| `10.0.30.0/24` | Guest Wi-Fi, no route to the above |

These ranges are examples. They aren't the real plan.
