# Pre-release audit

## Observed
- Clean source history baseline, eight commits; tracked files reviewed for accidental private paths, credentials and URLs (no suspicious matches in the history scan). Manual final privacy review still required.
- Local address arguments validated before dispatch; subprocess uses argv, not a shell. Tooltip markup neutralized. No network requests.
- Before: geometry poll every 700 ms (about 85.7 calls/minute when multiple windows exist). 50 local IPC calls: median 2.43 ms, p95 4.25 ms, child CPU 0.119 s.
- After: event coalescing plus optional five-second fallback (12 calls/minute in quiet conditions; theoretical 86% reduction in periodic calls). Repeat 50-call IPC sample: median 2.57 ms, p95 5.16 ms, child CPU 0.138 s. These are IPC measurements, not whole-shell CPU/RAM/GPU benchmarks.
- Removed unused onscreen calculation, bounded display strings, guarded invalid geometry, clamped keyboard selection, added query timeout and pending refresh tracking.

## Release blockers
- Window drag-and-drop removed by design; the native bar retains widget dragging. Keyboard interaction still needs live verification.
- Verify multi-monitor and fullscreen behavior, large window counts, theme switching, and measured whole-shell CPU/RAM/GPU impact.
- Verify ordering and destination after each compositor swap under concurrent window changes.
- Marketplace submission requires public repo, root README/license/manifest, unique ID and fresh exact-commit security/compatibility scan and maintainer approval. See https://github.com/omacom/omarchy-plugin-marketplace/blob/main/SUBMISSION.md.
- No public release until these gates are met.

## Further evidence
- Latest history rechecked for credential-like strings, private paths and URLs; matches limited to public marketplace documentation. Author metadata uses GitHub noreply address. Preview cropped to the widget only, with no window titles or desktop contents.
- Live post-optimization 30-second sample (six 5-second windows): whole-shell mean CPU 1.6%, peak 6.8%, PSS 224.2 MiB. Earlier 10-second baseline 0.5% CPU, 243.5 MiB PSS; optimized 1.1%, 218.1 MiB. Different process lifetimes and workload prevent causal CPU/RAM claims.
- GPU utilization counters unavailable on this virtual GPU. Only one monitor attached; multi-monitor remains unverified.
- Manifest version 1.0.0 prepared, changelog and preview added. Not a published release.

- Native plugin manager removal and fresh installation from the private GitHub repository verified on Omarchy 4.6.0rc3-1. Removed original local install, checked directory absent, installed commit 927eb4a1f83fbc9b9e01233d82f1812d322b8bcf, validated manifest 1.0.0, enabled after omarchy.menu, restarted shell and inspected live bar screenshot. Original placement restored; private authentication required until publication.
