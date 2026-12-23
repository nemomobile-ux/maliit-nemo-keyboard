set(TESTNAME layoutsModel)

set(SRC
    ut_${TESTNAME}.cpp
    ut_${TESTNAME}.h
    ${CMAKE_SOURCE_DIR}/src/keyboardslayoutmodel.cpp)

add_executable(ut_${TESTNAME} ${SRC})

target_link_libraries(ut_${TESTNAME}
    Qt6::Core
    Qt6::Test
    Qt6::Qml
    Qt6::Gui
    PkgConfig::MLITE6)

# A private session bus for dconf: without one each write fails later, and the value read back depends on timing
set(TEST_HOME ${CMAKE_CURRENT_BINARY_DIR}/home)
file(MAKE_DIRECTORY ${TEST_HOME})
# The layouts of the source tree, where the model looks for the installed ones
set(TEST_PREFIX ${CMAKE_CURRENT_BINARY_DIR}/prefix)
file(MAKE_DIRECTORY ${TEST_PREFIX}/usr/share/glacier-keyboard)
file(CREATE_LINK ${CMAKE_SOURCE_DIR}/layouts ${TEST_PREFIX}/usr/share/glacier-keyboard/layouts SYMBOLIC)
add_test(NAME ut_${TESTNAME} COMMAND dbus-run-session -- $<TARGET_FILE:ut_${TESTNAME}>)
set_tests_properties(ut_${TESTNAME} PROPERTIES
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;HOME=${TEST_HOME};XDG_CONFIG_HOME=${TEST_HOME}/.config;\
XDG_CACHE_HOME=${TEST_HOME}/.cache;KEYBOARD_PREFIX_PATH=${TEST_PREFIX}")
