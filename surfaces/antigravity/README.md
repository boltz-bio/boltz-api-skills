# Boltz

Run Boltz biomolecular modeling workflows directly from Google Antigravity.
This plugin bundles eight skills that drive the [`boltz-api`](https://install.boltz.bio) CLI to prepare inputs, estimate job costs before submission, run predictions and design jobs, and download results.

**Full guide:** [Agent integrations for the Boltz API](https://api.boltz.bio/docs/guides/agent-integrations/)

## Workflows

| Skill | What it does |
|---|---|
| `boltz-cli-setup` | Install, update, verify, and authenticate the `boltz-api` CLI. |
| `boltz-structure-and-binding` | Predict the 3D structure of a defined complex and optionally score binding. |
| `boltz-small-molecule-screen` | Rank an existing SMILES library against a target. |
| `boltz-small-molecule-design` | Generate novel small-molecule binders. |
| `boltz-small-molecule-adme` | Estimate Tier-1 ADME (solubility, permeability, logD) from bare SMILES. |
| `boltz-protein-screen` | Rank an existing protein, peptide, antibody, or nanobody library against a target. |
| `boltz-protein-design` | Design novel peptide, antibody, nanobody, or custom-protein binders. |
| `boltz-check-status` | List jobs, inspect progress, resume downloads, or recover results. |

## Prerequisites

Install the `boltz-api` CLI on your `PATH`:

**macOS and Linux:**

```sh
curl -fsSL https://install.boltz.bio/boltz-api/install.sh | sh
```

**Windows PowerShell:**

```powershell
irm https://install.boltz.bio/boltz-api/install.ps1 | iex
```

Verify the installation and authenticate with device-code login (or set `BOLTZ_API_KEY`):

```sh
boltz-api --version
boltz-api auth login --device-code
```

You can also ask the agent to run `boltz-cli-setup` to walk through installation and authentication.

## Example usage

Once `boltz-api` is installed and authenticated, describe your workflow in natural language. The agent selects the right skill, builds the input payload, shows a cost estimate before submitting paid jobs, and downloads results automatically when the job finishes:

- *Predict EGFR L858R binding to osimertinib*
- *Design nanobodies for a SARS-CoV-2 RBD epitope*
- *Design selective JAK2 small-molecule binders*
- *Estimate solubility, permeability, and logD for these 50 SMILES*

See the [Boltz API agent integrations guide](https://api.boltz.bio/docs/guides/agent-integrations/) for end-to-end examples and documentation.
