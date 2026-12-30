find_package(Glacier 0.8 COMPONENTS App REQUIRED)

set(SRC main.cpp
    maliitquick.h
    fakeinputmethod.cpp
    fakeinputmethod.h)

add_executable(glacier-keyboardtest ${SRC} ${RESOURCES}
    fakekeyoverridequick.h fakekeyoverridequick.cpp)

target_link_libraries(glacier-keyboardtest
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        PkgConfig::GLACIER
        PkgConfig::MALLIT-FRAMEWORK
)

# The layouts, the presage settings, the hunspell dictionaries and the presage databases under KEYBOARD_PREFIX_PATH:
# the layouts and settings of the source tree, the system dictionaries and databases
set(UI_STEPS_PREFIX ${CMAKE_CURRENT_BINARY_DIR}/prefix)
file(MAKE_DIRECTORY ${UI_STEPS_PREFIX}/usr/share/glacier-keyboard)
file(CREATE_LINK ${CMAKE_SOURCE_DIR}/layouts ${UI_STEPS_PREFIX}/usr/share/glacier-keyboard/layouts SYMBOLIC)
file(CREATE_LINK ${CMAKE_SOURCE_DIR}/data/presage.xml ${UI_STEPS_PREFIX}/usr/share/glacier-keyboard/presage.xml SYMBOLIC)
file(CREATE_LINK /usr/share/hunspell ${UI_STEPS_PREFIX}/usr/share/hunspell SYMBOLIC)
file(CREATE_LINK /usr/share/presage ${UI_STEPS_PREFIX}/usr/share/presage SYMBOLIC)

set(UI_STEPS_HOME ${CMAKE_CURRENT_BINARY_DIR}/ui-steps-home)
# Own HOME and XDG folders: dconf keeps the settings of the tests there
file(MAKE_DIRECTORY ${UI_STEPS_HOME} ${UI_STEPS_HOME}-layouts)
# A private session bus for dconf: without one the keyboard may lose its layout setting
add_test(NAME ui_steps COMMAND dbus-run-session -- $<TARGET_FILE:glacier-keyboardtest>)
set_tests_properties(ui_steps PROPERTIES
    TIMEOUT 120
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;\
GLACIER_TEST_STEPS=${CMAKE_SOURCE_DIR}/tests/steps/typing.steps;\
GLACIER_TEST_DIR=${CMAKE_BINARY_DIR}/screenshots;\
KEYBOARD_PREFIX_PATH=${UI_STEPS_PREFIX};\
HOME=${UI_STEPS_HOME};XDG_CONFIG_HOME=${UI_STEPS_HOME}/.config;\
XDG_DATA_HOME=${UI_STEPS_HOME}/.local/share;XDG_CACHE_HOME=${UI_STEPS_HOME}/.cache"
    ENVIRONMENT_MODIFICATION "QML_IMPORT_PATH=path_list_prepend:${CMAKE_BINARY_DIR};\
QML_IMPORT_PATH=path_list_prepend:${CMAKE_SOURCE_DIR}/tests/fake-qml")

# Each layout types its keys, also without a presage database
add_test(NAME ui_steps_layouts COMMAND dbus-run-session -- $<TARGET_FILE:glacier-keyboardtest>)
set_tests_properties(ui_steps_layouts PROPERTIES
    TIMEOUT 120
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;\
GLACIER_TEST_STEPS=${CMAKE_SOURCE_DIR}/tests/steps/layouts.steps;\
GLACIER_TEST_DIR=${CMAKE_BINARY_DIR}/screenshots;\
KEYBOARD_PREFIX_PATH=${UI_STEPS_PREFIX};\
HOME=${UI_STEPS_HOME}-layouts;XDG_CONFIG_HOME=${UI_STEPS_HOME}-layouts/.config;\
XDG_DATA_HOME=${UI_STEPS_HOME}-layouts/.local/share;XDG_CACHE_HOME=${UI_STEPS_HOME}-layouts/.cache"
    ENVIRONMENT_MODIFICATION "QML_IMPORT_PATH=path_list_prepend:${CMAKE_BINARY_DIR};\
QML_IMPORT_PATH=path_list_prepend:${CMAKE_SOURCE_DIR}/tests/fake-qml")
