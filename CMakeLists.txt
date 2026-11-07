cmake_minimum_required(VERSION 3.16)

project(pluginSystems VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 Quick3D Concurrent Network)

if(NOT ASYNC_NATS_SOURCE_DIR AND DEFINED ENV{ASYNC_NATS_SOURCE_DIR})
    set(ASYNC_NATS_SOURCE_DIR "$ENV{ASYNC_NATS_SOURCE_DIR}")
endif()
if(NOT ASYNC_NATS_SOURCE_DIR OR NOT EXISTS "${ASYNC_NATS_SOURCE_DIR}/CMakeLists.txt")
    message(FATAL_ERROR
        "ASYNC_NATS_SOURCE_DIR must point at the async_nats repository. "
        "Build from the Nix dev shell with ./systems.")
endif()

# ASYNC_NATS_WITH_MAIN (alias: withMain) defaults to ON and compiles the
# library main. This program keeps main in main.cpp, so the switch stays OFF.
# OFF also leaves EventLoop.cpp out of the archive. That file is compiled
# into this target below, because main still calls EventLoop::setup and run.
set(withMain OFF)
set(ASYNC_NATS_WITH_MAIN OFF CACHE BOOL
    "Include process main in AsyncNats. pluginSystems supplies its own." FORCE)

# install() in async_nats is unconditional. Skip it so this prefix stays the
# application install, not an AsyncNats package prefix.
macro(install)
    if(NOT PLUGIN_SYSTEMS_SUPPRESS_INSTALL)
        _install(${ARGV})
    endif()
endmacro()
set(PLUGIN_SYSTEMS_SUPPRESS_INSTALL ON)
add_subdirectory("${ASYNC_NATS_SOURCE_DIR}" "${CMAKE_BINARY_DIR}/async_nats" EXCLUDE_FROM_ALL)
set(PLUGIN_SYSTEMS_SUPPRESS_INSTALL OFF)
unset(withMain)
if(ASYNC_NATS_WITH_MAIN)
    message(FATAL_ERROR "ASYNC_NATS_WITH_MAIN must be OFF. pluginSystems defines main.")
endif()

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(${PROJECT_NAME}
    resources.qrc
    main.cpp
    Application.cpp
    managers/src/ServiceConnector.cpp
    ${ASYNC_NATS_SOURCE_DIR}/src/AsyncNats/core/eventLoop/EventLoop.cpp
)
target_include_directories(${PROJECT_NAME} PUBLIC managers/include)
target_include_directories(${PROJECT_NAME} PRIVATE
    ${ASYNC_NATS_SOURCE_DIR}/src/AsyncNats/core/eventLoop/include
)

qt_add_qml_module(${PROJECT_NAME}
    URI MyApp
    QML_FILES
        Main.qml
        QML_FILES content/login/Login.qml
        QML_FILES content/login/LoginState.qml
        QML_FILES content/login/LoadingModules.qml
        QML_FILES content/GroundGrid.qml
        QML_FILES content/main/MainPage.qml
        QML_FILES content/main/Header.qml
        QML_FILES content/IconGlyph.qml
        QML_FILES content/main/InfiniteCanvas.qml
        QML_FILES content/main/CanvasWidget.qml
        QML_FILES content/main/ModuleSpotlight.qml
        QML_FILES content/modules/FighterModule.qml
        QML_FILES content/modules/ScanModule.qml
        SOURCES managers/include/LoginManager.h
        SOURCES managers/include/ModuleCatalog.h
)
set_target_properties(pluginSystems PROPERTIES CXX_SCAN_FOR_MODULES ON)

add_subdirectory(core)
# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(${PROJECT_NAME} PROPERTIES
    WIN32_EXECUTABLE TRUE
)

if(APPLE)
  set_target_properties(${PROJECT_NAME} PROPERTIES
#       MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appMyApp
        MACOSX_BUNDLE TRUE
        MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
        MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    )
endif()

target_link_libraries( ${PROJECT_NAME}
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::Quick3D Qt6::Network core AsyncNats::AsyncNats
)

include(GNUInstallDirs)
install(TARGETS ${PROJECT_NAME}
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
