# Pre-release audit

## Observed
- Clean source history baseline, eight commits; tracked files reviewed for accidental private paths, credentials and URLs (no suspicious matches in the history scan). Manual final privacy review still required.
- Local address arguments validated before dispatch; subprocess uses argv, not a shell. Tooltip markup neutralized. No network requests.
- Before: geometry poll every 700 ms (about 85.7 calls/minute when multiple windows exist). 50 local IPC calls: median 2.43 ms, p95 4.25 ms, child CPU 0.119 s.
- After: event coalescing plus optional five-second fallback (12 calls/minute in quiet conditions; theoretical 86% reduction in periodic calls). Repeat 50-call IPC sample: median 2.57 ms, p95 5.16 ms, child CPU 0.138 s. These are IPC measurements, not whole-shell CPU/RAM/GPU benchmarks.
- Removed unused onscreen calculation, bounded display strings, guarded invalid geometry, clamped keyboard selection, added query timeout and pending refresh tracking.

## Release blockers
- Left-button drag is intercepted by the native bar even with modifiers; omStrip now uses middle-button drag exclusively. Physical drag/drop and keyboard interaction still need live verification.
- Verify multi-monitor and fullscreen behavior, large window counts, theme switching, and measured whole-shell CPU/RAM/GPU impact.
- Verify ordering and destination after each compositor swap under concurrent window changes.
- Marketplace submission requires public repo, root README/license/manifest, unique ID and fresh exact-commit security/compatibility scan and maintainer approval. See https://github.com/omacom/omarchy-plugin-marketplace/blob/main/SUBMISSION.md.
- No public release until these gates are met.
