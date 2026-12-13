# Scripts

`verify-godot.sh`: pinned Linux Godot release archive and executable integrity verification. Run with Bash in CI. No secret or binary committed.

`verify_original_rom.py`: read-only raw ROM fingerprint validation against the cataloged USA edition. Python 3; input remains local. See docs/specifications/original-reference-environment.md. Identity PASS does not validate provenance.

M2 simulation/recording: see [guide](../docs/guides/simulation-tools.md). Local test-only JSON trace runner; no APK runtime dependencies or network services.
