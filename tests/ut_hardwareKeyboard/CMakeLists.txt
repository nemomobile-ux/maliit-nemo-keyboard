set(TESTNAME hardwareKeyboard)

add_executable(ut_${TESTNAME}
    ut_${TESTNAME}.cpp
    ${CMAKE_SOURCE_DIR}/src/hardwarekeyboard.cpp
    ${CMAKE_SOURCE_DIR}/src/hardwarekeyboard.h)

target_link_libraries(ut_${TESTNAME}
    Qt6::Core
    Qt6::Test)

add_test(ut_${TESTNAME} ut_${TESTNAME})
