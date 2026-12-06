# Roadmap

## v0.1 — first light (done)
- [x] Core math: vectors, matrices, quaternions, AABB, rays
- [x] Indexed meshes, smooth/flat normals, welding, subdivision
- [x] Primitives: plane, box, sphere, torus, cylinder, cone
- [x] OBJ load/save, PLY save
- [x] Scene graph: cameras, directional/point lights, PBR materials
- [x] Multithreaded tile rasterizer with depth buffer and near-plane clipping
- [x] Shadow mapping with PCF filtering
- [x] GGX metallic-roughness shading, ACES tonemapping, supersampling
- [x] PNG writer/reader, CLI (`render`, `info`, `convert`, `version`)
- [x] Test harness

## v0.2 — materials and texturing (done)
- [x] DEFLATE/PNG/TGA/PPM decoders (no zlib)
- [x] Image textures with bilinear filtering and repeat/clamp/mirror wrap
- [x] Procedural patterns: checker, UV grid, gradient, value noise
- [x] Analytic floor reflection so metals do not go black
- [x] `texture` demo scene

## v0.3 — surface detail (done)
- [x] Per-fragment tangent frame from UV derivatives
- [x] Tangent-space normal maps (`make_bevel_normal`, `make_normal_from_height`)
- [x] Alpha-tested materials, including cutout shadows
- [x] Fragment shaders may discard pixels (depth rollback)
- [x] `detail` demo scene: slate floor, leaf cards, bumpy rock

## v0.4 — 2D canvas and performance (done)
- [x] `Canvas2D`: SDF rects, circles, arcs, rounded cards, shadows, glows, polygon fills
- [x] Built-in 5x7 bitmap font and text layout helpers
- [x] 1600x1000 generated poster (`hbe poster`)
- [x] HUD overlay compositor for renders (`--hud`)
- [x] `parallel_for_rows` shared helper, parallel `resolve`/downsample/shadow pass
- [x] sRGB lookup table instead of per-channel `powf`
- [x] `powf`-free shading paths (sky, Fresnel, sun halo/disc, floor term)
- [x] Per-instance projection and screen-space band culling
- [x] `hbe bench` with per-stage timings; 1280x720 SSAA 2x frame: 0.84 s -> 0.32 s

## v0.5 — modeling toolchain (done)
- [x] Editable scene documents saved/loaded as JSON (`hbe export`, `hbe render --doc`)
- [x] Region operators: extrude and inset (`hbe extrude`, `hbe inset`, `modeling` scene)
- [ ] Remaining operators: bevel, loop cut, bridge
- [x] Boolean union/difference/intersection (BSP, `hbe boolean`, `boolean` scene)
- [x] Catmull-Clark subdivision (`hbe subdiv`, `subdiv` scene); creases pending
- [x] Shadow frustum fitted to shadow casters, per-instance `cast_shadow`
- [ ] Transform gizmo math: pick rays, screen-space handles
- [x] glTF/GLB export with embedded PNG textures, materials and per-instance nodes
- [ ] OBJ scene export (multi-object)

## v0.6 — offline quality (done)
- [x] BVH over transformed triangles, Möller–Trumbore traversal
- [x] Path-traced reference renderer: NEE + GGX/cosine sampling, Russian roulette (`hbe trace`)
- [x] Denoising: ring-median firefly pass plus edge-aware bilateral filter
- [x] Delta-sun lobe widening and per-sample clamp so glints stop aliasing
- [x] Thin-lens depth of field in the path tracer (`--aperture`, `--focus`)
- [x] Environment lighting from HDR images (prefiltered equirect, SH irradiance)
- [ ] Importance sampling of the HDR environment in the path tracer
- [ ] Motion blur and depth of field in the rasterizer

## v1.0 — lighting, motion and 2D (done)
- [x] Radiance HDR (RGBE) load/save with RLE scanlines
- [x] Equirect environment maps: mip chain, SH irradiance, preset studio/dusk/daylight/night
- [x] IBL in both the rasterizer and the path tracer (env command, --env, ibl scene)
- [x] Keyframe instance and camera tracks with smoothstep easing and quaternion slerp
- [x] Animation serialised in scene documents, --time for stills
- [x] sequence frame ranges and sheet contact sheets (turntable scene)
- [x] Palette quantisation with 8x8 Bayer dithering, nearest-neighbour upscale
- [x] Pixel-art scene generator (pixel command) and flat poster style (poster --style flat)
- [x] Version 1.0.0, tests and documentation

## v1.1 — asset pipeline (done)
- [x] GLB/glTF 2.0 import: accessors, byteStride, node hierarchy, materials, textures, cameras, KHR_lights_punctual
- [x] OBJ+MTL scene import: multi-object, Phong/roughness mapping, map_Kd/norm/map_Bump
- [x] `hbe import` CLI: asset -> editable scene document, auto framing and lights
- [x] Mip chains on every texture with per-triangle trilinear LOD in the rasterizer
- [ ] Anisotropic filtering for grazing-angle floors
- [ ] JPEG texture decode
- [ ] Importance sampling of the HDR environment (cut path-trace noise on IBL scenes)

## v1.2 — interactive preview (done)
- [x] Native Win32 viewer (`hbe view`), GDI blit of the engine framebuffer
- [x] Orbit, pan, zoom, reset, shadow toggle, animation playback, Esc quit
- [x] Render-scale option and per-frame title with resolution, ms and fps
- [x] Same scene loaders as `render` (`--scene`, `--obj`, `--doc`, `--env`)

## v1.3 — code-first modeling (done)
- [x] `.hbm` text modeling language: lexer, parser and interpreter
- [x] Geometry and scene builtins: primitives, transforms, booleans, extrude/inset, subdivision
- [x] `let` bindings, arithmetic and `for` loops for parametric arrays and instancing
- [x] `hbe model`: build a scene document from a script, optionally render it
- [x] Live script reload inside `hbe view` (mtime poll, previous scene kept on error)
- [x] Mesh identity map so instanced `let` meshes share one vertex buffer
- [x] Demo scripts: `examples/city.hbm` (104 instances of 6 meshes) and `examples/code_csg.hbm`
- [x] Fixed non-cube `make_box` faces, which had sheared every non-cubic box since v0.1
- [ ] Remaining mesh operators: bevel, loop cut, bridge
- [ ] Motion blur and depth of field in the rasterizer
- [ ] Skeletal skinning and MP4 assembly
- [ ] Golden-image regression suite and performance budgets

## v1.4 — interactive performance and regression tests (done)
- [x] Cross-frame `ShadowMapCache` (shadow pass 20.2 ms -> 0.1 ms, -25% frame time)
- [x] Adaptive resolution while dragging (`--drag-scale`, full-quality frame 150 ms after input)
- [x] `hbe bench` reports cold/cached frame time
- [x] Golden-image regression test (320x180 showcase, mean/worst/% pixels over threshold)
- [x] UV projection operators: `uv_box` (per-face dominant axis) and `uv_planar`, in the DSL and `hbe uv`
- [ ] Remaining mesh operators: bevel, loop cut, bridge
- [ ] Anisotropic filtering, JPEG decode, environment importance sampling
- [ ] Motion blur / rasterizer DOF, skinning, MP4 assembly

## v1.5 — refraction and vector 2D (done)
- [x] Dielectric materials: `transmission` and `ior` on `Material`, JSON round-trip, DSL parameters
- [x] Rasterizer transmission: dielectric Fresnel, Snell-bent environment lookup, tinted throughput
- [x] Path-traced dielectrics: reflection/refraction decision, total internal reflection, tinted transmission
- [x] `glass` demo scene rendered both ways
- [x] `Canvas2D` Bezier paths with adaptive flattening and nonzero-winding fill
- [x] Clip stack (rect and path masks, intersected, applied in `blend_pixel`)
- [x] Blend modes: Multiply, Screen, Overlay, Add
- [x] Vector poster style (`hbe poster --style vector`)
- [ ] Remaining mesh operators: bevel, loop cut, bridge
- [ ] Multi-light shadow maps, environment importance sampling

## v1.5.1 — release hardening (done)
- [x] Shared `core/version.h` (CLI, viewer title and packaging cannot drift)
- [x] `hbe version` reports the build configuration (`release` when `NDEBUG` is set)
- [x] `scripts\build.cmd clean` shipping build: `/O2 /Ob2 /MD /DNDEBUG`, no PDB or debug CRT
- [x] CMake targets split: library without app/UI code, CLI and tests link what they use
- [x] Removed leftover debug prints, demo-scene construction logging and per-load INFO noise
- [x] Untracked `_probe` diagnostics and added a clean `.gitignore` for build artifacts
- [x] `scripts\package.cmd` produces `dist\hbe-1.5.1-win64.zip`

## v1.6 — linear output and filmic view (done)
- [x] Uncompressed scanline OpenEXR writer and reader (`core/exr.h`)
- [x] Optional scene-referred linear buffer from `render_scene_ex` and `pathtrace_scene`
- [x] `--exr` / `.exr` output on `render` and `trace`; exposure and view transform are not baked
- [x] Hable / Uncharted 2 filmic view transform (`--tonemap filmic`) alongside ACES
- [x] 404 tests, including an EXR round-trip and filmic curve checks
- [ ] Multi-light shadow maps
- [ ] Environment importance sampling

## v1.7 — procedural modeling language (done)
- [x] Scalar math builtins: `sin/cos/tan`, `sqrt/pow`, `abs/floor/ceil/round`, `min/max/clamp/lerp`, `radians/degrees`, `pi/tau`
- [x] Vector builtins: `length/dot/cross/normalize`
- [x] `place_ring(mesh, material, center, radius, count[, yaw_offset[, scale]])`
- [x] `camera_orbit(target, radius, height, angle[, fov])`
- [x] `examples/orbit_garden.hbm`: ring placement + sinusoidal spiral + orbit camera
- [x] Tutorial, README and builtin tables updated; 443 tests
- [ ] Conditionals and arrays in the .hbm language
- [ ] Remaining mesh operators: bevel, loop cut, bridge

## v1.8 — conditionals in the modeling language (done)
- [x] `if` / `else if` / `else` blocks with scoped bodies
- [x] `true` / `false`, comparison `== != < <= > >=`, logic `&& || !` with short-circuit evaluation
- [x] Lexer/parser precedence chain from `||` down to unary `!`
- [x] Errors for non-boolean conditions, mismatched equality/comparison operands and missing braces
- [x] `examples/conditional_ring.hbm`: two variants selected by `if` inside one loop
- [x] Tutorial sections 2.9 and 12.7, README builtin table and example; 466 tests
- [ ] Arrays and user-defined functions in the .hbm language

## v1.9 — playable 2D game runtime (done)
- [x] Deterministic Canvas2D arcade simulation (game/starfall.h, no window in the core)
- [x] Ship movement, cooldown fire, falling rocks, collectible stars, lives, invulnerability and particles
- [x] HUD, parallax starfield, planet rim, screen shake, pause and game-over overlays
- [x] Win32 front end (hbe game): A/D or arrows, Space, P, R, Esc, live title fps
- [x] Headless mode (--headless --frames --out) with a small autopilot for screenshots
- [x] Deterministic test coverage for firing, spawning, replay equality and reset
- [x] README, tutorial entry point and 483-test release build

## v1.10 — 2D game performance and depth (done)
- [x] Interactive render scale (`--scale`, default 0.60) with a stretched Win32 blit; 960x540 runs at ~60 fps instead of ~22
- [x] Raised the Windows timer granularity so the 1 ms frame-pacing sleep is not rounded up to 15.6 ms
- [x] Combo multiplier on consecutive rock kills (up to 8x); escaping rocks and hull hits reset it
- [x] Star pickups grant 6 s of rapid fire (0.055 s cooldown), shown in the HUD
- [x] Best combo tracked and shown on the game-over screen
- [x] 489 tests; README game section and performance notes updated

## v1.11 — 3D skeletal animation (done)
- [x] geom/skeleton.h: joints with bind/inverse-bind matrices, parent-first evaluation, quaternion track keys and clips
- [x] Linear blend skinning (skin_mesh) with up to four weighted influences per vertex, normals transformed by the inverse-transpose
- [x] make_skinned_tube demo asset (parented bone chain, two influences per vertex)
- [x] skin scene (five bend angles with joint markers) and make_skin_wave_scene(time) animated tubes
- [x] hbe skin renders a looping PNG sequence; hbe view --skin skins and renders in real time
- [x] Adaptive viewer resolution settles the skin scene near 60 fps
- [x] README section, 1386 tests and package version 1.11.0
- [ ] 2D skeletal animation (separate 2D bone runtime)
- [ ] Networking, save games and the shared player controller

## v1.12 — 2D bones and shared saves (done)
- [x] Separate 2D bone runtime (`gfx2d/skeleton2d.h`): screen-space rest angles, 13-bone demo rig
- [x] Linear blend skinning for 2D sprite polygons with up to three weighted bones
- [x] Procedural walk cycle with knee lift, opposite arm swing and hip bob
- [x] `hbe walk2d`: rendered walk-cycle strip on Canvas2D
- [x] Versioned `SaveFile` key/value store with typed accessors, escaping and newer-version rejection
- [x] Tests for 2D pose/skinning and save round-trips / version errors
- [x] README and package 1.12.0
- [ ] Shared input map and player controller (2D/3D)
- [ ] UDP networking demo

## v1.13 — shared input, player control and sprite import (done)
- [x] `InputMap`: action bindings with 2D/3D key profiles, held state, one-frame edges and movement axes
- [x] `PlayerController3D`: yaw-relative WASD, sprint, gravity, jumping, clamped pitch
- [x] Viewer first-person mode (`--fly`, F toggle) driven by the shared controller
- [x] Starfall uses `InputMap` and persists its best score through `SaveFile` (`starfall.sav`)
- [x] PNG/TGA sprite sheet import with white-background keying, edge feathering and frame splitting
- [x] `hbe sprite` contact strip and `gfx2d/sprite.h` runtime API
- [x] Tests for keying, frame splitting, input profiles, controller motion and saved best score
- [x] README, tutorial version and package 1.13.0
- [ ] UDP networking demo

## v1.14 — UDP transport and sprite-driven game (done)
- [x] `net/udp.h`: transport-only UDP sockets with ephemeral binding, blocking/non-blocking receive and byte payloads
- [x] `hbe net`: loopback transport demo with packet loss and local RTT
- [x] Starfall loads a white-keyed sprite sheet (`--sprite`, `--sprite-frame`) and animates the ship from it
- [x] Sprite frames are downscaled to the gameplay size and composited through `Canvas2D::blit`
- [x] UDP loopback, keying/splitting and sprite-frame tests (1477 checks)
- [x] README networking section, sprite-game image and package 1.14.0
- [ ] Authoritative multi-client game session and snapshot interpolation

## v1.15 — studio, compiler and a larger language (done)
- [x] `hbe studio`: Win32 code IDE with editor, live 3D viewport, draggable splitter, 300 ms debounced builds and last-good-frame on error
- [x] Studio 2D pane: scripts that call `canvas(...)` render live next to the code, and `--shot` captures either mode headlessly
- [x] `hbe check`: compile/evaluate a script and report counts or `line:column` errors without writing output
- [x] Arrays (`[]`, indexing, `len`, `push`, `range`, `for x in xs`), user functions with `return` and recursion, and `import`/`include` modules
- [x] `while`, `break`, `continue`, compound assignment (`+= -= *= /=`) and scoped variable updates
- [x] Name/argument/bounds/loop errors are front-end diagnostics instead of silent failures
- [x] 2D `.hbm` drawing builtins: `canvas`, `clear`, `rect`, `circle`, `line`, `text`, `sprite`; `hbe canvas` writes the PNG
- [x] Four Chinese course documents: basic, advanced, and two practice volumes with twenty projects
- [x] Removed the superseded single-file tutorial
- [x] Stateful scripted 2D games: `CanvasGame`, `fn tick(dt)`, array-backed game state and `hbe play`
- [x] `push(xs, value)` mutates the caller's array so lists survive across ticks
- [x] `examples/game_starfall.hbm` auto-playing starfield and scripted-game README section
- [x] 1514 tests and package 1.15.0

## v1.16 — scripted games in the studio (done)
- [x] Studio detects `canvas(...)` plus `fn tick(dt)` and loads a `CanvasGame` instead of a static canvas
- [x] Live game pane: fixed 1/60 s simulation steps, framebuffer redisplay, `- game` title and load/status line
- [x] `F5` pause/resume for the studio game pane, with paused/running status and reset timers
- [x] `--frames N` on `hbe studio --shot` advances a game before the headless capture
- [x] Verified `examples/game_starfall.hbm` live in the studio and headless at 640x360
- [x] README studio/game sections, screenshot and package 1.16.0
- [ ] User-defined types and plugin loading

## v1.17 — studio workspace and script diagnostics (done)
- [x] Three-pane studio: code editor owns 64% of the width until dragged; viewport top-right, compiler log bottom-right
- [x] Studio layout follows window resizes instead of freezing the initial splitter position
- [x] Compiler log pane records build success/failure, timing, every `log(...)` line and tick errors
- [x] RichEdit editor: syntax colouring for comments, strings, numbers, keywords and builtins
- [x] Numbered gutter with the failing line marked red; `F8` jumps to it
- [x] Viewport overlay lists up to four instances with live world `x y z` and the camera position
- [x] 3D animation clips play in the studio viewport, with `F5` pause for clips and games
- [x] Viewport keyboard forwarding plus `key(name)` / `key_pressed(name)` script builtins
- [x] `bbox(mesh)` and `log(value)` builtins for numerical script diagnostics
- [x] Scripted Starfall demo gains keyboard steering, an eight-slot bullet pool and screen hits
- [x] `Unblock.cmd` and `PLAY.cmd`, plus README SmartScreen guidance for the unsigned build
- [x] 1528 tests and package 1.17.0

## v1.18 — IDE run button (done)
- [x] Custom studio toolbar: HBE STUDIO title, script state, PAUSE / COMPILE / RUN buttons
- [x] `RUN` (`F5` / `Ctrl+R`) compiles first, then restarts the game or resets the 3D camera
- [x] RUN mode expands the viewport to the full client area; `Esc` restores the editor
- [x] `COMPILE` (`F6` / `Ctrl+B`) and `PAUSE` (`F7`) buttons, plus the `- RUNNING` title state
- [x] Full-window repaint on mode changes so hidden editor pixels never bleed into the viewport
- [x] `scripts\create_desktop_shortcut.ps1` creates an `HBE Studio` desktop shortcut
- [x] README toolbar/shortcut documentation and 1528 tests, package 1.18.0

## Long term
- [ ] Node-based shader authoring
- [ ] SDF modeling and mesh extraction (marching cubes / dual contouring)
