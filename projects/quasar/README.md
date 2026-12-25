# Quasar

![Quasar](thumbnail.png)

A rotating cloud of gas surrounds a bright jet. In **Uniforms → Quasar**, change `variant` to select a version from the video.

| Value | Effect |
| --- | --- |
| 0 | Quasar |
| 1 | Ice |
| 2 | Ring |
| 3 | Starburst |
| 4 | Voxels |
| 5 | Helix |
| 6 | Twins |
| 7 | Sparks |
| 8 | Comet |

Set `shear` to 0 to rotate the cloud as a unit. Raise it to 1 to make the outer clouds lag behind the core. Lower `waves` from 9 to 1 to remove the turbulence. `brightness` and `speed` are multipliers.

From the repository root, run `rau open projects/quasar`.

## Credits

WGSL port of the shader shown in XorDev’s [Quasar](https://x.com/XorDev/status/2136168950535012642) video.
