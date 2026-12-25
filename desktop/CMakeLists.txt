cmake_minimum_required(VERSION 3.21)
project(LumenDesktop VERSION 0.2.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 6.4 REQUIRED COMPONENTS Quick QuickControls2)
qt_standard_project_setup(REQUIRES 6.4)

qt_add_executable(lumen-desktop
    main.cpp
    SystemActions.cpp
    SystemActions.h
)

target_link_libraries(lumen-desktop PRIVATE Qt6::Quick Qt6::QuickControls2)

qt_add_qml_module(lumen-desktop
    URI Lumen
    VERSION 1.0
    QML_FILES
        Main.qml
        GlassSurface.qml
        GlassButton.qml
)

install(TARGETS lumen-desktop
    BUNDLE DESTINATION .
    RUNTIME DESTINATION bin
)

install(FILES org.lumen.Desktop.desktop
    DESTINATION share/applications
)
install(FILES ../LICENSE ../README.md
    DESTINATION share/doc/lumen-desktop
)
install(FILES ../config/icons/lumen.svg
    DESTINATION share/icons/hicolor/scalable/apps
)
install(FILES ../config/plasma/Lumen.colors
    DESTINATION share/color-schemes
)
install(DIRECTORY ../config/plasma/desktoptheme/lumen
    DESTINATION share/plasma/desktoptheme
)
install(DIRECTORY ../config/plasma/look-and-feel/com.lumen.desktop
    DESTINATION share/plasma/look-and-feel
)
install(DIRECTORY ../config/plasma/layout-templates/com.lumen.panel
    DESTINATION share/plasma/layout-templates
)
install(FILES ../config/wallpapers/lumen.svg
    DESTINATION share/backgrounds
)

set(CPACK_PACKAGE_NAME "lumen-desktop")
set(CPACK_PACKAGE_VENDOR "Lumen Project")
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "Lumen Liquid Glass desktop preview and Plasma style")
set(CPACK_PACKAGE_VERSION ${PROJECT_VERSION})
set(CPACK_PACKAGE_CONTACT "Lumen Project")
set(CPACK_GENERATOR "DEB")
set(CPACK_DEBIAN_PACKAGE_MAINTAINER "Lumen Project")
set(CPACK_RPM_PACKAGE_LICENSE "MIT")
set(CPACK_RPM_PACKAGE_GROUP "System Environment/Desktops")
set(CPACK_RPM_PACKAGE_REQUIRES "qt6-qtbase, qt6-qtdeclarative, qt6-qtquickcontrols2")
set(CPACK_RPM_PACKAGE_RELEASE "1")
set(CPACK_RPM_PACKAGE_ARCHITECTURE "x86_64")
set(CPACK_DEBIAN_PACKAGE_SECTION "kde")
set(CPACK_DEBIAN_PACKAGE_ARCHITECTURE "amd64")
set(CPACK_DEBIAN_PACKAGE_DEPENDS "libqt6core6, libqt6gui6, libqt6qml6, libqt6quick6, libqt6quickcontrols2-6, qml6-module-qtqml, qml6-module-qtqml-models, qml6-module-qtqml-workerscript, qml6-module-qtquick, qml6-module-qtquick-controls, qml6-module-qtquick-layouts, qml6-module-qtquick-window, qml6-module-qtquick-templates")
include(CPack)
