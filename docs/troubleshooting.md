# Troubleshooting Log

## 1. Empty folders missing from Git
- **Symptom:** `app/`, `infra/` and `scripts/` didn't appear in `git status`, while `docs/` did.
- **Cause:** Git tracks files, not folders. Empty directories are invisible to it.
- **Fix:** Added a `.gitkeep` placeholder file to each empty folder.
- **Lesson:** Git tracks content, not structure.
## 2. Secrets would have been copied into the image (prevented)
- **Risk:** `COPY . .` in the Dockerfile would have copied `app/.env`, including the database password, into the image.
- **Fix:** Added `app/.dockerignore` excluding `.env`, `.venv/`, `__pycache__/`, `.pytest_cache/` and `tests/`.
- **Verified:** Listed the image contents (`docker run --rm referral-tracker:dev ls -la /app`) and confirmed `.env` was absent.
- **Lesson:** Secrets are passed in at runtime (`--env-file`), never baked in at build time.

## 3. App container couldn't reach the database ("connection refused")
- **Symptom:** App container exited: `connection to server at "127.0.0.1", port 5432 failed: Connection refused`.
- **Cause:** Inside a container, `localhost` means the container itself, not the host. Postgres runs in a different container.
- **Fix:** Created a user-defined Docker network (`referrals-net`), connected both containers to it, and changed the host in `DATABASE_URL` to the container name.
- **Lesson:** Read the last line of a traceback first. Always ask "localhost from whose point of view?"

## 4. Database hostname not found ("Name or service not known")
- **Symptom:** After the network fix, startup failed with `Name or service not known`.
- **Investigation:** Checked four suspects one at a time: container state (`docker ps -a`), network membership (`docker network inspect`), hostname in config (`grep` on `.env`), and DNS resolution from inside the network (`socket.gethostbyname`).
- **Cause:** Two faults: a typo in the hostname (`referral-db` instead of `referrals-db`), and the database container was stopped.
- **Fix:** Corrected the hostname and started the container.
- **Lesson:** A changed error message means progress. Check every suspect, because more than one can be true.

## 5. Database healthcheck failed on first start
- **Symptom:** `docker compose up` failed with `dependency db failed to start: container is unhealthy`; the app stayed in "Created".
- **Investigation:** Postgres logs showed healthcheck probes arriving during first-time initialisation (`database "referrals" does not exist`, then `the database system is shutting down`).
- **Cause:** First-time database initialisation took longer than the healthcheck's ~25-second retry window.
- **Fix:** Added `start_period: 60s` so failed checks during startup don't count.
- **Lesson:** Read the dependency's own logs, not just Compose's summary.

## 6. Extremely slow disk I/O (root cause)
- **Symptom:** Even with `start_period`, the database took ~105s to become ready; the image build took ~13 minutes.
- **Investigation:** Postgres logs showed a 61s fsync of a small data directory and a 25s checkpoint to write 3 buffers, so this was host I/O, not configuration.
- **Cause:** A Kubernetes cluster (AWX from a previous lab) still running on Docker Desktop, competing for disk and memory.
- **Fix:** Stopped the cluster. Verified by timing a restart: whole stack healthy in 12.5s (was ~185s and failing); Postgres ready in under 1 second.
- **Lesson:** When config is ruled out by evidence, look one layer down, and check what else is running on the host.

## 7. Terraform looked for a provider called "nat"
- **Symptom:** `terraform init` failed: `provider registry does not have a provider named hashicorp/nat`.
- **Cause:** A resource type was written as `nat_gateway` instead of `aws_nat_gateway`. Terraform takes the provider name from the prefix before the first underscore.
- **Fix:** Corrected the resource type.
- **Lesson:** The error's suggested fix (`init -upgrade`) didn't apply. Find the cause before following the suggestion.