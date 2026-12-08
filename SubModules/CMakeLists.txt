message(STATUS "sub-cmake-started: '${CMAKE_CURRENT_SOURCE_DIR}'")

############################################################################################################
# DEFINE LIB NAME:
get_filename_component(MODULE_DIR_NAME ${CMAKE_CURRENT_SOURCE_DIR} NAME)
string(REPLACE " " "_" MODULE_DIR_NAME ${MODULE_DIR_NAME})
if("${MODULE_DIR_NAME}" STREQUAL "")
    message(FATAL_ERROR "FATAL_ERROR::${CMAKE_CURRENT_LIST_LINE}: SubModulesOutput dir empty")
endif()
if (${LM_VERBOSE} MATCHES ON)
    message("[${MODULE_DIR_NAME}]: module-static-lib-name: '${MODULE_DIR_NAME}'")
endif()

############################################################################################################
file(GLOB_RECURSE MODULE_HEADERS "${CMAKE_CURRENT_SOURCE_DIR}/${MODULE_DIR_NAME}/*.h")
file(GLOB_RECURSE MODULE_SOURCES "${CMAKE_CURRENT_SOURCE_DIR}/${MODULE_DIR_NAME}/*.cpp")
if("${MODULE_HEADERS}" STREQUAL "")
    message(WARNING "WARNING::${MODULE_DIR_NAME}::${CMAKE_CURRENT_LIST_LINE}: Missing headers")
endif()
if("${MODULE_SOURCES}" STREQUAL "")
    message(WARNING "WARNING::${MODULE_DIR_NAME}::${CMAKE_CURRENT_LIST_LINE}: Missing sources")
endif()
if (${LM_VERBOSE} MATCHES ON)
    message("[${MODULE_DIR_NAME}]: headers:\n${MODULE_HEADERS}")
    message("[${MODULE_DIR_NAME}]: sources:\n${MODULE_SOURCES}\n")
endif()

############################################################################################################
add_library(${MODULE_DIR_NAME} STATIC
    ${MODULE_SOURCES}
    ${MODULE_HEADERS}
)
set_target_properties(${MODULE_DIR_NAME} PROPERTIES
    ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/SubModulesOutput"
    LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/SubModulesOutput"
    RUNSUB_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/SubModulesOutput"
)
# Headers are included as "SubModules/<Header>.h" by this library and by MasterModule.
target_include_directories(${MODULE_DIR_NAME}
    PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}
)
target_link_libraries(${MODULE_DIR_NAME}
    PUBLIC Qt6::Quick Qt6::Qml
    PRIVATE lm_build_settings
)

############################################################################################################
# QML module "AppControllers": the C++ types marked QML_ELEMENT / QML_ANONYMOUS and the singletons
# declared in QmlSingletons.h. MasterModule links the static plugin target (SubModulesplugin).
qt_add_qml_module(${MODULE_DIR_NAME}
    URI AppControllers
)
# The generated type registration code includes the headers by file name only.
target_include_directories(${MODULE_DIR_NAME}
    PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/${MODULE_DIR_NAME}
)

############################################################################################################
# RASPBERRY_PI: GPIO LED/laser output through libgpiod v2 C++ bindings (gpiod.hpp).
# Off by default so that desktop Linux and Windows build without libgpiod.
option(RASPBERRY_PI "Build for Raspberry Pi: drive the LED/laser GPIO lines with libgpiod" OFF)
if (RASPBERRY_PI)
    if (NOT CMAKE_SYSTEM_NAME STREQUAL "Linux")
        message(FATAL_ERROR "RASPBERRY_PI=ON is supported on Linux only")
    endif()
    find_path(GPIODCXX_INCLUDE_DIR gpiod.hpp)
    find_library(GPIODCXX_LIBRARY gpiodcxx)
    find_library(GPIOD_LIBRARY gpiod)
    if (NOT GPIODCXX_INCLUDE_DIR OR NOT GPIODCXX_LIBRARY OR NOT GPIOD_LIBRARY)
        message(FATAL_ERROR
            "RASPBERRY_PI=ON needs libgpiod 2.x with its C++ bindings (gpiod.hpp, libgpiodcxx, libgpiod). "
            "Install them, or configure with -DRASPBERRY_PI=OFF.")
    endif()
    # PUBLIC: ParametersManager.h changes its members under RASPBERRY_PI.
    target_compile_definitions(${MODULE_DIR_NAME} PUBLIC RASPBERRY_PI)
    target_include_directories(${MODULE_DIR_NAME} PRIVATE ${GPIODCXX_INCLUDE_DIR})
    target_link_libraries(${MODULE_DIR_NAME} PRIVATE ${GPIODCXX_LIBRARY} ${GPIOD_LIBRARY})
endif()

############################################################################################################
if (${LM_VERBOSE} MATCHES ON)
    message("[${MODULE_DIR_NAME}]: raspberry-pi: '${RASPBERRY_PI}'\n")
endif()
