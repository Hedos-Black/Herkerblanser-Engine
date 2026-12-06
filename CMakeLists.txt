cmake_minimum_required(VERSION 3.20)
project(HerkerblanserEngine VERSION 1.18.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
endif()

# NOTE: if you add a .cpp under src/hbe, add it here too or the CLI will fail to link.
set(HBE_SOURCES
  src/hbe/core/log.cpp
  src/hbe/core/math.cpp
  src/hbe/core/image.cpp
  src/hbe/core/inflate.cpp
  src/hbe/core/json.cpp
  src/hbe/core/hdr.cpp
  src/hbe/core/exr.cpp
  src/hbe/core/save.cpp
  src/hbe/geom/mesh.cpp
  src/hbe/geom/primitives.cpp
  src/hbe/geom/obj_io.cpp
  src/hbe/geom/csg.cpp
  src/hbe/geom/subdiv.cpp
  src/hbe/geom/ops.cpp
  src/hbe/geom/skeleton.cpp
  src/hbe/scene/scene.cpp
  src/hbe/scene/animation.cpp
  src/hbe/scene/scene_json.cpp
  src/hbe/scene/gltf.cpp
  src/hbe/scene/gltf_import.cpp
  src/hbe/scene/obj_scene.cpp
  src/hbe/model/model_lang.cpp
  src/hbe/render/framebuffer.cpp
  src/hbe/render/shading.cpp
  src/hbe/render/renderer.cpp
  src/hbe/render/texture.cpp
  src/hbe/render/bvh.cpp
  src/hbe/render/pathtrace.cpp
  src/hbe/render/environment.cpp
  src/hbe/gfx2d/canvas.cpp
  src/hbe/gfx2d/pixel.cpp
  src/hbe/gfx2d/skeleton2d.cpp
  src/hbe/gfx2d/sprite.cpp
  src/hbe/game/starfall.cpp
  src/hbe/game/input.cpp
  src/hbe/game/player3d.cpp
  src/hbe/net/udp.cpp
)

# The engine library stays free of application/UI code so it can be embedded.
add_library(hbe STATIC ${HBE_SOURCES})
target_include_directories(hbe PUBLIC src)

if(MSVC)
  target_compile_options(hbe PUBLIC /W4 /permissive- /utf-8 /EHsc)
  target_compile_options(hbe PRIVATE $<$<CONFIG:Release>:/O2>)
  target_compile_definitions(hbe PUBLIC _CRT_SECURE_NO_WARNINGS NOMINMAX WIN32_LEAN_AND_MEAN)
else()
  target_compile_options(hbe PUBLIC -Wall -Wextra)
endif()

find_package(Threads REQUIRED)
target_link_libraries(hbe PUBLIC Threads::Threads)
if(WIN32)
  target_link_libraries(hbe PUBLIC ws2_32)
endif()

add_executable(hbe_cli
  src/hbe/app/main.cpp
  src/hbe/app/scenes.cpp
  src/hbe/app/poster.cpp
  src/hbe/app/vector_art.cpp
  src/hbe/app/walk2d.cpp
  src/hbe/app/viewer.cpp
  src/hbe/app/game.cpp
  src/hbe/app/studio.cpp)
set_target_properties(hbe_cli PROPERTIES OUTPUT_NAME hbe)
target_link_libraries(hbe_cli PRIVATE hbe)

# scenes.cpp is app-level (it builds demo scenes for the golden test).
add_executable(hbe_tests tests/test_main.cpp src/hbe/app/scenes.cpp src/hbe/app/walk2d.cpp)
target_link_libraries(hbe_tests PRIVATE hbe)

enable_testing()
add_test(NAME hbe_tests COMMAND hbe_tests)