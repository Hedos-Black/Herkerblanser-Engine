# Herkerblanser Engine

A from-scratch C++20 software rendering and 3D geometry engine: no third-party
dependencies, no GPU required, deterministic output.

Status: **v1.18.0 — release build.** The engine compiles to a single `hbe.exe`.
It rasterizes PBR scenes with shadow mapping, supersampling, image and procedural
textures, normal maps and alpha cutouts, and it also path traces the same scenes
through a BVH with next-event estimation and a denoiser. Display output can be
tonemapped with ACES or a Hable filmic curve, or written as scene-referred linear
exposure-free OpenEXR for compositing. Lighting can come from an
HDR environment (RGBE loading, prefiltered mips, spherical-harmonic irradiance),
geometry from CSG booleans, Catmull-Clark subdivision and region operators, motion
from keyframed instance and camera tracks rendered as frame sequences. Dielectric
materials refract, tint and reflect in both the rasterizer and the path tracer.
Skeletal meshes deform through a CPU bone hierarchy with linear blend skinning and
rotation keyframe clips, both as still poses and as a real-time viewer demo; a
separate 2D bone runtime drives skinned Canvas2D characters with its own screen-space
rig, and a versioned text save format is shared by 2D and 3D code.
Scenes round-trip through OBJ, PLY, a JSON scene document and GLB, and scenes import
from GLB/glTF and multi-material OBJ; posters, HUD overlays, flat graphics, vector
artwork and dithered pixel art are drawn by the same binary. A playable arcade
game (`hbe game`) is built from the same Canvas2D API and the same deterministic
math, with a Win32 window, combo scoring, a rapid-fire star power-up and a
headless screenshot mode. An interactive
Win32 window orbits, pans and zooms the same scenes in real time, and scenes can be
written as plain text in a small modeling language that rebuilds live while you
edit the script. The language now has scalar and vector math, ring placement, orbit-camera
helpers, `if`/`else` conditionals, arrays, user functions and imports. The same
scripts drive 3D scenes and 2D Canvas2D drawings, and `hbe studio` opens them in a
small code IDE with a live viewport: edit on the left, see the result on the right,
compile on Ctrl+B. The studio gives the code editor the dominant column, stacks the
live view above the compiler log, prints instance coordinates in the viewport and
forwards keyboard input to scripted games. `hbe check` validates a script without
rendering it.

![showcase](out/showcase.png)

## Build

Windows release build (MSVC, no CMake/ninja needed — the script calls `cl.exe` directly):

```bat
scripts\build.cmd clean
```

This is an optimized shipping build: `/O2 /Ob2 /MD /DNDEBUG`, no PDB, no debug CRT.
It produces `build\hbe.exe` and `build\hbe_tests.exe` and configures the MSVC
environment itself through `vcvars64.bat`. `hbe version` reports the build config:

```
Herkerblanser Engine 1.18.0 (release)
```

`scripts\build.cmd` without `clean` reuses the intermediate objects for quick
incremental rebuilds.

`scripts\package.cmd` runs the release build and writes
`dist\hbe-1.18.0-win64.zip` with the CLI, the test binary, its fixtures, the docs
and the `Unblock.cmd` / `PLAY.cmd` helpers.

Standard CMake build (defaults to Release when no build type is given):

```bat
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
```

## Windows SmartScreen

`hbe.exe` is an unsigned local build, so a downloaded zip carries the Mark-of-the-Web
and Windows SmartScreen may show **Windows protected your PC / 发布者: 未知**.
That prompt is about publisher identity, not a virus scan result. Three ways through:

1. Click **更多信息 → 仍要运行** once.
2. Run `Unblock.cmd` from the extracted folder; it calls `Unblock-File` on both
   executables and removes the Mark-of-the-Web.
3. Run `PLAY.cmd`, which unblocks the binaries and opens the scripted Starfall demo
   in HBE Studio.

Removing the prompt entirely requires Authenticode code signing with a trusted
certificate; this project has no certificate, so the helper scripts are the honest
offline solution. Verifying a build before running it is still worthwhile:
`certutil -hashfile hbe.exe SHA256` should match the hash published with the release.

## Usage

```bat
hbe version
hbe render --scene showcase --width 1280 --height 720 --samples 2 --out out\showcase.png
hbe render --scene showcase --tonemap filmic --out out\showcase_filmic.png
hbe render --scene showcase --exr --out out\showcase_linear.exr
hbe render --scene materials --out out\materials.png
hbe render --scene studio --width 1600 --height 900 --samples 3
hbe render --scene texture --width 1280 --height 720 --out out\texture.png
hbe render --obj model.obj --width 1024 --height 1024 --out out\model.png
hbe render --obj model.obj --texture brick.png --uv-scale 3 --out out\brick.png
hbe render --scene detail --hud --out out\detail_hud.png
hbe render --scene boolean --out out\boolean.png
hbe render --scene subdiv --out out\subdiv.png
hbe render --scene modeling --out out\modeling.png
hbe render --scene glass --out out\glass_raster.png
hbe trace --scene glass --samples 96 --out out\glass_trace.png
hbe render --scene skin --out out\skin.png
hbe skin --frames 48 --hud --out out\skin_frames
hbe sheet --dir out\skin_frames --cols 8 --out out\skin_sheet.png
hbe view --skin
hbe export --scene showcase --out out/showcase.json
hbe gltf --scene showcase --out out/showcase.glb
hbe import out\detail.glb out\imported\detail.json
hbe render --doc out/showcase.json --width 1920 --height 1080 --out out/hero.png
hbe boolean subtract a.obj b.obj out.obj
hbe subdiv cube.obj smooth.obj 3
hbe extrude tower.obj tower_tall.obj 1.4 y 0.5
hbe inset tower_tall.obj tower_roof.obj 0.12 y 0.35
hbe trace --scene showcase --samples 256 --out out\trace.png
hbe trace --doc out/showcase.json --width 1920 --height 1080 --samples 512
hbe render --scene ibl --out out\ibl.png
hbe render --scene ibl --env daylight.hdr --exposure 0.8 --out out\ibl_day.png
hbe env --preset studio --out out\studio.hdr --preview out\studio.png
hbe render --scene turntable --time 1.4 --out out\turntable.png
hbe sequence --scene turntable --out out\frames --width 640 --height 360 --samples 1
hbe sheet --dir out\frames --cols 8 --out out\sheet.png
hbe poster --width 1600 --height 1000 --out out\poster.png
hbe poster --style flat --out out\flat.png
hbe poster --style vector --out out\vector.png
hbe pixel --palette dusk --scale 6 --out out\pixel.png
hbe game
hbe game --headless --frames 300 --out out\starfall.png
hbe walk2d --frames 8 --out out\walk2d.png
hbe sprite examples\sprite_run.png --frame-width 96 --frame-height 96 --out out\sprite_frames.png
hbe view --scene showcase
hbe view --doc out\showcase.json --width 1600 --height 900 --scale 0.7
hbe model examples\city.hbm --render out\city.png
hbe view --model examples\city.hbm
hbe check examples\city.hbm
hbe canvas examples\canvas_sunset.hbm --out out\canvas_sunset.png
hbe play examples\game_starfall.hbm --frames 240 --shot out\game_starfall.png
hbe studio examples\city.hbm --width 1400 --height 860
hbe bench
hbe info model.obj
hbe convert model.obj model.ply
```

Render options: `--width`, `--height`, `--samples` (supersampling), `--threads`,
`--exposure`, `--shadow-size`, `--no-shadows`, `--texture <path>`, `--uv-scale <f>`,
`--doc <file.json>`, `--env <file.hdr>`, `--time <seconds>`, `--hud` (composite a 2D
overlay), `--stats` (per-stage timings), `--tonemap aces|filmic`, and `--exr`
(scene-referred linear output; also selected by an `.exr` output path).

Model options: `--out <file.json>` (default `out/<script>.json`), `--render <file.png>`
plus the render options above. Canvas options: `--out <file.png>` (default `out/canvas.png`).
`hbe check <script.hbm>` compiles a script and prints the mesh/instance/triangle counts
or a `line:column` error, without writing any output. Studio options: `--width`,
`--height`, `--shot <file.png>` (headless screenshot of the current script).
Viewer options: `--scene`, `--obj`, `--doc`, `--model`, `--skin` (real-time 3D bones), `--fly` (start in first person),
`--env`, `--width`, `--height`,
`--scale` (internal resolution multiplier), `--shadow-size`, `--no-shadows`.
Controls: drag to orbit, right-drag to pan, wheel to zoom, R resets, S toggles
shadows, space pauses animation playback, F toggles first-person fly mode (WASD
to move, mouse to look, Space jumps), Esc quits.

Scenes: `showcase`, `materials`, `studio`, `texture`, `detail`, `boolean`,
`subdiv`, `modeling`, `ibl`, `turntable`, `glass`, `skin`. `hbe bench` prints the per-stage
breakdown.

Trace options: `--width`, `--height`, `--samples` (rays per pixel), `--bounces`,
`--threads`, `--exposure`, `--aperture` (lens radius), `--focus` (focus distance), `--seed`,
`--env`, `--time`, `--scene`, `--obj`, `--doc`, `--out`, `--tonemap aces|filmic`, `--exr`.

Sequence and sheet options: `--scene`, `--doc`, `--obj`, `--env`, `--out <dir>`,
`--start`, `--end` (frame indices), `--fps`, `--width`, `--height`, `--samples`, `--hud`;
`--cols`, `--gap`, `--padding` for the contact sheet. Skeleton: `hbe skin --frames`,
`--fps`, `--duration`, `--width`, `--height`, `--samples`, `--hud`, `--out <dir>`. Pixel art: `--palette`
(dusk|pico8|gameboy|mono), `--scale`, `--width`, `--height`. Posters: `--style dark|flat|vector`.
Game options: `--width`, `--height`, `--seed`, `--headless`, `--frames`, `--scale`, `--out`.
Controls: A/D or arrows move, Space fires, P pauses, R restarts, Esc quits.

## Architecture

```
src/hbe/
  core/     math (Vec/Mat/Quat/Aabb), PNG/TGA/PPM I/O, inflate, JSON, Radiance HDR,
            logging, parallel_for
  geom/     indexed triangle meshes, primitives, OBJ/PLY I/O, booleans, subdivision,
            region operators (extrude, inset), skeleton/skinning
  scene/    cameras, lights, materials, instances, JSON scene documents, keyframe
            animation tracks, GLB/glTF and OBJ+MTL importers
  render/   HDR framebuffer, triangle rasterizer, PBR shading, textures,
            environment maps, renderer, BVH and the CPU path tracer
  gfx2d/    Canvas2D (SDF shapes, Bezier paths, clip stack, blend modes,
            gradients, blur, 5x7 text), palettes, dithering, pixel-art scenes,
            the 2D bone runtime and linear blend skinning
  model/    the .hbm language: lexer, parser, evaluator, geometry/math/2D builtins,
            arrays, user functions, imports, and the public check/canvas entry points
  net/      UDP sockets shared by 2D and 3D code
  game/     InputMap, the 3D player controller and the deterministic Starfall simulation
  app/      demo scenes, the poster/HUD/pixel/vector/walk-cycle compositors, the
            Win32 viewer, the HBE Studio code IDE and the Starfall front end, CLI
tests/      dependency-free test harness (1528 checks: PNG fixtures, CSG volumes,
            subdivision, operators, JSON, scene documents, GLB container, HDR and
            environment maps, animation sampling, palette quantisation, canvas paths
            and blend modes, BVH against brute force, a deterministic path trace,
            model-language scripts (arrays, functions, imports, loops, conditionals),
            Canvas2D script output, UDP transport, sprite import, UV projection, a
            deterministic Starfall game simulation, the 2D bone runtime and save files,
            and a golden-image comparison of the showcase render, an EXR round-trip and
            the filmic curve)
```

Pipeline per frame:

1. `Framebuffer` is allocated at `width*samples x height*samples` (HDR linear).
2. Sky background is ray-cast per pixel from the camera basis.
3. Instance vertices are transformed and projected once into screen space, with a
   per-instance screen-space y band for whole-instance culling per row tile.
4. A directional-light orthographic depth map is rasterized in the same parallel
   row tiles (alpha cutouts cast cutout shadows). The light frustum is fitted to the
   instances that actually cast shadows, so large receivers do not blur the map.
5. Geometry is rasterized in parallel row tiles with a depth buffer,
   perspective-correct attributes, per-triangle texture LOD and near-plane clipping.
6. `resolve()` applies exposure and ACES or filmic tonemapping through a
   4097-entry sRGB lookup table, then box-downsamples, both in parallel. `--exr`
   bypasses this step and writes the scene-referred linear buffer instead.

Shading is metallic-roughness PBR: GGX distribution, Smith-GGX correlated
visibility, Schlick Fresnel, hemisphere ambient, and an analytic sky reflection.
Tangent-space normal maps and alpha cutoffs are applied per fragment.

## Textures

`Texture` holds linear-space RGB texels with bilinear sampling and repeat,
clamp, or mirror wrapping. Materials sample
`albedo_texture` at `uv * uv_scale + uv_offset` and multiply the result by
`albedo`, so the material colour acts as a tint.

`scripts`-free PNG, TGA, and PPM/PGM loading goes through `read_image`
(`core/inflate.cpp` implements DEFLATE, so no zlib dependency).

Procedural generators in `render/texture.cpp`:

| Helper | Purpose |
| --- | --- |
| `make_checker(size, cells, a, b)` | antialiased two-tone checker (4x4 supersampled) |
| `make_uv_grid(size, cells)` | calibration grid: shows UV orientation and seams |
| `make_gradient(size)` | vertical two-colour ramp |
| `make_noise(size, seed, a, b)` | three-octave value noise |

When no environment map is bound, `Scene::ground_albedo` feeds an analytic
floor term in `environment_radiance()`: metals mirror a lit floor instead of
coming out black.

Each texture builds a box-filtered mip chain when it is created (half resolution
per level down to 1x1, alpha included). The rasterizer derives one LOD per
triangle from the screen-space UV footprint, clamps it to the chain, and shades
through `sample_lod()` trilinear filtering; alpha cutouts sample
`sample_alpha_lod()` with the same level. That removes most of the shimmer and
moire that plain bilinear sampling produces on distant floors and walls.

## Asset import

`hbe import` turns an external asset into an editable scene document:

```bat
hbe import model.glb out\imported\model.json
hbe import model.obj out\imported\model.json
hbe render --doc out\imported\model.json --width 1280 --height 720
```

glTF 2.0 (`.glb`, or `.gltf` with an external `.bin`) is read directly from the
container: accessors with byteStride and normalized integer components, node TRS
or matrix hierarchies, base-colour/metallic-roughness/emissive/normal textures,
alpha MASK cutoffs, sampler wrap modes, perspective cameras and
KHR_lights_punctual. Each mesh primitive becomes its own mesh and instance.

OBJ import understands MTL: `o`/`g`/`usemtl` become separate instances, `Kd`,
`Ke`, `Ns`, `Pr`/`Pm`, `map_Kd`, `norm` and `map_Bump` are applied, and height
maps are converted to normal maps. Phong exponents map to roughness through
`sqrt(sqrt(2 / (Ns + 2)))`.

Textures may be PNG, TGA, PPM or PGM and are decoded inside the engine. JPEG is
not supported yet; the importer reports it instead of failing silently.

Limitations: imported files carry no skinning data yet (the engine-side skeleton is
separate), alpha BLEND materials import as
opaque with a warning, and Draco-compressed primitives are skipped.

## Solid modeling

`geom/csg.h` implements union, difference, and intersection with a BSP tree per
solid (the csg.js approach): both operands become convex polygons, each tree
clips the other's polygons, and the surviving polygons are reassembled. Newly
cut faces take the cutting plane's normal, so bores and fillets shade correctly.

```bat
hbe boolean subtract cube.obj drill.obj bored_cube.obj
```

The `boolean` demo scene builds all three objects that way at startup: a bored
cube, a sphere drilled along three axes, and an intersection-rounded cube with a
hole. Inputs must be closed (watertight) and consistently wound; the converter
re-orients polygons by their vertex normals so primitives with explicit normals
work either way. Two bugs worth remembering are fixed here: BSP children must be
created lazily (a null child means "solid interior"), and clip traversal must
discard polygons behind a leaf instead of keeping them.

## Subdivision

`geom/subdiv.h` exposes one entry point:

```cpp
Mesh catmull_clark(const Mesh& input, i32 iterations = 1);
```

Each pass welds the input by position (1e-5 buckets), builds an edge table, and
emits one quad per triangle corner, split into two triangles. Face points are
triangle centroids; interior edge points average the two endpoints and the two
adjacent face points; vertices follow the Catmull-Clark rule, with separate
weights on borders (1 or 2 border edges) so open meshes and plane cards keep
their boundary. The output is welded again and re-normalled, so vertices are
shared and shading is smooth.

UVs are interpolated with the same weights, so textured subdivision works. There
are no creases yet: a cube becomes a sphere-like blob within three iterations.

```bat
hbe subdiv cube.obj smooth.obj 2
```

The `subdiv` scene shows one cube at 0, 1, 2 and 3 iterations side by side; every
object is rescaled so only the silhouette changes, not the size.

## Scene documents

`hbe export` serializes the whole scene to JSON: camera, environment, textures,
materials, meshes and instances. Textures are written as PNG files next to the
document (`<name>_tex/`), so procedural *and* derived textures (normal maps, leaf
cards) survive a round trip through 8-bit sRGB without extra metadata.

```bat
hbe export --scene showcase --out out\showcase.json
hbe render --doc out\showcase.json --out out\showcase.png
```

The format is versioned (`"format": "hbe.scene"`, `"version": 1`), starts from
defaults for any missing field, and stores meshes as flat position/normal/uv/index
arrays. Because it is plain JSON, scenes can be authored by scripts or edited by
hand; `hbe render --doc` validates indices and reports the first structural error.
Round-tripping `showcase` renders bit-identical output, and a textured scene stays
within one 8-bit step per channel (max 5/255, mean 0.16/255).

## glTF / GLB export

`hbe gltf` writes a scene as a self-contained glTF 2.0 binary: one node per
instance, one mesh per (mesh, material) pair, PNG textures embedded in the BIN
chunk. Materials carry base color, metallic/roughness, emissive, normal maps with
the engine's `normalTexture.scale`, and `alphaMode: MASK` + `alphaCutoff` for
cutout leaves.

```bat
hbe gltf --scene detail --out out\detail.glb
```

`detail` (5 meshes, 7 textures) becomes a 5.0 MB GLB. Blender 5.2 imports it with
materials, UVs and alpha cutouts intact — the leaf cards keep their silhouette and
the wall keeps its normal-mapped bevels — which is the round-trip check used during
development. glTF is Y-up right-handed like the engine, so no axis conversion is
applied; matrices are transposed to column-major on the way out, and index buffers
stay 32-bit.

## Mesh operators

`geom/ops.h` implements region operators on a triangle selection:

```cpp
std::vector<u32> select_triangles_by_normal(const Mesh& mesh, const Vec3& direction,
                                            f32 cos_threshold = 0.5f);
Mesh extrude_region(const Mesh& mesh, const std::vector<u32>& triangles, f32 distance);
Mesh inset_region(const Mesh& mesh, const std::vector<u32>& triangles, f32 amount);
```

A selection is resolved once into its area-weighted normal and centroid plus the set
of boundary edges (edges used by exactly one selected triangle). `extrude_region`
duplicates the selection, offsets it along that normal, and stitches a quad along
every boundary edge; `inset_region` pulls boundary vertices toward the centroid in
the tangent plane and stitches the same ring, so the result stays watertight and
keeps the original silhouette. Both end by welding and recomputing smooth normals.

```bat
hbe extrude in.obj out.obj 1.4 y 0.5
hbe inset in.obj out.obj 0.12 y 0.35
```

`<value> [axis] [cos]` where `cos` is the normal threshold used to build the
selection. The `modeling` scene is the reference test: a 9x9 plaza grid has 18 cells
extruded into blocks and their roofs inset, which is exactly the workflow a real
editor would script.

UV projection is the companion operator for texturing generated geometry (CSG and
subdivision inherit whatever UVs their inputs had, which is often none at all):

```cpp
Mesh uv_box(const Mesh& mesh, f32 scale = 1.0f);              // per-face box projection
Mesh uv_planar(const Mesh& mesh, i32 axis, f32 scale = 1.0f); // 0=x, 1=y, 2=z
```

`uv_box` picks the dominant axis of each triangle's normal, unwraps the triangle in
that plane and duplicates its corners so seams stay sharp; `uv_planar` keeps vertices
shared and only rewrites UVs (smooth shading, single projection). In the modeling
language they are `uv_box(mesh, scale)` and `uv_planar(mesh, "x", scale)`.

```bat
hbe uv out\imported\box.obj out\imported\box_uv.obj box y 3.0
hbe render --obj out\imported\box_uv.obj --texture out\imported\box_texture.png
```

![box projected UVs](out/uv_box.png)

## Transmission and refraction

`Material` carries two extra fields for dielectrics: `transmission` (0 = opaque,
1 = fully transmissive) and `ior` (index of refraction). The Fresnel term switches
to a dielectric F0 of `((ior - 1) / (ior + 1))^2` instead of the 0.04 plastic default,
and diffuse albedo is scaled by `1 - transmission`, so glass does not also look
diffusely lit.

| Field | Default | Meaning |
| --- | --- | --- |
| `transmission` | 0 | fraction of light that refracts instead of diffusing |
| `ior` | 1.5 | index of refraction (1.33 water, 1.45 glass, 1.52 crown) |

The two renderers handle the term differently:

- **Rasterizer** (`shading.cpp`) traces one refracted direction per fragment into the
  analytic environment/floor term and tints it by `lerp(white, albedo, transmission)`.
  It reads as glass from reflections and the bent environment, but it cannot show
  objects behind the surface.
- **Path tracer** (`pathtrace.cpp`) adds a real dielectric bounce: Snell refraction with
  total internal reflection, radiance carried through the surface, and tinted
  transmission. Background geometry is genuinely visible through the glass.

Both are exposed in the modeling language: `material(colour, roughness, metallic,
transmission, ior)`.

```bat
hbe render --scene glass --out out\glass_raster.png
hbe trace --scene glass --samples 96 --bounces 6 --out out\glass_trace.png
```

![glass rasterizer](out/glass_raster.png)

![glass path traced](out/glass_trace.png)

## 2D canvas

`gfx2d/canvas.h` is an immediate-mode drawing API that renders into an
internally supersampled RGBA8 image and resolves with a box downsample. Shapes
are signed-distance fields, so circles, arcs, rounded rectangles and capsule
lines antialias themselves at any supersample level.

| Call | Purpose |
| --- | --- |
| `fill_rect`, `fill_rect_gradient` | rectangles and vertical ramps |
| `fill_circle`, `stroke_circle`, `stroke_arc` | discs, rings, round-capped arcs |
| `fill_round_rect`, `stroke_round_rect`, `shadow_round_rect` | cards with soft drop shadows |
| `draw_line`, `stroke_polyline`, `fill_polygon`, `fill_triangle` | path work |
| `fill_radial_glow` | additive light pools |
| `blit` | composites arbitrary images (used for HUD over renders) |
| `draw_text`, `draw_text_centered` | built-in 5x7 bitmap font |
| `begin_path`, `move_to`, `line_to`, `quadratic_to`, `cubic_to`, `close_path` | Bezier path authoring |
| `fill_path`, `stroke_path` | nonzero-winding fill, round-joined stroke |
| `push_clip_rect`, `push_clip_path`, `pop_clip`, `reset_clip` | intersected clip stack |
| `set_blend_mode` | Normal, Multiply, Screen, Overlay, Add |

Colours are straight sRGB with straight alpha; `blend_pixel` is source-over in
premultiplied form. The blend modes use the W3C separable formulas on sRGB values,
and `Normal` is byte-identical to the pre-v1.5 path. The font is uppercase-only
(lowercase is folded), which keeps the binary dependency-free.

Paths are flattened adaptively with a tolerance of `max(0.02, 0.35 / ss)` user
pixels and rasterised with four sub-scanlines per row; the clip stack stores an
8-bit coverage mask at supersampled resolution, intersected on push and applied
inside `blend_pixel`, so it clips fills, strokes, text, glows and blits alike.

`app/poster.cpp` draws the 1600x1000 dark poster and the flat colour poster, while
`app/vector_art.cpp` builds the vector poster from clipped gradient ribbons, Screen
stripes, cubic handles and a striped disc. `composite_hud()` draws the corner
brackets and caption bar used by `--hud`.

```bat
hbe poster --style dark --out out\poster.png
hbe poster --style flat --out out\flat.png
hbe poster --style vector --out out\vector.png
hbe canvas examples\canvas_sunset.hbm --out out\canvas_sunset.png
hbe studio examples\canvas_sunset.hbm
```

Canvas2D is also exposed to the `.hbm` language (`canvas`, `clear`, `rect`, `circle`,
`line`, `text`, `sprite`), so a drawing can be a plain text file that `hbe canvas`
compiles to PNG and `hbe studio` previews live in its 2D pane. See
[Code-first modeling](#code-first-modeling).

### Scripted games

A canvas script can also define `fn tick(dt) { ... }`. `CanvasGame` keeps the
top-level globals alive between ticks, so counters, arrays and positions persist,
and `hbe play` runs the loop headlessly:

    hbe play examples\game_starfall.hbm --frames 240 --fps 60 --out out\play --shot out\game_starfall.png

`push(xs, value)` is the one mutating builtin: it appends to the caller's actual
array, which is what makes projectile or enemy lists work across ticks. A frame
sequence is written as `frame_0000.png`; `--shot` writes only the final frame.
[examples/game_starfall.hbm](examples/game_starfall.hbm) is a 640x360 starfield with
array-backed rocks, an eight-slot bullet pool, collision hits, score and shield pips.
In `hbe studio` the same script is playable: click the view pane, steer with `A`/`D`
or the arrow keys, and fire with `Space`. `key(name)` reads held state and
`key_pressed(name)` is a one-tick edge. `log(...)` lines appear in the studio log
pane, and `bbox(mesh)` reports a mesh extent for numerical checks.

![scripted game](out/game_starfall.png)

![vector poster](out/vector.png)

## Image-based lighting

`render/environment.h` holds an equirectangular radiance map with a
prefiltered mip chain and nine spherical-harmonic coefficients. `core/hdr.h`
reads and writes Radiance RGBE files itself: the `#?` header, the
`FORMAT=32-bit_rle_rgbe` line, the `-Y h +X w` resolution line, and both
new-style per-channel RLE and flat scanlines. A float radiance triple is packed with
`frexp` into a shared exponent plus three mantissas, so highlights survive at 8
bits per channel.

Conventions: `u = 0.5 + atan2(x, z) / 2pi` and `v = 0.5 - asin(y) / pi`, so +Z
sits at the centre of the image, v = 0 is the zenith, and v = 1 looks straight down.
`build()` generates the 2x2 box-filtered mip chain and projects the map onto
SH. `sample()` is bilinear with wrap; `sample_lod()` blends two mips, which
gives rough metals a blurred reflection; `irradiance()` evaluates the L2
convolution (`Y00 + (2/3)Y1 + (1/4)Y2`) and returns E/pi, ready to multiply by
`albedo * (1 - metallic)`.

Four presets ship as code, so IBL needs no assets:

| Preset | Look |
| --- | --- |
| `studio` | grey room, glowing ceiling, one warm key softbox and a cool fill |
| `dusk` | warm horizon glow, deep blue zenith, dark floor |
| `daylight` | blue sky gradient with a bright sun box |
| `night` | near-black sky with a single cold moon box |

`hbe env` converts a preset (or any loaded HDR) back out as `.hdr`, and can
write a tonemapped `.png` preview so the panorama can be inspected directly:

```bat
hbe env --preset studio --out out\studio.hdr --preview out\studio_env.png
hbe render --scene ibl --out out\ibl.png
hbe render --scene ibl --env out\studio.hdr --exposure 0.85 --out out\ibl_env.png
```

`--env` works on `render`, `trace`, `sequence` and on scene documents, so an
environment is composable with every other scene source. The `ibl` scene is
lit entirely by the `studio` map (ambient 0, no analytic fill beyond a key light)
and is the reference for chrome, gold, copper, ceramic and rubber.

![ibl](out/ibl.png)

## Animation

`scene/animation.h` is a small keyframe system on top of the scene graph:

```cpp
struct InstanceKey { f32 time; Vec3 position; Quat rotation; Vec3 scale; };
struct InstanceTrack { i32 instance; bool smooth; std::vector<InstanceKey> keys; };
struct CameraTrack { bool smooth; std::vector<CameraKey> keys; };  // position, target, fov
struct Animation { f32 duration, fps; std::vector<InstanceTrack> instances; CameraTrack camera; };
```

`Animation::apply(time, scene)` samples every track and overwrites the matching
instance transform (T * R * S) and the camera. Rotation uses the free `slerp()`
helper along the shortest arc; `smooth` selects a smoothstep ease between keys, otherwise the sample
is linear. Times before the first or after the last key clamp to the end value, so a
sequence can start or end anywhere. Animation data is part of the JSON scene document,
so a saved scene replays exactly.

`hbe sequence` renders a frame range and `hbe sheet` builds a contact sheet
from the written frames:

```bat
hbe sequence --scene turntable --out out\frames --width 640 --height 360 --samples 1 --hud
hbe sheet --dir out\frames --cols 8 --out out\sheet.png
```

The `turntable` scene is the demo: a 4 s / 24 fps clip where a porcelain sphere
hops, a gold cube steps through 90 degree turns, a chrome ring tumbles, and the camera
orbits a full 360 degrees on linear keys.

![contact sheet](out/sheet.png)

![turntable](out/turntable0.png)

## Interactive viewer

`hbe view` opens a native Win32 window that renders the scene with the
software rasterizer at a configurable internal scale. It is a plain GDI blit of the
engine's own `Framebuffer`, so it needs no D3D, GL or third-party runtime.

```bat
hbe view --scene showcase
hbe view --doc out\showcase.json --scale 0.7 --shadow-size 1024
hbe view --scene turntable   :: animation plays automatically, space pauses
```

The camera is an orbit rig initialised from the scene camera. The title bar shows the
render resolution, frame time, fps and playback state. Animation tracks play at their
authored fps; `--scale 0.5` roughly quadruples the frame rate on a laptop.

Two things keep dragging cheap:

- **Cached shadow map.** The light-space depth pass only depends on the casters, not
  on the viewer, so `ShadowMapCache` keeps the map across frames while the camera
  moves. In `hbe bench` on showcase at 1280x720 (SSAA 1x) that takes the frame from
  91.5 ms to 68.5 ms (shadow stage 20.2 ms to 0.1 ms, -25% frame time). The cache is
  invalidated when the script reloads, the animation moves instances, or `S` toggles
  shadows.
- **Adaptive resolution while dragging.** Mouse movement renders at
  `render_scale * drag_scale` (defaults 0.60 * 0.55) and the title bar appends
  `- drag`. 150 ms after the last input event the window re-renders one full-quality
  frame, so the view is smooth to move and sharp when it settles. Example from a 1100x620
  window: 58 ms idle versus 19 ms while dragging (~53 fps).

## Code-first modeling

`hbe model`, `hbe view --model` and `hbe studio` read `.hbm` scripts. The language
is line oriented: one statement per line, `#` or `//` starts a comment, and blocks
are `for`, `for x in array`, `while` and `if`/`else`.

A four-part Chinese course covers the language from first primitives to advanced
procedural systems: [MODELING_BASIC.md](MODELING_BASIC.md) (basics),
[MODELING_ADVANCED.md](MODELING_ADVANCED.md) (advanced syntax and architecture),
[MODELING_PRACTICE_A.md](MODELING_PRACTICE_A.md) and
[MODELING_PRACTICE_B.md](MODELING_PRACTICE_B.md) (twenty complete projects). Runnable
companions include [examples/tutorial_start.hbm](examples/tutorial_start.hbm),
[examples/tutorial_plaza.hbm](examples/tutorial_plaza.hbm),
[examples/orbit_garden.hbm](examples/orbit_garden.hbm),
[examples/conditional_ring.hbm](examples/conditional_ring.hbm) and
[examples/canvas_sunset.hbm](examples/canvas_sunset.hbm).

Code snippets in the four documents are often excerpts: a fragment can assume
variables, materials or helper functions defined earlier in the same chapter, so it
is normal for a pasted fragment not to build on its own. Every complete listing is
compiled with `hbe check` while the documents are edited.

```
let steel = material(vec3(0.62, 0.64, 0.67), 0.30, 1.0)
let hole = cylinder(0.46, 3.0, 48)
let block = subtract(box(2.0, 2.0, 2.0), hole)      # CSG is just a function

place(block, steel, vec3(-2.55, 1.26, 0.15), 24, 1.0)

let tower = box(0.22, 1.0, 0.22)
for i in 0..5 {
  for j in 0..5 {
    let h = 1.9 + 0.20 * i + 0.12 * j
    place(tower, steel, vec3(-2.55 + 0.90 * i, 0.24 + 0.5 * h, -2.55 + 0.90 * j), 0, h)
  }
}
```

| Category | Builtins |
| --- | --- |
| Primitives | `box`, `sphere`, `cylinder`, `cone`, `torus`, `plane` |
| Transforms | `translate`, `rotate` (degrees, XYZ), `scale` (uniform or per axis) |
| Operators | `union`, `subtract`, `intersect`, `combine`, `extrude`, `inset`, `subdiv`, `smooth` |
| Materials | `material(color[, roughness[, metallic[, transmission[, ior]]]])` |
| Placement | `place(mesh, material, position[, yaw[, scale]])`, `place_ring(mesh, material, center, radius, count[, yaw_offset[, scale]])` |
| Control | `if cond { ... } else { ... }`, `else if`, `while cond { ... }`, `break`, `continue`, `true`, `false` |
| Arrays | `[a, b, c]`, `xs[i]`, `len(xs)`, `range(a, b)`, `push(xs, value)`, `for x in xs` |
| Functions | `fn name(a, b) { ... return x }`, recursion up to depth 64 |
| Modules | `import "lib.hbm"` (also `include`), relative to the script directory |
| 2D canvas | `canvas`, `clear`, `rect`, `circle`, `line`, `text`, `sprite` |
| Camera | `camera(position, target[, fov])`, `camera_orbit(target, radius, height, angle[, fov])` |
| Math | `sin`, `cos`, `tan`, `sqrt`, `pow`, `abs`, `floor`, `ceil`, `round`, `min`, `max`, `clamp`, `lerp`, `radians`, `degrees`, `pi`, `tau` |
| Vectors | `length`, `dot`, `cross`, `normalize`, `vec3(x, y, z)` |
| Scene | `sun`, `point_light`, `environment`, `exposure`, `ground` |
| Inspection | `print(value)`, `triangles(mesh)` |

Expressions are numeric, boolean or `vec3`; comparisons (`< <= > >=`) and equality
(`== !=`) produce booleans, `&& || !` combine them, and `+ - * /` apply
component-wise with scalar broadcast. Angles are radians for `sin/cos/tan` and degrees for
`rotate/place/camera_orbit`; use `radians()` when in doubt. `place_ring` places
`count` copies evenly around a Y-axis circle, with each instance's yaw following its
radial angle. If a script sets no camera, no lights or no environment, the builder
frames the scene, adds a two-light rig and a studio environment, so the shortest
useful script is one `place` line.

Conditions choose between geometry variants inside a loop:

```
let lime = material(vec3(0.62, 0.72, 0.52), 0.65)
let copper = material(vec3(0.95, 0.60, 0.46), 0.28, 1.0)
let glass = material(vec3(0.90, 0.97, 1.00), 0.06, 0.0, 1.0, 1.45)
let short_post = cylinder(0.10, 0.70, 20)
let tall_post = cylinder(0.18, 2.40, 24)
let cap = sphere(0.24, 24, 12)
for i in 0..16 {
  let a = radians(i * 22.5)
  let p = vec3(cos(a) * 2.40, 0.35, sin(a) * 2.40)
  if i < 8 {
    place(short_post, lime, p)
  } else {
    place(tall_post, copper, p)
    place(cap, glass, p + vec3(0, 1.35, 0))
  }
}
```

![conditional ring](out/conditional_ring.png)

Procedural placement is now a one-liner. The garden below combines
`place_ring` with a math-driven spiral and an orbiting camera; the full script is
[examples/orbit_garden.hbm](examples/orbit_garden.hbm).

```
let glass = material(vec3(0.90, 0.97, 1.00), 0.06, 0.0, 1.0, 1.45)
let amber = material(vec3(1.00, 0.65, 0.28), 0.32, 0.0)
let orb = sphere(0.20, 32, 16)
let bead = box(0.18, 0.18, 0.18)

place_ring(orb, glass, vec3(0, 1.35, 0), 3.40, 12)

for i in 0..36 {
  let a = radians(10 * i)
  let r = 4.35 + 0.55 * sin(radians(20 * i))
  place(bead, amber, vec3(cos(a) * r, 0.42 + 0.055 * i, sin(a) * r), 10 * i, 0.80)
}
camera_orbit(vec3(0, 1.55, 0), 13.00, 4.50, 38, 35)
```

![orbit garden](out/orbit_garden.png)

Arrays, user functions and imports turn repetitive scripts into reusable libraries.
Functions may recurse; an import runs its module once, exposes its functions and
variables, and is guarded against circular imports. Element access is bounds checked
and an out-of-range index is a `line:column` error, not a silent zero.

```
import "lib/roof.hbm"          # functions and constants from another file

let palette = [
  material(vec3(0.92, 0.91, 0.86), 0.18),
  material(vec3(0.30, 0.52, 0.60), 0.34),
  material(vec3(0.95, 0.60, 0.46), 0.26, 1.0),
]

fn tower(p, height, style) {
  place(box(0.42, height, 0.42), palette[style], vec3(p.x, height * 0.5, p.z))
  place(roof(0.70), palette[style], vec3(p.x, height + 0.10, p.z))
  return height
}

let heights = []
for i in 0..len(palette) * 4 {
  let h = 0.9 + 0.35 * (i - (i / 3) * 3)
  push(heights, tower(vec3(i * 0.85 - 5.0, 0, 0), h, i % len(palette)))
}
print(heights)
```

`hbe check examples\city.hbm` runs the whole front end and evaluator without writing
anything, which makes it usable as a syntax/lint step in an editor. Typical errors
are `unknown name 'foo'`, `f expects 2 arguments, got 3`, `'break' used outside a
loop`, `'return' used outside a function`, `array index 4 is out of range` and
`division by zero`, all prefixed with the file, line and column.

### Studio

`hbe studio examples\city.hbm` opens a Win32 code IDE. The editor takes 64% of the
width, the live view sits in the top-right pane and the compiler log fills the
bottom-right pane; the vertical divider can be dragged and the layout follows window
resizes. The editor is a RichEdit surface with syntax colouring, a numbered gutter,
and a red band plus gutter marker on the failing line; `F8` jumps there. The log
records the build result, timing and every `log(...)` line from the script, with
errors shown in red. `Ctrl+B` or `F6` compiles, `Ctrl+S` saves, and
`F8` jumps to the first `line:column` error. Edits are also compiled 300 ms after
typing stops; a script that fails to build keeps the last good frame instead of
blanking the viewport. The viewport orbits with the mouse, adapts its internal
resolution to the frame rate, and uses the same renderer and shadow cache as
`hbe view`. Scripts that call `canvas(...)` switch the right pane to a live 2D
Canvas2D drawing, so code-drawn art and 3D scenes share one editor. Scripts that
also define `fn tick(dt)` run as games in that pane: the studio advances them on a
fixed 1/60 s step and redisplays the framebuffer every frame. The title shows
`- game` and the status line reports the frame size and load time.
Click the view pane, then use `A`/`D` or the arrow keys and `Space`; the sample script
builds its own ship, bullets and asteroid loop. The viewport overlay lists up to four
instances by name with their live `x y z` world position plus the camera position,
so animation and game state can be checked numerically as well as visually.

The custom toolbar behaves like a small compiler front end:

- `RUN` (`F5` or `Ctrl+R`, green) compiles first, then relaunches the game or resets
  the 3D camera and expands the viewport to the whole client area.
- `COMPILE` (`F6` or `Ctrl+B`) rebuilds without running.
- `PAUSE` (`F7`) freezes games and 3D animation clips.
- `Esc` leaves RUN mode and restores the editor, view and log.
- The title gains `- RUNNING` while the viewport fills the window.

To put the IDE on the desktop, run
`powershell -ExecutionPolicy Bypass -File scripts\create_desktop_shortcut.ps1`.
It creates `HBE Studio.lnk` with the Starfall demo already open at 1280x800.
`--shot out\studio.png` renders the current script headlessly, which is convenient
for CI; add `--frames N` to advance a game before the capture.

![studio syntax highlighting](out/studio_syntax.jpg)

![studio error line](out/studio_editor.jpg)

![studio game](out/studio_game.png)

### 2D drawing language

A script that calls `canvas(width, height)` produces an image instead of a 3D scene.
Colors are `vec3` values in 0..1; `sprite` loads a PNG and scales it with nearest
sampling.

```
canvas(960, 540)
clear(vec3(0.04, 0.05, 0.11))
circle(690, 150, 96, vec3(1.00, 0.62, 0.24))
text(48, 42, "HBE // CANVAS2D", 3, vec3(0.94, 0.95, 0.98))
sprite("assets/ship.png", 460, 380, 2)
```

`hbe canvas examples\canvas_sunset.hbm --out out\canvas_sunset.png` writes the PNG;
`hbe studio` shows it live. The sunset below is 30 sky bands, two ridge loops and a
reflection built from 18 rectangles - [examples/canvas_sunset.hbm](examples/canvas_sunset.hbm).

![canvas sunset](out/canvas_sunset.png)

Instancing is the point of the language. A `let` holding a mesh is one mesh: the
city example below places 104 instances of 6 meshes (596 unique triangles) and
builds in about 0.05 s; the scene stores six vertex buffers, and the renderer
transforms each instance from them. A CSG-heavy script in contrast reports its
build cost honestly: 5 instances and 37,861 triangles take about 9 s, because
boolean evaluation runs on the CPU when the line executes.

![code-first city](out/code_city.png)

![code-first CSG](out/code_csg.png)

`hbe view --model examples\city.hbm` watches the script: when the file's timestamp
changes (throttled to every 0.35 s) the viewer rebuilds the scene in place, keeps
the current orbit camera and reports the new instance count in the window title.
A script that fails to build logs the `line:column` error and leaves the previous
scene on screen, so a broken edit never blanks the viewport.

## Flat and pixel 2D

Two more 2D languages sit beside the dark poster, both generated by the same
`Canvas2D`-backed app layer:

- **Flat poster** (`hbe poster --style flat`) is pure geometry on a cream
  background: five flat inks, huge bitmap type, hard edges, no gradients, blur or
  shadows.
- **Pixel art** (`hbe pixel`) renders a low-resolution landscape (160x90 by
  default) and scales it with nearest-neighbour, so every pixel stays a block. The
  scene has a dithered sky, a sun with a glow ring, two mountain ranges with snow
  lines, stars, three two-pixel birds and a broken reflection column on the water.

`gfx2d/pixel.h` carries four palettes — `dusk` (16 colours), `pico8` (16),
`gameboy` (4) and `mono` (6) — plus the quantiser:

```cpp
Image quantize_to_palette(const Image& src, const Palette& palette, bool dither = true);
Image upscale_nearest(const Image& src, i32 factor);
```

Quantisation uses a luminance-weighted RGB distance (0.30, 0.59, 0.11) and, when
dithering is on, adds an 8x8 Bayer threshold jitter before the nearest-colour lookup.
The pattern is visible on purpose: it is what makes a 16-colour gradient read as a
gradient instead of three bands.

![pixel art](out/pixel.png)

![flat poster](out/flat.png)

```bat
hbe pixel --palette pico8 --scale 5 --width 192 --height 108 --out out\pixel_pico.png
hbe poster --style flat --width 1600 --height 1000 --out out\flat.png
```

## 3D skeletal animation

`geom/skeleton.h` is a small CPU skeletal animation stack that feeds the existing
rasterizer without touching the renderer:

| Type | Role |
| --- | --- |
| `Joint` | name, parent index, bind-local matrix, inverse bind matrix |
| `Skeleton` | joint array; `evaluate(locals)` composes world matrices, `bind_worlds()` returns the rest pose |
| `SkinnedMesh` | a `Mesh` plus its skeleton and up to four weighted influences per vertex |
| `JointTrack` | rotation keys for one joint; sampled with normalized quaternion slerp |
| `SkeletonClip` | duration plus tracks; fills a local-matrix array at a time |
| `skin_mesh` | linear blend skinning: positions and normals transformed by `world[j] * inverse_bind[j]` |
| `make_skinned_tube` | demo asset: a cylinder split into a parented bone chain with two influences per vertex |

`hbe render --scene skin` shows five tubes at 0, 36, 72, 108 and 144 degrees of
accumulated bend, with joint markers on the most bent one. `hbe skin` renders a
looping animation of three phase-shifted tubes to a PNG sequence, and
`hbe view --skin` re-skins and re-renders them live in the Win32 viewer. The
viewer's adaptive resolution lowers the internal scale until a frame fits the
60 fps budget and raises it again when there is headroom.

```bat
hbe render --scene skin --out out\skin.png
hbe skin --frames 32 --hud --out out\skin_frames
hbe sheet --dir out\skin_frames --cols 8 --out out\skin_sheet.png
hbe view --skin
```

![skinned tubes](out/skin.png)

![skeletal animation contact sheet](out/skin_sheet.png)

Skinning is evaluated on the CPU per frame: a skinned mesh is baked to a plain
`Mesh` before it enters a scene, so shadows, materials, mipmapped textures and
the path tracer all keep working. 2D skeletal animation and the networked/save
runtime are the next milestones, not part of this release.

## 2D skeletal animation

`gfx2d/skeleton2d.h` is a screen-space bone runtime that is deliberately separate
from the 3D skeleton: 2D bones store a rest angle in radians (y points down), an
offset in parent space and a length, while 3D bones store full matrices.

| Type | Role |
| --- | --- |
| `Bone2D` | name, parent, parent-space offset, rest angle, length |
| `BoneTransform2D` | evaluated origin, absolute angle, `direction()` and `tip(length)` |
| `Skeleton2D` | `add_bone`, `find`, `evaluate(local_angles)`, `rest_pose` |
| `SkinnedSprite2D` | bind-space polygon vertices with up to three weighted bones |
| `sample_walk_cycle` | sinusoidal leg/arm swing with a knee bend and hip bob |

```cpp
Skeleton2D rig = make_walker_skeleton();
std::vector<BoneTransform2D> pose = rig.evaluate(sample_walk_cycle(rig, phase));
std::vector<Vec2> points = scarf.deform(rig, pose);
```

`hbe walk2d` renders the demo rig as a walk-cycle strip: 13 bones, a skinned
scarf, contact shadow and per-frame labels. The runtime has no dependency on the
renderer, so it also drives the Canvas2D game or any other 2D front end.

```bat
hbe walk2d --frames 8 --out out\walk2d.png
```

![2D walk cycle](out/walk2d.png)

## Save files

`core/save.h` is a small versioned key/value store shared by 2D and 3D code, for
player settings, progress and high scores. It is not a scene format and does not
depend on the renderer. The text format is a header plus one `key = value` per
line; backslashes and newlines are escaped so arbitrary strings round-trip.

```text
HBE_SAVE 1
player.name = Ada Lovelace
player.high_score = 1250
camera.position = 1.5 -2.25 3
```

`set_string/int/float/bool/vec2/vec3` and the matching `get_*` helpers coerce on
read and fall back to a caller default for missing or malformed values. Loading a
file whose version is newer than `SaveFile::kCurrentVersion` fails with an explicit
error instead of silently dropping data, while older versions are accepted.

```cpp
SaveFile save;
save.set_int("player.high_score", 1250);
save.save_to("player.sav", &error);

SaveFile loaded;
SaveFile::load_from("player.sav", loaded, &error);
int score = loaded.get_int("player.high_score", 0);
```

## Shared input and player control

`game/input.h` is one input layer used by both the 2D game and the 3D viewer. An
`InputMap` owns bindings for named actions (`Action::MoveLeft`, `Jump`, `Fire`, ...),
so gameplay code never reads raw key codes. `Profile::TwoD` binds A/D and the arrows to
movement, Space to fire and P to pause; `Profile::ThreeD` adds W/S, Shift to sprint and
Space to jump. `down()` is the held state, `pressed()` is a one-frame edge computed by
`end_frame()`, and `axis_x()`/`axis_y()` give a movement axis.

`PlayerController3D` is the shared 3D character controller: WASD movement relative to
yaw, sprint, gravity, jumping and a clamped pitch. It stores position and velocity, not a
camera, so the same controller can drive a first-person camera or a third-person avatar.

```cpp
InputMap input(InputMap::Profile::ThreeD);
PlayerController3D player;
Player3DSettings settings;
player.update(input, dt, settings);   // walk, sprint, jump, fall
camera.position = player.position();
camera.target = camera.position + player.view_direction();
```

`hbe view --scene showcase --fly` starts the viewer in that mode. Press F to toggle it at
runtime, mouse to look, WASD to move and Space to jump; R returns to the orbit camera.
Starfall uses the 2D profile and writes its best score through `core/save.h` to
`starfall.sav`, so a run survives closing the window.

## Networking

`net/udp.h` is a transport-only UDP wrapper shared by 2D and 3D code. It owns a
WinSock socket, can bind an ephemeral local port, and exposes blocking or non-blocking
`send_to`/`recv_from` with `UdpAddress{host, port}`. Payloads are plain bytes, so a game
sends its own snapshot or input struct; the engine does not impose a serialization
format.

```cpp
UdpSocket socket;
socket.open(7777);                       // 0 = pick a free port
socket.set_nonblocking(true);
UdpAddress peer{"127.0.0.1", 7778};
socket.send_to(peer, &snapshot, sizeof(snapshot));
UdpAddress from;
if (socket.recv_from(&snapshot, sizeof(snapshot), &from) > 0) { /* apply */ }
```

`hbe net` runs a loopback transport check between two sockets and prints packet
loss and local round-trip time, which is enough to verify the link without a second
machine:

```bat
hbe net --frames 120
```

## Sprite import and white keying

`gfx2d/sprite.h` imports a PNG (or TGA) sprite sheet, splits it into fixed-size frames
and keys a white background to transparency. Keying uses the minimum RGB channel, so
bright saturated artwork survives while white and light grey matte are removed; the
softness parameter feathers the edge to avoid a hard cut-out.

```cpp
SpriteSheet sheet;
load_sprite_sheet("examples/sprite_run.png", 96, 96, sheet);
key_sprite_frames(sheet, 0.92f, 0.08f);   // threshold, edge softness
Image strip = render_sprite_strip(sheet, 2, 4);
```

From the CLI:

```text
hbe sprite examples\sprite_run.png --frame-width 96 --frame-height 96 --out out\sprite_frames.png
```

The command prints the frame count and cell layout, keys the background and writes a
labelled contact strip on a checkerboard. `--no-key` keeps the original background,
`--threshold`/`--softness` tune the matte, and `--scale`/`--columns` control the strip.

![Sprite import](out/sprite_frames.png)

## Playable 2D game

`hbe game` opens a 960x540 Win32 window and runs **Starfall**, a small arcade game
drawn entirely through `Canvas2D`. There is no GPU and no third-party library: the asteroids, stars, particles, HUD and
overlays are all paths, circles, gradients and the built-in 5x7 font. The ship uses the
built-in vector shape unless an imported sprite sheet is supplied with `--sprite`. The simulation is the same kind of
plain C++ as the renderer, so it can be stepped without a window:

```cpp
StarfallGame game(960, 540, seed);
GameInput input;
input.fire = true;
game.update(1.0f / 60.0f, input);
game.draw(canvas);
Image frame = canvas.resolve();
```

The ship follows A/D or the arrow keys, Space fires (0.14 s cooldown), rocks fall
faster over time, and every rock popped in a row raises the combo multiplier (up to
8x); letting one through or getting hit resets it, so clean chains are worth much
more than spray. Stars are worth 25 points and also grant 6 seconds of rapid fire
(0.055 s cooldown), shown in the HUD. A collision costs one of three lives and
grants 1.4 s of invulnerability; zero lives shows the final score and best combo.
`GameInput` is a plain struct, so the simulation is deterministic for a given seed
and input sequence. The best score is loaded from `starfall.sav` at startup and
written back when it improves, so progress survives closing the window. `hbe studio
examples\game_starfall.hbm` runs the same simulation live in the editor's 2D pane
(`F5` runs it full-window, `F7` pauses, `Esc` returns to the editor).

Pass `--sprite examples\sprite_run.png --sprite-frame 96` to replace the vector ship
with white-keyed frames from a sheet; the same import path is used for HUD portraits
and pickups. The sprite is drawn through `Canvas2D::blit`, so it composites with the
stars and particles instead of covering them.

The window renders the simulation at 60% of the client resolution and stretches it,
which keeps the CPU canvas near 60 fps instead of the ~22 fps full-resolution path.
Pass `--scale 1.0` for a pixel-exact (slower) window, or `--scale 0.5` on a weaker
machine. The fixed 1/60 s simulation is independent of the render scale, so gameplay
speed and scoring are unchanged.

For automated screenshots and regression runs, `--headless` steps the fixed 1/60 s
simulation and writes one PNG without opening a window. The headless path uses a
small autopilot to line up with the nearest rock, which makes the exported frame
show a real score instead of an empty field.

```bat
hbe game
hbe game --scale 0.5
hbe game --headless --frames 300 --out out\starfall.png
hbe game --width 1280 --height 720 --seed 42
hbe game --headless --sprite examples\sprite_run.png --sprite-frame 96 --out out\starfall_sprite.png
```

![Starfall](out/starfall.png)

![Sprite ship](out/starfall_sprite.png)

## Path tracing

`hbe trace` renders the same scenes with a CPU path tracer instead of the
rasterizer. A BVH is built over every transformed triangle (median split on the
longest axis, four triangles per leaf, no third-party code), and each pixel shoots
jittered camera rays through it. Every hit does next-event estimation against the
analytic lights, then continues with an importance-sampled GGX or cosine bounce;
Russian roulette starts after the fourth bounce.

```bat
hbe trace --scene showcase --samples 256 --out out\trace.png
hbe trace --doc out/showcase.json --width 1920 --height 1080 --samples 512 --bounces 6
hbe trace --obj model.obj --samples 64 --width 640 --height 640 --out out\model_trace.png
```

Trace options: `--width`, `--height`, `--samples` (rays per pixel), `--bounces`,
`--threads`, `--exposure`, `--aperture` (lens radius), `--focus` (focus distance), `--seed`, `--scene`, `--obj`, `--doc`, `--out`.

| scene | resolution | samples | bounces | time | rays |
| --- | --- | --- | --- | --- | --- |
| showcase | 960x540 | 64 | 5 | 17 s | 60 M |
| showcase | 960x540 | 256 | 5 | 71 s | 241 M |

That is about 3.3 Mrays/s with 16 threads on an i7-13620H (17870 triangles, 11163
BVH nodes). Renders are deterministic for a given `--seed`.

Three details make the images usable at those sample counts:

- **Widened sun lobe.** The analytic lights are delta emitters, so the GGX peak of a
  near-mirror surface is unbounded: a sample landing on the glint read radiance
  values above 900 and showed up as a white speckle. Direct lighting evaluates the
  lobe with `alpha = sqrt(alpha^2 + sun_angular_radius^2)` (radius 0.06) and caps the
  specular term, which spreads the glint over a few pixels the way a real sun disc
  plus the pixel footprint does.
- **Denoiser.** After accumulation the HDR buffer gets a 5x5 ring median pass that
  replaces isolated outliers, then an edge-aware bilateral pass whose weights fall
  off with luminance difference, so noisy shadowed surfaces are smoothed while
  silhouettes and textured areas stay sharp. On the shadowed cube face the
  luminance standard deviation drops from 5.5/255 at 64 spp to 3.2/255 at 256 spp.
- **Thin-lens depth of field.** `--aperture` places every sample on a random
  point of the lens disc and re-aims it at the focal plane given by `--focus`,
  which turns the background into a smooth bokeh the way a real lens does
  (`out/trace_dof.png`).

## Performance

Measured on an i7-13620H (16 threads), `hbe bench`, showcase scene, 17870 triangles:

| mode | time | Mpix/s | bg | prep | shadow | main | resolve |
| --- | --- | --- | --- | --- | --- | --- | --- |
| SSAA 1x, 1 thread | 0.696 s | 1.3 | 9.8 | 0.9 | 42.8 | 506.5 | 44.6 ms |
| SSAA 1x, all cores | 0.102 s | 9.1 | 8.6 | 1.0 | 21.1 | 49.6 | 9.2 ms |
| SSAA 2x, 1 thread | 2.665 s | 0.3 | 37.9 | 1.7 | 43.2 | 1988.9 | 218.8 ms |
| SSAA 2x, all cores | 0.295 s | 3.1 | 39.5 | 0.9 | 16.5 | 172.7 | 31.8 ms |

What produced the speedup from 0.84 s to 0.32 s per 1280x720 SSAA 2x frame:

- **sRGB lookup table** — encoding three channels used to call `powf` for every
  pixel; a 4097-entry table plus a parallel `resolve()` took that stage from
  393 ms to 31 ms.
- **Shading without `powf`** — the sky gradient uses `sqrt` instead of
  `pow(up, 0.45)`, Fresnel's fifth power is a multiply chain, the sun halo is
  computed by squarings, the sun disc is a narrow smoothstep, and the analytic
  floor term is `t * sqrt(t)`. The main pass dropped from 305 ms to 178 ms with
  no visible change.
- **One projection per instance** — each mesh is transformed and projected once
  into `ScreenVertex` records, and every instance carries a screen-space y band so
  row tiles skip geometry that cannot touch them. Triangles fully inside the
  frustum bypass near-plane clipping.
- **Parallel shadow map** — the depth map is rasterised in the same row tiles as
  the main pass, cutting it from 45 ms to 22 ms.
- **Cross-frame shadow cache (v1.4)** — orbiting a static scene no longer rebuilds
  the depth map: `ShadowMapCache` plus `hbe bench` reporting the cached frame. On
  showcase 1280x720 SSAA 1x the frame drops from 91.5 ms to 68.5 ms, and with the
  adaptive drag scale the interactive window reports ~19 ms while dragging.

## Linear output and tonemapping

Everything the renderers produce is scene-referred linear HDR. Display output goes
through `resolve()`, which applies the scene exposure and a view transform before
the sRGB transfer curve. The second option is a Hable / Uncharted 2 filmic curve:

| Transform | Look |
| --- | --- |
| `aces` (default) | Filmic ACES fit: punchy midtones, strong highlight rolloff, the established engine look |
| `filmic` | Hable curve with a deeper toe and a gentler shoulder: more separation in shadows, softer highlights |

```bat
hbe render --scene showcase --tonemap filmic --out out\showcase_filmic.png
hbe trace  --scene glass --tonemap filmic --samples 64 --out out\glass_filmic.png
```

For compositing, skip the view transform entirely. `--exr` (or an `.exr` output
path) writes the linear framebuffer instead of a PNG. Exposure is **not** baked in,
so a grade in Nuke, Fusion or Affinity Photo starts from the original radiance:

```bat
hbe render --scene showcase --exr --out out\showcase_linear.exr
hbe trace  --scene glass --samples 128 --exr --out out\glass_linear.exr
```

The EXR writer emits an uncompressed scanline OpenEXR (32-bit float, BGR channels,
one `dataWindow`/`displayWindow`, no compression), and `read_exr()` in
`core/exr.h` round-trips it for tests and future tooling. The path tracer writes the
denoised linear buffer, so the EXR is already free of firefly spikes. The 1280x720
file also loads in Blender 5.2 as a 32-bit-float image, confirming the header is
readable outside the engine.

![showcase filmic](out/showcase_filmic.png)

## Design notes

- `Mat4` is row-major and uses a right-handed view space with `z` in `[0, 1]`
  after projection.
- Meshes are indexed triangle soups in counter-clockwise winding.
- The rasterizer edge functions are evaluated in `double`; `float` loses
  precision on large clipped triangles and produces banding artifacts.
- `Framebuffer::resolve` writes 8-bit sRGB; the tonemap itself must stay linear
  (the sRGB curve is applied exactly once).
- EXR output is scene-referred and pre-exposure: the exposure slider and view
  transform belong to display output, so a compositor can grade the frame itself.
- Filmic is a per-channel Hable curve. It keeps hue and saturation better than a
  matrix-heavy AgX port at this size, and gives a deeper toe than ACES.
- `core/parallel.h` is the single row-parallel helper: it splits the image into
  16-row bands claimed from an atomic counter, so uneven tiles balance out.
- Per-pixel work avoids `powf` unless the exponent is dynamic; look for
  `sqrt`/multiply-chain replacements before adding a new shading term.
- The path tracer keeps the rasterizer's conventions (same scene, camera and
  material model), so a raster frame and a traced frame of one scene line up.
- Fireflies are prevented at the source (widened direct lobe, per-sample clamp) and
  only then filtered; a filter alone cannot hide an unbiased 900x spike.
- Environment maps are equirectangular with `u = 0.5 + atan2(x, z) / 2pi` and
  `v = 0.5 - asin(y) / pi`; +Z faces the centre of the image and v = 0 is up.
- Panels that need a hard 2D look use nearest-neighbour scaling and a fixed palette;
  the dither is deliberate, not an artefact.

## Roadmap

See [ROADMAP.md](ROADMAP.md).
