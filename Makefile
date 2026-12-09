.PHONY: generate-surfaces verify-generated validate-claude-plugin validate-antigravity-plugin validate-json test-skills

test-skills:
	npm test

generate-surfaces:
	scripts/generate-surfaces.sh

verify-generated:
	scripts/verify-generated.sh

validate-json:
	jq empty surfaces/codex-cli/.codex-plugin/plugin.json
	jq empty plugins/boltz-api-cli/.codex-plugin/plugin.json
	jq empty surfaces/antigravity/plugin.json
	jq empty plugins/boltz-antigravity/plugin.json

validate-claude-plugin:
	claude plugin validate .
	claude plugin validate plugins/boltz

validate-antigravity-plugin:
	agy plugin validate --strict plugins/boltz-antigravity
