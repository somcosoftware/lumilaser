cmake_minimum_required(VERSION 3.16)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_STANDARD 17)
set(LM_VERBOSE OFF)

project(LaserMedical VERSION 0.0.0 LANGUAGES CXX)

message(STATUS "######################################################################################################################################## --")
message(STATUS "top-level-cmake-started: '${CMAKE_CURRENT_SOURCE_DIR}'")

if (${LM_VERBOSE} MATCHES ON)
    message("[TopLevel]: project-name: '${CMAKE_PROJECT_NAME}'")
    message("[TopLevel]: project-version: '${CMAKE_PROJECT_VERSION}'")
    message("[TopLevel]: current-build-type: '${CMAKE_BUILD_TYPE}'")
    message("[TopLevel]: project-directory: '${CMAKE_SOURCE_DIR}'")
    message("[TopLevel]: cmake-file-directory: '${CMAKE_CURRENT_SOURCE_DIR}'")
    message("[TopLevel]: build-directory: '${CMAKE_BINARY_DIR}'")
endif()

############################################################################################################
### QT_DEPENDENCIES:
# Quick3D and QuickControls2 are used from QML only; they are listed so that a Qt kit
# without them fails at configure time instead of at run time. QtQuick.Shapes and QtQuick.Effects
# ship with Qt Quick (qtdeclarative) and have no public CMake package in Qt 6.8.
# Quick3DAssetImport: its assimp plugin loads the .glb model (RuntimeLoader); linking it makes
# the deploy script (MasterModule/CMakeLists.txt) install that plugin.
find_package(Qt6 6.8 REQUIRED COMPONENTS
    Qml
    Quick
    QuickControls2
    QuickLayouts
    Quick3D
    Quick3DAssetImport
)

############################################################################################################
### QML_MODULES:
# QML modules use the ':/qt/qml/' resource prefix (part of the engine's default import path).
qt_policy(SET QTP0001 NEW)
# Every QML module of the project (see qt_add_qml_module calls) is written to <build>/qml/<URI>,
# so one import path finds them all, for qmllint, qmlls, Qt Creator and the build tools alike.
set(QT_QML_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/qml)

############################################################################################################
### IN_APP_DEFINES:
# Used by MasterModule only (main.cpp). Generator expressions keep them correct with
# multi-config generators (Visual Studio, Ninja Multi-Config), where CMAKE_BUILD_TYPE is empty.
set(LM_APP_DEFINES
    LM_APP_PATH="${CMAKE_CURRENT_SOURCE_DIR}"
    LM_APP_NAME="${CMAKE_PROJECT_NAME}"
    LM_APP_MARKETING_NAME="LumiLaser"
    LM_APP_VERSION="${CMAKE_PROJECT_VERSION}"
    LM_APP_BUILD_TYPE="$<CONFIG>"
)

############################################################################################################
### COMPILE_SETTINGS:
# Shared by SubModules and MasterModule: link it PRIVATE to get the warning flags, the C++ standard,
# the LM_DEBUG_ONLY define (Debug configuration only) and, if enabled, the sanitizers.
option(LM_ENABLE_SANITIZERS "Build with AddressSanitizer and UndefinedBehaviorSanitizer (GCC/Clang only)" OFF)

add_library(lm_build_settings INTERFACE)
target_compile_features(lm_build_settings INTERFACE cxx_std_17)
target_compile_definitions(lm_build_settings INTERFACE
    $<$<CONFIG:Debug>:LM_DEBUG_ONLY>
)
if (MSVC)
    target_compile_options(lm_build_settings INTERFACE /W4)
else()
    target_compile_options(lm_build_settings INTERFACE -Wall -Wextra -pedantic)
endif()

if (LM_ENABLE_SANITIZERS)
    if (MSVC)
        message(FATAL_ERROR "LM_ENABLE_SANITIZERS is supported with GCC and Clang only")
    endif()
    set(LM_SANITIZER_FLAGS -fsanitize=address,undefined -fno-omit-frame-pointer)
    target_compile_options(lm_build_settings INTERFACE ${LM_SANITIZER_FLAGS})
    target_link_options(lm_build_settings INTERFACE ${LM_SANITIZER_FLAGS})
endif()

if (${LM_VERBOSE} MATCHES ON)
    get_target_property(LM_USED_FLAGS lm_build_settings INTERFACE_COMPILE_OPTIONS)
    message("[TopLevel]: compilation-flags: '${LM_USED_FLAGS}'")
    message("[TopLevel]: sanitizers: '${LM_ENABLE_SANITIZERS}'")
endif()

############################################################################################################
### PROJECT_MODULES:
add_subdirectory(SubModules)
add_subdirectory(MasterModule)
