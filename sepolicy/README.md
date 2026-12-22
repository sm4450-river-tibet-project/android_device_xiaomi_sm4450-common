# sepolicy

Placeholder for device sepolicy.

The policy that ends up here must come from one of two sources, neither of which
exists yet:

1. `sepolicy/` in the vendor device tree once proprietary blobs are extracted
   (`extract-files.py` emits file_contexts and genfs_contexts entries), or
2. hand-authored `.te` rules for denials observed on a booting device.

Nothing is authored here in advance — guessed sepolicy is worse than absent
sepolicy because `dontaudit` rules hide the real denials.
