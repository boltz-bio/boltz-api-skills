# Boltz Antigravity Plugin

Use this plugin for Boltz biomolecular modeling workflows through the `boltz-api` CLI.

## Skill Routing

Use the bundled `boltz-*` skills for workflow details:

- `boltz-cli-setup`: install, update, verify, or authenticate `boltz-api`.
- `boltz-structure-and-binding`: predict one defined complex or dock one ligand.
- `boltz-small-molecule-screen`: rank an existing SMILES library against a target.
- `boltz-small-molecule-design`: generate novel small-molecule binders.
- `boltz-small-molecule-adme`: predict Tier-1 ADME (solubility, permeability, logD) from bare SMILES, no target.
- `boltz-protein-screen`: rank an existing protein, peptide, antibody, or nanobody library.
- `boltz-protein-design`: design novel protein, peptide, antibody, or nanobody binders.
- `boltz-check-status`: list jobs, inspect progress, resume downloads, or recover results.

## Operating Rules

- Paid workflows must run `estimate-cost` first and wait for explicit user confirmation before `start`.
- Use `boltz-cli-setup` for missing CLI, old CLI, PATH, auth, browser-login, or sandbox failures.
- Prefer `boltz-api auth login --device-code` for interactive auth; `BOLTZ_API_KEY` is the API-key fallback.
- Keep payloads, embedded input files, and output roots on absolute paths.
- Use the same slug as `--idempotency-key` on `start` and `--name` on `download-results`.
- When a skill says to run `boltz-api download-results` in background or non-blocking mode, use Antigravity's native background shell execution: call `run_command` with a short wait so the command continues as a managed background task and notifies automatically on completion. Do not append shell `&`, `nohup`, `setsid`, or `disown`.
- After starting a background download, report the job ID, run name, output directory, and the `download-status` command without polling in a loop.
- For progress checks, prefer `boltz-api --format json download-status --name "<run-name>" --root-dir "<absolute-root>"` before remote API calls.
