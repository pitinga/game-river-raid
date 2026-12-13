# Auxiliary validation tools

Development-only cache, outside gameplay and APK distribution. Godot 4.7.2 stable (standard Linux x86_64) matches AGENTS.md and scripts/verify-godot.sh. Official release, size, SHA-256 and pinned SHA-512 in toolchain.json. No runtime upgrade.

The original archive is stored using Git LFS, not a normal Git blob. Retrieve only the exact tool:

```sh
git lfs pull --include="tools/auxiliary/godot/Godot_v4.7.2-stable_linux.x86_64.zip" --exclude=""
cd tools/auxiliary
sha256sum --check SHA256SUMS
sha512sum --check SHA512SUMS
```

Extract into a new local directory after verification. Run the version check and headless tests with the local executable; do not install globally. Keep the upstream MIT license and third-party notices (https://godotengine.org/license/). Do not include the cache in exports. The one-shot [acquisition and transport run 49177244632](https://github.com/pitinga/game-river-raid/actions/runs/49177244632) succeeded, the original LFS archive was published and verified in the local sandbox. Godot version, source-tree identity, import and four headless test scripts passed locally. The temporary workflow has been removed; see HANDOFF.md for provenance and session-specific paths. Use the documented LFS artifact handoff when local networking is unavailable. No paid storage upgrade, new credentials or merge authorized.
