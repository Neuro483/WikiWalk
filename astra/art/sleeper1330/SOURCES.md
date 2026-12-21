# The Sleeper, articulation pass
- Original mesh is the project's existing art/sleeper.obj: Flying Cthulhu, see credits.txt (inherited provenance/licensing). It has not been replaced by generated content.
- sleeper-rig.glb embeds its existing geometry with a new 23-bone anatomical skin and per-vertex rest coordinates. Reproducible Blender derivation: blender -b --python derive_blender.py -- ../sleeper.obj sleeper-rig.glb
- Performance is key-directed in press/sea_performance1330.gd and samples by absolute time, including on backward seeks. The standalone appendages, ship and rubber duck are previous art.
- Wet-skin and coat fabric are existing Brown Leather and Denim Fabric photos from Poly Haven by Rob Tuytel under CC0 1.0; see art/surface914/SOURCES.md. The previous WRAD hands remain.

- Large-creature pass: preserves the same GLB, scales its rig and adds two tactile dark submerged legs with planted feet; their modeled joints use the existing wet-hide material. The detached surface tentacles are no longer staged in this shot. No asset was removed from the project.
