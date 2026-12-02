# 0004 Secrets outside git, pinned images, deploy by pull

Status: Accepted. Image pinning 2026-10-26. Secrets manager retired 2026-10-28. Deploy by pull 2026-11-02. Release feeds 2026-11-03.

## Context

Everything runs from Git, so Git has to be safe to share with a second operator and safe to restore from. Three habits kept causing trouble: floating image tags, hand edits on hosts, and secrets in places that get copied.

I also ran a secrets manager. It had no consumers. It ran on a floating tag, needed a manual unseal after every restart, and had gone about four months unpatched. For a few secrets in a small lab, it was more risk than help.

## Decision

- **Secrets stay out of every repo.** Each stack has a `.env.example` with key names and empty values. Real values live in untracked files or in root-owned files outside the checkout, mode 600, and containers read them as files. The password manager holds the human copy.
- **Pin every image tag.** No `:latest`. Databases are pinned by digest. Updates go one PR at a time.
- **Hosts deploy by pull.** Every compose folder is a clone of its repo. A change is a PR, a merge, a pull on the host, then `docker compose up -d`. Nobody edits compose on a host. A top-level project `name:` keeps volume names stable.
- **Retire the secrets manager.** Secrets sit in env files and file secrets, inside the encrypted backups.
- **Stay aware of updates** with RSS release feeds that feed one alert workflow, plus a weekly check and a monthly review. I tried bot-driven version-bump PRs and dropped them (2026-11-10), because the feeds already covered awareness.
- `.gitignore` blocks env files, databases, keys, and Terraform state.

## Consequences

- A repo can be reviewed or shared without scrubbing.
- A rebuild is clone, add secrets, `up -d`.
- Pins go stale unless someone watches. The feeds and the monthly review are that job.
- Emergency hand edits on a host are tempting. The rule means the next pull would overwrite them.
- Without a secrets manager there's no automatic rotation. Rotation is a manual task.

## What would change our mind

- More operators, more services, or a need for short-lived credentials. JIT secrets are interesting. They aren't needed yet.
- A secrets count high enough that file handling becomes the error source.
