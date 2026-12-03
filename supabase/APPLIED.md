# What has been run on the live database

Tick these off as you run them. `sync-updates.py` reads this file, so anything
listed here is reported as "commit only, already applied" in the upload batch,
and anything not listed is reported as still needing a run in Supabase.

To run one: Supabase > SQL Editor > New query > paste the file > Run.

- [x] fix-permissions.sql
- [x] migrate-v1.2.sql
- [x] migrate-v1.3.sql
- [ ] migrate-v1.11.sql

`schema.sql` is never on this list. It is the whole schema from scratch, kept
current, for setting up a fresh project in one go. Do not run it against the
live database.
