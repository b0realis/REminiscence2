# SPDX-License-Identifier: GPL-3.0-or-later
# Included at the project root so tests share the player build and fixture paths.
if(TARGET reminiscence2-editor)
    target_compile_definitions(reminiscence2-editor PRIVATE REMINISCENCE2_EDITOR_TESTING)
    add_test(NAME editor_module_example COMMAND reminiscence2-editor
        "${CMAKE_CURRENT_SOURCE_DIR}/examples/editor/module-lab/project.r2project.json" --validate)
    add_test(NAME editor_systems_lab_example COMMAND reminiscence2-editor
        "${CMAKE_CURRENT_SOURCE_DIR}/examples/editor/systems-lab/project.r2project.json" --validate)
    add_test(NAME editor_systems_lab_campaign COMMAND reminiscence2-editor
        "--campaign=${CMAKE_CURRENT_SOURCE_DIR}/examples/editor/systems-lab/campaign.r2campaign.json" --validate)
endif()
add_executable(editor_tests tests/editor_tests.cpp)
target_link_libraries(editor_tests PRIVATE reminiscence2_content)
add_test(NAME editor_content COMMAND editor_tests "${CMAKE_CURRENT_BINARY_DIR}/editor-fixtures")
set_tests_properties(editor_content PROPERTIES TIMEOUT 30)
add_test(NAME editor_audio_ogg COMMAND editor_tests --audio-file
    "${CMAKE_CURRENT_SOURCE_DIR}/tests/fixtures/audio/tone.ogg")
# Full authored demos and their walkthroughs stay private. Their absence
# must not break source builds or remove the public editor regressions.
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/tests/alien_starship_tests.cpp" AND
   EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/examples/editor/alien-starship/project.r2project.json")
    add_executable(alien_starship_tests tests/alien_starship_tests.cpp)
    target_link_libraries(alien_starship_tests PRIVATE reminiscence2_content)
endif()
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/tests/relay_station_tests.cpp" AND
   EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/examples/editor/relay-station/campaign.r2campaign.json")
    add_executable(relay_station_tests tests/relay_station_tests.cpp)
    target_link_libraries(relay_station_tests PRIVATE reminiscence2_content)
endif()
add_executable(editor_native_tests tests/editor_native_tests.cpp)
target_link_libraries(editor_native_tests PRIVATE reminiscence2_content)
add_executable(editor_platform_tests tests/editor_platform_tests.cpp)
target_link_libraries(editor_platform_tests PRIVATE reminiscence2_content)
add_executable(systems_lab_tests tests/systems_lab_tests.cpp)
target_link_libraries(systems_lab_tests PRIVATE reminiscence2_content)
foreach(edition AMIGA DOS SEGACD)
    if(REMINISCENCE2_${edition}_DATA)
        string(TOLOWER "${edition}" editor_edition)
        add_test(NAME editor_systems_lab_${editor_edition} COMMAND systems_lab_tests
            "${CMAKE_CURRENT_SOURCE_DIR}/examples/editor/systems-lab" "${REMINISCENCE2_${edition}_DATA}"
            "${CMAKE_CURRENT_BINARY_DIR}/systems-lab-${editor_edition}")
        set_tests_properties(editor_systems_lab_${editor_edition} PROPERTIES TIMEOUT 90)
        if(TARGET alien_starship_tests)
            add_test(NAME editor_starship_${editor_edition} COMMAND alien_starship_tests
                "${CMAKE_CURRENT_SOURCE_DIR}/examples/editor/alien-starship" "${REMINISCENCE2_${edition}_DATA}"
                "${CMAKE_CURRENT_BINARY_DIR}/starship-${editor_edition}")
            set_tests_properties(editor_starship_${editor_edition} PROPERTIES TIMEOUT 90)
        endif()
        if(TARGET relay_station_tests)
            add_test(NAME editor_relay_${editor_edition} COMMAND relay_station_tests
                "${CMAKE_CURRENT_SOURCE_DIR}/examples/editor/relay-station" "${REMINISCENCE2_${edition}_DATA}"
                "${CMAKE_CURRENT_BINARY_DIR}/relay-${editor_edition}")
            set_tests_properties(editor_relay_${editor_edition} PROPERTIES TIMEOUT 90)
        endif()
        add_test(NAME editor_${editor_edition} COMMAND editor_tests
            "${CMAKE_CURRENT_BINARY_DIR}/editor-${editor_edition}" "${REMINISCENCE2_${edition}_DATA}")
        set_tests_properties(editor_${editor_edition} PROPERTIES TIMEOUT 30)
        add_test(NAME editor_platform_${editor_edition} COMMAND editor_platform_tests
            "${CMAKE_CURRENT_BINARY_DIR}/editor-${editor_edition}" "${REMINISCENCE2_${edition}_DATA}")
        set_tests_properties(editor_platform_${editor_edition} PROPERTIES TIMEOUT 15
            ENVIRONMENT "SDL_VIDEODRIVER=dummy;SDL_AUDIODRIVER=dummy;SDL_RENDER_DRIVER=software")
        add_test(NAME editor_native_${editor_edition} COMMAND editor_native_tests
            "${CMAKE_CURRENT_BINARY_DIR}/native-${editor_edition}" "${REMINISCENCE2_${edition}_DATA}")
        set_tests_properties(editor_native_${editor_edition} PROPERTIES TIMEOUT 300 FIXTURES_SETUP native_${editor_edition})
    endif()
endforeach()
add_executable(presentation_tests tests/presentation_tests.cpp)
target_link_libraries(presentation_tests PRIVATE reminiscence2_engine)
add_test(NAME presentation COMMAND presentation_tests)
set_tests_properties(presentation PROPERTIES TIMEOUT 60 ENVIRONMENT "SDL_VIDEODRIVER=dummy;SDL_AUDIODRIVER=dummy;SDL_RENDER_DRIVER=software")
add_executable(display_tests tests/display_tests.cpp)
target_link_libraries(display_tests PRIVATE reminiscence2_engine)
add_test(NAME display COMMAND display_tests)
set_tests_properties(display PROPERTIES TIMEOUT 30 ENVIRONMENT "SDL_VIDEODRIVER=dummy;SDL_AUDIODRIVER=dummy;SDL_RENDER_DRIVER=software")
add_executable(scaler_tests tests/scaler_tests.cpp)
target_link_libraries(scaler_tests PRIVATE reminiscence2_engine)
add_test(NAME scalers COMMAND scaler_tests)
add_executable(demo_assets tests/demo_assets.cpp)
target_link_libraries(demo_assets PRIVATE reminiscence2_engine)
if(REMINISCENCE2_DOS_DATA)
    add_test(NAME demo_missing_map COMMAND demo_assets "${REMINISCENCE2_DOS_DATA}"
        "${CMAKE_CURRENT_BINARY_DIR}/demo-fixtures")
    set_tests_properties(demo_missing_map PROPERTIES TIMEOUT 20)
endif()
add_executable(segacd_media_tests tests/segacd_media_tests.cpp)
target_link_libraries(segacd_media_tests PRIVATE reminiscence2_engine)
add_test(NAME segacd_media COMMAND segacd_media_tests "${CMAKE_CURRENT_BINARY_DIR}/segacd-media-fixtures")
add_executable(segacd_assets tests/segacd_assets.cpp)
target_link_libraries(segacd_assets PRIVATE reminiscence2_engine)
if(REMINISCENCE2_SEGACD_DATA)
    add_test(NAME segacd_assets COMMAND segacd_assets "${REMINISCENCE2_SEGACD_DATA}" "${CMAKE_CURRENT_BINARY_DIR}/segacd-validation")
endif()
add_executable(asset_library_tests tests/asset_library_tests.cpp)
target_link_libraries(asset_library_tests PRIVATE reminiscence2_engine)
add_test(NAME asset_library COMMAND asset_library_tests "${CMAKE_CURRENT_BINARY_DIR}/library-fixtures")
add_executable(music_source_tests tests/music_source_tests.cpp)
target_link_libraries(music_source_tests PRIVATE reminiscence2_engine)
add_test(NAME music_sources COMMAND music_source_tests
    "${CMAKE_CURRENT_BINARY_DIR}/soundtrack-fixtures" "${CMAKE_CURRENT_SOURCE_DIR}/tests/fixtures/sine.ogg")
if(REMINISCENCE2_AMIGA_DATA AND REMINISCENCE2_DOS_DATA)
    add_test(NAME music_source_assets COMMAND music_source_tests
        "${CMAKE_CURRENT_BINARY_DIR}/soundtrack-assets" "${CMAKE_CURRENT_SOURCE_DIR}/tests/fixtures/sine.ogg"
        "${REMINISCENCE2_AMIGA_DATA}" "${REMINISCENCE2_DOS_DATA}")
endif()
add_executable(startup_tests tests/startup_assets.cpp)
target_link_libraries(startup_tests PRIVATE reminiscence2_engine)
foreach(edition AMIGA DOS SEGACD)
    if(REMINISCENCE2_${edition}_DATA)
        string(TOLOWER "${edition}" edition_name)
        add_test(NAME startup_${edition_name} COMMAND startup_tests
            "${REMINISCENCE2_${edition}_DATA}"
            "${CMAKE_CURRENT_BINARY_DIR}/startup-${edition_name}" "${edition_name}")
        set_tests_properties(startup_${edition_name} PROPERTIES TIMEOUT 60)
    endif()
endforeach()
add_executable(weapon_assets_tests tests/weapon_assets.cpp)
target_link_libraries(weapon_assets_tests PRIVATE reminiscence2_engine)
if(REMINISCENCE2_DOS_DATA)
    add_test(NAME dos_assets COMMAND weapon_assets_tests "${REMINISCENCE2_DOS_DATA}"
        "${CMAKE_CURRENT_BINARY_DIR}/dos-test-output" dos)
    set_tests_properties(dos_assets PROPERTIES TIMEOUT 60)
endif()
if(REMINISCENCE2_SEGACD_DATA)
    add_test(NAME segacd_weapons COMMAND weapon_assets_tests "${REMINISCENCE2_SEGACD_DATA}"
        "${CMAKE_CURRENT_BINARY_DIR}/segacd-weapons" segacd)
    set_tests_properties(segacd_weapons PROPERTIES TIMEOUT 60)
endif()
add_executable(weapon_combat tests/weapon_combat.cpp)
target_link_libraries(weapon_combat PRIVATE reminiscence2_engine)
foreach(edition AMIGA DOS SEGACD)
    if(REMINISCENCE2_${edition}_DATA)
        string(TOLOWER "${edition}" edition_name)
        add_test(NAME combat_${edition_name} COMMAND weapon_combat
            "${REMINISCENCE2_${edition}_DATA}" "${CMAKE_CURRENT_BINARY_DIR}/combat-${edition_name}" "${edition_name}")
        set_tests_properties(combat_${edition_name} PROPERTIES TIMEOUT 30)
    endif()
endforeach()
add_executable(weapon_tests tests/weapon_tests.cpp)
target_link_libraries(weapon_tests PRIVATE reminiscence2_engine)
add_test(NAME weapon COMMAND weapon_tests)
add_executable(campaign_tests tests/campaign_tests.cpp)
target_link_libraries(campaign_tests PRIVATE reminiscence2_engine)
add_test(NAME campaign COMMAND campaign_tests "${CMAKE_CURRENT_BINARY_DIR}/campaign-fixtures")
set_tests_properties(campaign PROPERTIES TIMEOUT 30)
add_executable(progress_tests tests/progress_tests.cpp)
target_link_libraries(progress_tests PRIVATE reminiscence2_engine)
add_test(NAME progress COMMAND progress_tests "${CMAKE_CURRENT_BINARY_DIR}/progress-fixtures")
set_tests_properties(progress PROPERTIES TIMEOUT 20)
add_executable(reliability_tests tests/reliability_tests.cpp)
target_link_libraries(reliability_tests PRIVATE reminiscence2_engine)
add_test(NAME reliability COMMAND reliability_tests "${CMAKE_CURRENT_BINARY_DIR}/reliability-fixtures")
set_tests_properties(reliability PROPERTIES TIMEOUT 20)
add_executable(core_tests tests/core_tests.cpp)
target_link_libraries(core_tests PRIVATE reminiscence2_engine)
add_test(NAME core COMMAND core_tests "${CMAKE_CURRENT_BINARY_DIR}/test-fixtures")
add_executable(mac_menu_tests tests/mac_menu_tests.cpp)
target_link_libraries(mac_menu_tests PRIVATE reminiscence2_engine)
add_test(NAME mac_menus COMMAND mac_menu_tests "${CMAKE_CURRENT_BINARY_DIR}/mac-menu-fixtures")
set_tests_properties(mac_menus PROPERTIES TIMEOUT 20)
add_executable(music_tests tests/music_tests.cpp)
target_link_libraries(music_tests PRIVATE reminiscence2_engine)
add_test(NAME music COMMAND music_tests "${REMINISCENCE2_TEST_SOUNDFONT}")
set_tests_properties(music PROPERTIES TIMEOUT 30)
add_executable(platform_tests tests/platform_tests.cpp)
add_executable(input_audio_tests tests/input_audio_tests.cpp)
target_link_libraries(input_audio_tests PRIVATE reminiscence2_engine)
add_test(NAME input_audio COMMAND input_audio_tests "${CMAKE_CURRENT_BINARY_DIR}/input-audio-fixtures")
set_tests_properties(input_audio PROPERTIES TIMEOUT 20)
target_link_libraries(platform_tests PRIVATE reminiscence2_engine)
add_test(NAME platform COMMAND platform_tests)
set_tests_properties(platform PROPERTIES TIMEOUT 20 ENVIRONMENT "SDL_VIDEODRIVER=dummy;SDL_AUDIODRIVER=dummy;SDL_RENDER_DRIVER=software")
add_executable(settings_tests tests/settings_tests.cpp)
target_link_libraries(settings_tests PRIVATE reminiscence2_engine dear_imgui)
add_test(NAME settings COMMAND settings_tests "${CMAKE_CURRENT_BINARY_DIR}/settings-fixtures")
set_tests_properties(settings PROPERTIES TIMEOUT 30 ENVIRONMENT "SDL_VIDEODRIVER=dummy;SDL_AUDIODRIVER=dummy;SDL_RENDER_DRIVER=software")
add_executable(format_tests tests/format_tests.cpp)
target_link_libraries(format_tests PRIVATE reminiscence2_engine)
add_test(NAME formats COMMAND format_tests "${CMAKE_CURRENT_BINARY_DIR}/format-fixtures")
set_tests_properties(formats PROPERTIES TIMEOUT 20)
add_executable(cutscene_tests tests/cutscene_tests.cpp)
target_link_libraries(cutscene_tests PRIVATE reminiscence2_engine)
add_test(NAME cutscenes COMMAND cutscene_tests "${CMAKE_CURRENT_BINARY_DIR}/cutscene-fixtures")
set_tests_properties(cutscenes PROPERTIES TIMEOUT 20)
find_package(Python3 3.9 COMPONENTS Interpreter QUIET)
if(Python3_Interpreter_FOUND)
    if(TARGET reminiscence2-editor)
        add_test(NAME editor_ui COMMAND "${Python3_EXECUTABLE}"
            "${CMAKE_CURRENT_SOURCE_DIR}/tools/check_editor_ui.py" "$<TARGET_FILE:reminiscence2-editor>"
            "${CMAKE_CURRENT_SOURCE_DIR}/examples/editor/workshop/project.r2project.json")
        set_tests_properties(editor_ui PROPERTIES TIMEOUT 140)
        foreach(edition AMIGA DOS SEGACD)
            if(REMINISCENCE2_${edition}_DATA)
                string(TOLOWER "${edition}" editor_edition)
                add_test(NAME editor_campaign_${editor_edition} COMMAND "${Python3_EXECUTABLE}"
                    "${CMAKE_CURRENT_SOURCE_DIR}/tools/check_campaign_player.py"
                    "$<TARGET_FILE:reminiscence2>" "${REMINISCENCE2_${edition}_DATA}")
                set_tests_properties(editor_campaign_${editor_edition} PROPERTIES TIMEOUT 50)
                add_test(NAME editor_ui_${editor_edition} COMMAND "${Python3_EXECUTABLE}"
                    "${CMAKE_CURRENT_SOURCE_DIR}/tools/check_editor_ui.py" "$<TARGET_FILE:reminiscence2-editor>"
                    "${CMAKE_CURRENT_SOURCE_DIR}/examples/editor/workshop/project.r2project.json"
                    "--assets=${REMINISCENCE2_${edition}_DATA}")
                set_tests_properties(editor_ui_${editor_edition} PROPERTIES TIMEOUT 140)
                add_test(NAME editor_session_${editor_edition} COMMAND "${Python3_EXECUTABLE}"
                    "${CMAKE_CURRENT_SOURCE_DIR}/tools/check_editor_session.py" "$<TARGET_FILE:reminiscence2>"
                    "${CMAKE_CURRENT_BINARY_DIR}/native-${editor_edition}" "${REMINISCENCE2_${edition}_DATA}")
                set_tests_properties(editor_session_${editor_edition} PROPERTIES TIMEOUT 60
                    FIXTURES_REQUIRED native_${editor_edition})
                add_test(NAME editor_lab_${editor_edition} COMMAND "${Python3_EXECUTABLE}"
                    "${CMAKE_CURRENT_SOURCE_DIR}/tools/check_editor_ui.py" "$<TARGET_FILE:reminiscence2-editor>"
                    "${CMAKE_CURRENT_SOURCE_DIR}/examples/editor/module-lab/project.r2project.json"
                    "--assets=${REMINISCENCE2_${edition}_DATA}")
                set_tests_properties(editor_lab_${editor_edition} PROPERTIES TIMEOUT 140)
            endif()
        endforeach()
    endif()
    if(TARGET reminiscence2-export-mcd)
        add_dependencies(segacd_media_tests reminiscence2-export-mcd)
        add_test(NAME movie_upscaling COMMAND "${Python3_EXECUTABLE}" -m unittest
            discover -s tests -p test_upscale_movies.py -v)
        set_tests_properties(movie_upscaling PROPERTIES
            WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}" TIMEOUT 60
            ENVIRONMENT "REMINISCENCE2_MCD_EXPORTER=$<TARGET_FILE:reminiscence2-export-mcd>")
    endif()
    add_test(NAME segacd_extractor COMMAND "${Python3_EXECUTABLE}" tests/test_extract_segacd.py)
    set_tests_properties(segacd_extractor PROPERTIES WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}" TIMEOUT 30)
    add_test(NAME cutscene_frontend COMMAND "${Python3_EXECUTABLE}" -m unittest
        discover -s tests -p test_play_cutscenes.py -v)
    set_tests_properties(cutscene_frontend PROPERTIES
        WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}" TIMEOUT 60
        ENVIRONMENT "REMINISCENCE2_ENGINE=$<TARGET_FILE:reminiscence2>")
endif()
add_test(NAME cli COMMAND "${CMAKE_COMMAND}"
    "-DENGINE=$<TARGET_FILE:reminiscence2>"
    "-DENGINE_VERSION=${REMINISCENCE2_DISPLAY_VERSION}"
    "-DTEST_ROOT=${CMAKE_CURRENT_BINARY_DIR}/cli-fixtures"
    -P "${CMAKE_CURRENT_SOURCE_DIR}/tests/cli.cmake")
set_tests_properties(core cli PROPERTIES TIMEOUT 20)
if(REMINISCENCE2_AMIGA_DATA)
    add_test(NAME cutscene_assets COMMAND cutscene_tests
        "${CMAKE_CURRENT_BINARY_DIR}/cutscene-test-output" "${REMINISCENCE2_AMIGA_DATA}")
    set_tests_properties(cutscene_assets PROPERTIES TIMEOUT 60)
    add_executable(amiga_assets tests/amiga_assets.cpp)
    target_link_libraries(amiga_assets PRIVATE reminiscence2_engine)
    add_test(NAME amiga_assets COMMAND amiga_assets "${REMINISCENCE2_AMIGA_DATA}"
        "${CMAKE_CURRENT_BINARY_DIR}/amiga-test-output")
    set_tests_properties(amiga_assets PROPERTIES TIMEOUT 60)
endif()
get_property(test_targets DIRECTORY PROPERTY BUILDSYSTEM_TARGETS)
foreach(test_target IN LISTS test_targets)
    if(test_target MATCHES "_tests$|^amiga_assets$|^demo_assets$")
        target_compile_definitions(${test_target} PRIVATE SDL_MAIN_HANDLED)
    endif()
endforeach()
if(REMINISCENCE2_SANITIZERS)
    get_property(engine_tests DIRECTORY PROPERTY TESTS)
    set_property(TEST ${engine_tests} APPEND PROPERTY ENVIRONMENT "UBSAN_OPTIONS=halt_on_error=1:print_stacktrace=1")
endif()
