# GTB API Token / First-run Authentication Change Log

Baseline: user-provided GalleryToCbxWeb source, with the deployment changes carried forward from v4.

## Current behavior

- On a fresh install, GTB creates persistent `auth-state.json` with an empty administrator password and a random Service Access Token hash.
- The first browser visit displays the administrator setup page. The administrator chooses and confirms a password of at least 12 characters; no temporary password is generated, printed, or required.
- The setup endpoint is one-time: the initialized-state check and password write are protected by a process-wide lock. A second or concurrent setup attempt cannot replace the first password.
- Administrator passwords are stored as salted PBKDF2-SHA256 hashes (310,000 iterations).
- Existing valid authentication state is preserved across restart and upgrade. Older state files missing a Service Token hash are upgraded without discarding an existing administrator password.
- An unreadable or invalid authentication state file causes startup to fail closed rather than silently replacing credentials.
- The Service Token is generated with 256-bit cryptographic randomness; only a salted SHA-256 hash is persisted. The plaintext is not emitted during startup. An administrator can rotate it after login; the new value is shown once and immediately invalidates the previous value.
- `/api/v1/*` accepts only `X-GTB-Service-Token`; management APIs accept only the HttpOnly administrator cookie.

## Not yet verified

- .NET build and automated tests.
- Docker image build and container-level setup/login/token tests.
- iStoreOS real-host deployment and LAN-only exposure checks.
- Multi-instance deployment is not supported for first-run setup; run one GTB instance against a given config directory.

This is a development source package, not a production-accepted release until the tests above are completed with evidence.
