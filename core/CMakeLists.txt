add_library(core STATIC)
target_sources(core
    PUBLIC
        FILE_SET cxx_modules TYPE CXX_MODULES
        BASE_DIRS ${CMAKE_CURRENT_SOURCE_DIR}
        FILES
            modules/auth.cppm
)

target_sources(core PRIVATE src/auth.cpp)

add_library(${PROJECT_NAME}::core ALIAS core)

set_target_properties(core PROPERTIES CXX_SCAN_FOR_MODULES ON)
