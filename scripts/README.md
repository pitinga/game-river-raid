# Scripts

`verify-godot.sh`: pinned Linux Godot release archive and executable integrity verification. Run with Bash in CI. No secret or binary committed.

`verify_original_rom.py`: read-only raw ROM fingerprint validation against the cataloged USA edition. Python 3; input remains local. See docs/specifications/original-reference-environment.md. Identity PASS does not validate provenance.

M2 simulation/recording: see [guide](../docs/guides/simulation-tools.md). Local test-only JSON trace runner; no APK runtime dependencies or network services.

`simulation/audit_classic_state.py`: offline audit of archived original events, independently extracted native counters/PF pointers and actual Godot replay export. Use `--original events.jsonl.gz --native native.jsonl --candidate candidate.jsonl --trace input-trace.json --result result.json --output new-report.json`. Inputs stay restricted; no network, ROM, expected-state injection or new dependencies. Reports 58 mapped comparisons/frame, SHA256s, mismatch counts, first difference and nonzero mismatch exit. Reconstructs historical register residue solely from ordered candidate rows; not a full-RAM or audiovisual acceptance gate.

`prepare_evaluation_build.py --build-type EVALUATION --evaluation-days 30`: stamp UTC em checkout privado descartável imediatamente antes de import/export. `--build-type RELEASE` restaura stamp neutro. Sem rede ou dependências; não versionar stamp datado.
