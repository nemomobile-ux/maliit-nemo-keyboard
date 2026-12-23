set(TESTNAME predictorModel)

add_executable(ut_${TESTNAME}
    ut_${TESTNAME}.cpp
    ${CMAKE_SOURCE_DIR}/src/predictormodel.cpp
    ${CMAKE_SOURCE_DIR}/src/predict/candidatescallback.cpp
    ${CMAKE_SOURCE_DIR}/src/predict/spellchecker.cpp
    ${CMAKE_SOURCE_DIR}/src/predict/spellpredictworker.cpp)

target_compile_definitions(ut_${TESTNAME} PRIVATE HUNSPELL_DICT_PATH="/usr/share/hunspell")

target_link_libraries(ut_${TESTNAME}
    Qt6::Core
    Qt6::Test
    -lpresage -lhunspell)

# presage keeps its user database in HOME/.presage
set(TEST_HOME ${CMAKE_CURRENT_BINARY_DIR}/home)
file(MAKE_DIRECTORY ${TEST_HOME})
add_test(NAME ut_${TESTNAME} COMMAND $<TARGET_FILE:ut_${TESTNAME}>)
set_tests_properties(ut_${TESTNAME} PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;HOME=${TEST_HOME}")
