cmake_minimum_required(VERSION 3.16)

project(pluginSystems VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 Concurrent )

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(${PROJECT_NAME}
    resources.qrc
    main.cpp
)
target_include_directories(${PROJECT_NAME} PUBLIC managers/include)

qt_add_qml_module(${PROJECT_NAME}
    URI MyApp
    QML_FILES
        Main.qml
        QML_FILES content/login/Login.qml
        QML_FILES content/main/MainPage.qml
        QML_FILES content/main/Header.qml
        QML_FILES content/login/LoginState.qml
        SOURCES managers/include/LoginManager.h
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
    PRIVATE Qt6::Quick Qt6::QuickControls2 core
)

include(GNUInstallDirs)
install(TARGETS ${PROJECT_NAME}
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
