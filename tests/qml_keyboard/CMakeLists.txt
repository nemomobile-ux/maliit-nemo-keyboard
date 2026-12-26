# Touch tests of the keyboard: QML test cases press, move and release touch points on nemo-keyboard.qml; a fake input
# method records what the keys send. Needs qt6-quicktest-devel.
find_package(Qt6 COMPONENTS QuickTest QUIET)
if(NOT Qt6QuickTest_FOUND)
    message(STATUS "Qt6QuickTest not found: the keyboard touch tests are not built")
    return()
endif()

add_executable(tst_keyboard
    main.cpp
    ../uitools/fakeinputmethod.cpp
    ../uitools/fakeinputmethod.h
    ../uitools/fakekeyoverridequick.cpp
    ../uitools/fakekeyoverridequick.h
    ../uitools/maliitquick.h)

target_link_libraries(tst_keyboard
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickTest
    PkgConfig::MALLIT-FRAMEWORK)

# The layouts and presage settings of the source tree, the system hunspell dictionaries and presage databases under
# KEYBOARD_PREFIX_PATH, as in ui_steps
set(KEYBOARD_TEST_PREFIX ${CMAKE_CURRENT_BINARY_DIR}/prefix)
file(MAKE_DIRECTORY ${KEYBOARD_TEST_PREFIX}/usr/share/glacier-keyboard)
file(CREATE_LINK ${CMAKE_SOURCE_DIR}/layouts ${KEYBOARD_TEST_PREFIX}/usr/share/glacier-keyboard/layouts SYMBOLIC)
file(CREATE_LINK ${CMAKE_SOURCE_DIR}/data/presage.xml ${KEYBOARD_TEST_PREFIX}/usr/share/glacier-keyboard/presage.xml SYMBOLIC)
file(CREATE_LINK /usr/share/hunspell ${KEYBOARD_TEST_PREFIX}/usr/share/hunspell SYMBOLIC)
file(CREATE_LINK /usr/share/presage ${KEYBOARD_TEST_PREFIX}/usr/share/presage SYMBOLIC)
set(KEYBOARD_TEST_HOME ${CMAKE_CURRENT_BINARY_DIR}/home)
file(MAKE_DIRECTORY ${KEYBOARD_TEST_HOME})

# Nemo.Ngf from tests/fake-qml records the key feedback, without ngfd
add_test(NAME qml_keyboard
    COMMAND dbus-run-session -- $<TARGET_FILE:tst_keyboard> -input ${CMAKE_CURRENT_SOURCE_DIR})
set_tests_properties(qml_keyboard PROPERTIES
    TIMEOUT 600
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;\
KEYBOARD_PREFIX_PATH=${KEYBOARD_TEST_PREFIX};\
HOME=${KEYBOARD_TEST_HOME};XDG_CONFIG_HOME=${KEYBOARD_TEST_HOME}/.config;\
XDG_DATA_HOME=${KEYBOARD_TEST_HOME}/.local/share;XDG_CACHE_HOME=${KEYBOARD_TEST_HOME}/.cache"
    ENVIRONMENT_MODIFICATION "QML_IMPORT_PATH=path_list_prepend:${CMAKE_BINARY_DIR};\
QML_IMPORT_PATH=path_list_prepend:${CMAKE_SOURCE_DIR}/tests/fake-qml")
