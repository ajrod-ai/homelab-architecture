# Backup job

The nightly pattern, in four steps:

1. `pre-backup.sh` dumps databases to a folder on the host.
2. The restic container reads app data and the dumps, read-only, and writes an encrypted snapshot to object storage.
3. It prunes to 7 daily, 4 weekly and 12 monthly snapshots.
4. It sends a heartbeat to a push monitor, only on success. If the heartbeat stops, the monitor emails you.

Run it from cron or a systemd timer on the host: `pre-backup.sh`, then `docker compose run --rm restic`.

## Restore drill

A backup counts after a restore. Do this yearly, and after any key change:

1. Use a machine that isn't the backup host. Use only your printed recovery sheet: repository URL, repository password, access key.
2. `restic snapshots` and pick one.
3. `restic restore <id> --target /tmp/restore-test`.
4. Load the database dump into a scratch database. Open a restored file. Compare against the source.
5. Write down the date, the machine you used, and what you found.

Keep a bucket rule that retains prior object versions for 30 days. It covers a bad prune.

See [ADR 0005](../../docs/adr/0005-backups-count-after-a-tested-restore.md).
