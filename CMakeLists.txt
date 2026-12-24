# SPDX-License-Identifier: GPL-3.0-or-later
cmake_minimum_required(VERSION 3.20)
# Keep the CLI, overlay and build/package metadata on the same version source.
# Player versions use major.patch-counter (1.01, 1.02, ...); numeric packaging
# metadata uses major.0.patch-counter (1.0.1, 1.0.2, ...).
file(STRINGS "${CMAKE_CURRENT_SOURCE_DIR}/src/version.h" _release_version_line
    REGEX "^#define REMINISCENCE2_VERSION ")
if(NOT _release_version_line MATCHES "REMINISCENCE2_VERSION \"([0-9]+)\\.([0-9][0-9]+)\"")
    message(FATAL_ERROR "src/version.h must define a version such as 1.01")
endif()
set(REMINISCENCE2_DISPLAY_VERSION "${CMAKE_MATCH_1}.${CMAKE_MATCH_2}")
set(_release_major "${CMAKE_MATCH_1}")
set(_release_patch "${CMAKE_MATCH_2}")
string(REGEX REPLACE "^0+" "" _release_patch "${_release_patch}")
if(_release_patch STREQUAL "")
    set(_release_patch 0)
endif()
project(REminiscence2 VERSION "${_release_major}.0.${_release_patch}" LANGUAGES C CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/version.h")

option(REMINISCENCE2_FLUIDSYNTH "Enable optional FluidSynth PRF backend" OFF)
option(REMINISCENCE2_MT32EMU "Enable optional MT-32 PRF backend" OFF)
option(REMINISCENCE2_USE_MODPLUG "Use libmodplug instead of the internal MOD player" ON)
option(REMINISCENCE2_SANITIZERS "Enable AddressSanitizer and UndefinedBehaviorSanitizer" OFF)
set(REMINISCENCE2_SANITIZER_SET "address,undefined" CACHE STRING "Sanitizers to enable when requested")
set(REMINISCENCE2_TEST_SOUNDFONT "" CACHE FILEPATH "Optional local soundfont for synthesis tests")
set(REMINISCENCE2_AMIGA_DATA "" CACHE PATH "Optional private Amiga data for integration tests")
set(REMINISCENCE2_DOS_DATA "" CACHE PATH "Optional private DOS/GOG data for integration tests")
set(REMINISCENCE2_SEGACD_DATA "" CACHE PATH "Optional private extracted Sega CD data for integration tests")

option(REMINISCENCE2_BUNDLED_DEPS "Build pinned SDL/zlib sources for distributable packages" OFF)
if(REMINISCENCE2_BUNDLED_DEPS)
    include(cmake/pinned_dependencies.cmake)
else()
find_package(SDL2 2.0.18 CONFIG QUIET)
if(NOT TARGET SDL2::SDL2)
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(SDL2 REQUIRED IMPORTED_TARGET sdl2>=2.0.18)
    add_library(SDL2::SDL2 ALIAS PkgConfig::SDL2)
endif()
find_package(ZLIB REQUIRED)
endif()

add_library(reminiscence2_build_options INTERFACE)
target_compile_features(reminiscence2_build_options INTERFACE cxx_std_17)
if(CMAKE_CXX_COMPILER_ID MATCHES "Clang|GNU")
    target_compile_options(reminiscence2_build_options INTERFACE
        -Wall -Wextra -Wpedantic -Wno-unused-parameter)
    if(REMINISCENCE2_SANITIZERS)
        target_compile_options(reminiscence2_build_options INTERFACE
            "-fsanitize=${REMINISCENCE2_SANITIZER_SET}" -fno-omit-frame-pointer)
        target_link_options(reminiscence2_build_options INTERFACE "-fsanitize=${REMINISCENCE2_SANITIZER_SET}")
    endif()
elseif(REMINISCENCE2_SANITIZERS)
    message(FATAL_ERROR "REMINISCENCE2_SANITIZERS requires Clang or GCC")
endif()

add_library(dear_imgui STATIC
    third_party/imgui/imgui.cpp third_party/imgui/imgui_draw.cpp
    third_party/imgui/imgui_tables.cpp third_party/imgui/imgui_widgets.cpp
    third_party/imgui/backends/imgui_impl_sdl2.cpp
    third_party/imgui/backends/imgui_impl_sdlrenderer2.cpp)
target_include_directories(dear_imgui PUBLIC third_party/imgui third_party/imgui/backends)
target_link_libraries(dear_imgui PUBLIC SDL2::SDL2 PRIVATE reminiscence2_build_options)

add_library(reminiscence2_engine STATIC
    src/audio/cpc_player.cpp
    src/audio/mixer.cpp
    src/audio/mod_player.cpp
    src/audio/music_midi.cpp
    src/audio/music_prf.cpp
    src/audio/music_synth.cpp
    src/audio/ogg_player.cpp
    src/audio/sfx_player.cpp
    src/audio/wav_stream.cpp
    src/cinematics/cutscene.cpp
    src/cinematics/cutscene_assets.cpp
    src/cinematics/cutscene_tool.cpp
    src/cinematics/decode_seq.cpp
    src/cinematics/mcd_player.cpp
    src/cinematics/seq_player.cpp
    src/core/config.cpp
    src/core/util.cpp
    src/game/collision.cpp
    src/game/game.cpp
    src/game/game_settings.cpp
    src/game/game_weapon.cpp
    src/game/journal.cpp
    src/game/piege.cpp
    src/game/protection.cpp
    src/game/weapon_fx.cpp
    src/io/atomic_file.cpp
    src/io/file.cpp
    src/io/fs.cpp
    src/io/unpack.cpp
    src/platform/controller_profile.cpp
    src/platform/display_modes.cpp
    src/platform/staticres_controllers.cpp
    src/platform/systemstub_sdl.cpp
    src/resources/asset_library.cpp
    src/resources/decode_mac.cpp
    src/resources/decode_sega.cpp
    src/resources/decode_sgd.cpp
    src/resources/object_data.cpp
    src/resources/resource.cpp
    src/resources/resource_aba.cpp
    src/resources/resource_mac.cpp
    src/resources/resource_paq.cpp
    src/resources/resource_segacd.cpp
    src/resources/staticres.cpp
    src/saves/game_progress.cpp
    src/saves/progress_store.cpp
    src/saves/save_catalog.cpp
    src/ui/context_hints.cpp
    src/ui/keyboard_diagram.cpp
    src/ui/menu.cpp
    src/ui/settings.cpp
    src/ui/settings_overlay.cpp
    src/ui/settings_store.cpp
    src/video/appearance.cpp
    src/video/graphics.cpp
    src/video/scaler.cpp
    src/video/scalers/xbr/scaler_xbr.cpp
    src/video/scalers/xbr/xbrz.cpp
    src/video/screenshot.cpp
    src/video/video.cpp)
# The editor, tests and original engine use the same short header names.
# Keep vendor headers (especially xBRZ's config.h) out of this search path.
target_include_directories(reminiscence2_engine PUBLIC
    . src
    src/audio
    src/cinematics
    src/core
    src/game
    src/io
    src/platform
    src/resources
    src/saves
    src/ui
    src/video)
target_compile_definitions(reminiscence2_engine PRIVATE USE_STB_VORBIS USE_ZLIB)
target_link_libraries(reminiscence2_engine PUBLIC reminiscence2_build_options SDL2::SDL2 ZLIB::ZLIB PRIVATE dear_imgui)
set_target_properties(reminiscence2_engine PROPERTIES CXX_EXTENSIONS OFF)
add_library(nuked_opl3 STATIC third_party/nuked-opl3/opl3.c)
target_link_libraries(reminiscence2_engine PRIVATE nuked_opl3)
if(REMINISCENCE2_FLUIDSYNTH)
    find_path(FLUIDSYNTH_INCLUDE_DIR fluidsynth.h REQUIRED)
    find_library(FLUIDSYNTH_LIBRARY fluidsynth REQUIRED)
    target_include_directories(reminiscence2_engine PRIVATE "${FLUIDSYNTH_INCLUDE_DIR}")
    target_link_libraries(reminiscence2_engine PRIVATE "${FLUIDSYNTH_LIBRARY}")
    target_compile_definitions(reminiscence2_engine PRIVATE REMINISCENCE2_FLUIDSYNTH)
endif()
if(REMINISCENCE2_MT32EMU)
    find_path(MT32EMU_INCLUDE_DIR mt32emu/mt32emu.h REQUIRED)
    find_library(MT32EMU_LIBRARY mt32emu REQUIRED)
    target_include_directories(reminiscence2_engine PRIVATE "${MT32EMU_INCLUDE_DIR}")
    target_link_libraries(reminiscence2_engine PRIVATE "${MT32EMU_LIBRARY}")
    target_compile_definitions(reminiscence2_engine PRIVATE REMINISCENCE2_MT32EMU)
endif()

if(REMINISCENCE2_USE_MODPLUG)
    find_path(MODPLUG_INCLUDE_DIR NAMES libmodplug/modplug.h REQUIRED)
    find_library(MODPLUG_LIBRARY NAMES modplug REQUIRED)
    target_include_directories(reminiscence2_engine PRIVATE "${MODPLUG_INCLUDE_DIR}")
    target_link_libraries(reminiscence2_engine PRIVATE "${MODPLUG_LIBRARY}")
    target_compile_definitions(reminiscence2_engine PRIVATE USE_MODPLUG)
endif()

set(player_sources src/app/main.cpp src/app/cli_text.cpp src/app/runtime_paths.cpp)
if(ANDROID)
    add_library(main SHARED ${player_sources})
    set(engine_target main)
else()
    add_executable(reminiscence2 ${player_sources})
    set(engine_target reminiscence2)
endif()
if(TARGET SDL2::SDL2main)
    target_link_libraries(${engine_target} PRIVATE SDL2::SDL2main)
endif()
target_link_libraries(${engine_target} PRIVATE reminiscence2_engine)
if(ANDROID)
    target_link_libraries(main PRIVATE log android)
    target_link_options(main PRIVATE "-Wl,-u,SDL_main")
endif()
if(WIN32 OR (UNIX AND NOT APPLE AND NOT ANDROID))
    target_link_options(${engine_target} PRIVATE -static-libgcc -static-libstdc++)
endif()
set_target_properties(${engine_target} PROPERTIES CXX_EXTENSIONS OFF)

# Custom content is shared by the desktop editor and the game's --project path.
# It has no dependency on editor UI, and is also available to the Android player.
add_library(reminiscence2_content STATIC
    editor/audio.cpp
    editor/content.cpp
    editor/image.cpp
    editor/runtime.cpp
    editor/scene_settings.cpp
    editor/guard_actor.cpp
    editor/graph.cpp
    editor/graph_runtime.cpp
    editor/original.cpp
    editor/editing.cpp
    editor/native.cpp
    editor/native_logic.cpp
    editor/native_live.cpp
    editor/native_modules.cpp
    editor/playtest.cpp
    editor/settings.cpp
    editor/campaign.cpp
    editor/campaign_player.cpp
    editor/campaign_progress.cpp
    editor/scene_progress.cpp)
target_link_libraries(reminiscence2_content PUBLIC reminiscence2_engine PRIVATE dear_imgui)
target_link_libraries(${engine_target} PRIVATE reminiscence2_content)
if(NOT ANDROID)
    add_executable(reminiscence2-editor editor/main.cpp)
    if(TARGET SDL2::SDL2main)
        target_link_libraries(reminiscence2-editor PRIVATE SDL2::SDL2main)
    endif()
    target_link_libraries(reminiscence2-editor PRIVATE reminiscence2_content dear_imgui)
    if(WIN32 OR (UNIX AND NOT APPLE))
        target_link_options(reminiscence2-editor PRIVATE -static-libgcc -static-libstdc++)
    endif()
endif()

# Offline movie tools reuse the verified decoder; no SDL window is opened.
# Opt-in target so ordinary game/Android packages do not gain another binary.
if(NOT ANDROID)
    add_executable(reminiscence2-export-mcd EXCLUDE_FROM_ALL tools/export_mcd.cpp)
    target_link_libraries(reminiscence2-export-mcd PRIVATE reminiscence2_engine)
endif()

# Keep the inherited config beside the executable for running from the build folder.
configure_file(fb.cfg fb.cfg COPYONLY)

include(CTest)
if(BUILD_TESTING)
    include(cmake/tests.cmake)
endif()
