cmake_minimum_required(VERSION 3.10.0)

project(maliit-nemo-keyboard
        VERSION 0.102
        DESCRIPTION "mallit nemomobile keyboard")

include(FeatureSummary)
include(GNUInstallDirs)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_CXX_STANDARD 11)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_INSTALL_PREFIX "/usr" CACHE PATH "..." FORCE)

set(QT_MIN_VERSION "6.0.0")
find_package(Qt6 ${QT_MIN_VERSION} COMPONENTS Gui Qml Quick LinguistTools Test REQUIRED)
find_package(PkgConfig)
pkg_check_modules(MLITE6 mlite6 REQUIRED IMPORTED_TARGET)
pkg_check_modules(HUNSPELL hunspell REQUIRED IMPORTED_TARGET)
pkg_check_modules(GLACIER glacierapp IMPORTED_TARGET)
pkg_check_modules(MALLIT-FRAMEWORK maliit6-framework IMPORTED_TARGET)

enable_testing()

add_subdirectory("src")
add_subdirectory("tests")
add_subdirectory("settings-plugin")


install(FILES qml/nemo-keyboard.qml
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/maliit6/plugins/)

install(FILES data/org.maliit.server.service
    DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/dbus-1/services/)

install(FILES data/maliit-server.service
    DESTINATION ${CMAKE_INSTALL_PREFIX}/lib/systemd/user/)

install(FILES data/maliit-server.conf
    DESTINATION ${CMAKE_INSTALL_FULL_SYSCONFDIR}/xdg/maliit.org
    RENAME server.conf)

install(FILES data/maliit-server.sh
    DESTINATION ${CMAKE_INSTALL_DIR}/etc/profile.d/)

install(DIRECTORY qml/org/nemomobile
    DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/maliit6/plugins/org)

install(DIRECTORY layouts/
    DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-keyboard/layouts)

install(FILES data/presage.xml
    DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-keyboard)
