# 3D Fire

![3D Fire](thumbnail.png)

The shader traces rays through a tapered flame. In **Uniforms → 3D Fire**, set `taper` to 0 to see the underlying cylinder, or increase `twist` to wind the flame more tightly. Lower `waves` from 15 to 2 to remove the ripples. `brightness` and `speed` are multipliers.

From the repository root, run `rau open projects/3d-fire`.

## Credits

WGSL port of the shader shown in XorDev’s [Math is beautiful](https://x.com/XorDev/status/2135570031555514519) video.
