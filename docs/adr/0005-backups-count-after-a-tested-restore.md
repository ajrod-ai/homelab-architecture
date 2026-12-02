# 0005 A backup counts after a tested restore

Status: Accepted. Offsite live 2026-10-26. Rule set 2026-10-27. Restore drill passed 2026-11-04.

## Context

Before 2026-10-26 the setup was 2-2-0: two copies on different media (mirrored disks, plus guest backups to the NAS), no offsite. The NAS was a single point of failure for every backup, and it's the next piece of hardware due for replacement.

Backups that were never restored are guesses. The first design used the NAS vendor's backup tool. Restoring from it needs that vendor's software, so I dropped it.

## Decision

- **Nightly encrypted restic** from each Docker host to object storage. A pre-backup hook dumps databases first. A database gets a dump, not a copy of live files. The git server dumps itself before its run.
- **A weekly offsite copy of every guest**, plus a nightly tarball of each cluster node's config.
- **Retention:** 7 daily, 4 weekly, 12 monthly. The bucket also keeps prior object versions for 30 days. Object Lock and write-only keys were dropped because they break restic, and the version rule replaces them.
- **A different provider from the one that fronts DNS, the tunnel, and the edge.** One vendor account problem shouldn't take out both access and recovery.
- **Done means four things:** the data is under a backed-up path, it goes offsite to the same repo, the restore path is written down, and the job has a push monitor that alerts by email when it goes quiet.
- **The drill:** restore from object storage on a machine that isn't the backup host, using only a printed recovery sheet. Repeat yearly and after any key change.
- A guest-level restore is proven too: restore a backup to a temporary VM, check it, delete it.

## Consequences

- Restores need only an open tool, a repo password, and a key. They don't depend on the NAS.
- Recovery times in my notes are targets until a drill measures them. I label them that way.
- The printed sheet is a risk in itself. It has to be kept current when keys change.
- Nightly jobs and the monitor add work to every new service. That's the price of "done".

## What would change our mind

- A failed drill. That outranks every other priority.
- Data growth that makes offsite cost or restore time unacceptable.
- A provider incident or a change in terms.
