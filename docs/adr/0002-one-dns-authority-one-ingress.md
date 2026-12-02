# 0002 One DNS authority, one ingress

Status: Accepted. Decided 2026-11-09. Replica added 2026-11-10.

## Context

Names were coming from several places. The gateway had client DNS records, the DNS server had its own, and the public DNS host had more. Two things went wrong. A gateway record pointed a service name at the wrong host and fought with the DNS server. And a second DNS server set to a public resolver let clients skip the internal records and ad blocking whenever the primary was slow.

There was also a past outage. When the single DNS server crashed, the whole network went with it.

One more gotcha: a name that exists publicly but has no matching local record can leak internal clients out through the edge over IPv6.

## Decision

- **One DNS authority** answers every client lookup. The gateway does DHCP and fixed IPs only, with no client DNS records.
- **One web ingress.** Service names resolve to the reverse proxy. Machine names resolve to the machine.
- The public DNS host holds **public names only**. A public name also gets a local override on the internal DNS server.
- **A typed list in git is the source of truth**: one row per name, saying whether it's a machine or a service, whether it goes through the proxy, and whether it's public. Change the file first, then apply it. A small script renders the DNS config from it.
- Names are flat: `name.example.com`. No bare names and no second internal zone.
- A **replica** DNS server is overwritten from the primary on a schedule. Edits happen on the primary only.

## Consequences

- Any name question has one place to look.
- The replica covers a crash, and the pair is spread across nodes.
- A bad edit to the list still reaches both servers. The list is reviewed like any other change.
- Anyone adding a service has to do three things: add the row, add the proxy host, add the local override. A drift checker is on the to-do list.

## What would change our mind

- A second site or a second admin. Then split DNS with delegated zones is worth the added moving parts.
- Services that move between hosts often enough that a hand-edited list can't keep up. Then service discovery earns its place.
