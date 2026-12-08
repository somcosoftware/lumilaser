message(STATUS "sub-cmake-started: '${CMAKE_CURRENT_SOURCE_DIR}'")

############################################################################################################
# DEFINE_EXEC_NAME:
get_filename_component(MODULE_DIR_NAME ${CMAKE_CURRENT_SOURCE_DIR} NAME)
string(REPLACE " " "_" MODULE_DIR_NAME ${MODULE_DIR_NAME})
if (${LM_VERBOSE} MATCHES ON)
    message("[${MODULE_DIR_NAME}]: module-exec-name: '${MODULE_DIR_NAME}'")
endif()

############################################################################################################
file(GLOB_RECURSE THIS_PROJECT_HEADERS "${CMAKE_CURRENT_SOURCE_DIR}/*.h")
file(GLOB_RECURSE THIS_PROJECT_SOURCES "${CMAKE_CURRENT_SOURCE_DIR}/*.cpp")
if (${LM_VERBOSE} MATCHES ON)
    message("[${MODULE_DIR_NAME}]: headers:\n ${THIS_PROJECT_HEADERS}")
    message("[${MODULE_DIR_NAME}]: sources:\n ${THIS_PROJECT_SOURCES}\n")
endif()

############################################################################################################
# Qt Creator's QML code model: all project QML modules are built into QT_QML_OUTPUT_DIRECTORY.
list(APPEND QML_IMPORT_PATH ${QT_QML_OUTPUT_DIRECTORY})
list(REMOVE_DUPLICATES QML_IMPORT_PATH)
set(QML_IMPORT_PATH ${QML_IMPORT_PATH}
    CACHE STRING "Qml modules import paths"
    FORCE
)

############################################################################################################
# QML_MODULES: one static QML module per qml/ subfolder, named after the folder
# (arranging, interactive, interactive.d3, views, visual).
add_subdirectory(qml/visual)
add_subdirectory(qml/interactive)
add_subdirectory(qml/interactive/d3)
add_subdirectory(qml/arranging)
add_subdirectory(qml/views)

############################################################################################################
qt_add_executable(${MODULE_DIR_NAME}
    main.cpp
    assets/assets.qrc
    ${THIS_PROJECT_HEADERS}
    ${THIS_PROJECT_SOURCES}
)
# QML module "LaserMedical": the application's top-level QML files (loaded from
# qrc:/qt/qml/LaserMedical/main.qml). The alias keeps them at the root of the module.
set_source_files_properties(qml/main.qml PROPERTIES QT_RESOURCE_ALIAS main.qml)
set_source_files_properties(qml/TimerPage.qml PROPERTIES QT_RESOURCE_ALIAS TimerPage.qml)
qt_add_qml_module(${MODULE_DIR_NAME}
    URI LaserMedical
    QML_FILES
        qml/main.qml
        qml/TimerPage.qml
)

############################################################################################################
# The *plugin targets are the static plugins of the QML modules; linking one also links its module.
target_link_libraries(${MODULE_DIR_NAME}
    PRIVATE
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::QuickLayouts
        Qt6::Quick3D
        Qt6::Quick3DAssetImport
        SubModules
        SubModulesplugin
        lm_visualplugin
        lm_interactiveplugin
        lm_interactive_d3plugin
        lm_arrangingplugin
        lm_viewsplugin
        lm_build_settings
)
target_compile_definitions(${MODULE_DIR_NAME}
    PRIVATE
        ${LM_APP_DEFINES}
        $<$<OR:$<CONFIG:Debug>,$<CONFIG:RelWithDebInfo>>:QT_QML_DEBUG>
)

############################################################################################################
# 3D MODEL: the human model is not included in the repository. If assets/model/Male0_05.glb exists it is
# built into the app as qrc:/model/Male0_05.glb; without it the app builds and runs with an empty 3D view.
set(LM_HUMAN_MODEL "${CMAKE_CURRENT_SOURCE_DIR}/assets/model/Male0_05.glb")
if (EXISTS "${LM_HUMAN_MODEL}")
    qt_add_resources(${MODULE_DIR_NAME} "human_model"
        PREFIX "/"
        BASE assets
        FILES assets/model/Male0_05.glb
    )
else()
    message(WARNING "3D model not found: ${LM_HUMAN_MODEL}. "
                    "The app is built without the human model (see README, \"3D model not included\").")
endif()
############################################################################################################
if (${LM_VERBOSE} MATCHES ON)
    get_target_property(MASTERMODULE_USED_DEFINES ${MODULE_DIR_NAME} COMPILE_DEFINITIONS)
    message("[${MODULE_DIR_NAME}]: compile-definitions:  \t'${MASTERMODULE_USED_DEFINES}'\n")
endif()

############################################################################################################
# INSTALL / DEPLOY (cmake --install <build> --prefix <dir>): installs the executable and, through Qt's
# deploy script, the Qt libraries, plugins and QML modules it needs (our own QML modules are static
# and linked into the executable). Linux: <prefix>/bin + <prefix>/lib; Windows: windeployqt layout.
include(GNUInstallDirs)
# Linux: the deploy script copies the Qt libraries to <prefix>/lib; the executable finds them there.
if (UNIX AND NOT APPLE)
    set_target_properties(${MODULE_DIR_NAME} PROPERTIES INSTALL_RPATH "$ORIGIN/../${CMAKE_INSTALL_LIBDIR}")
endif()
install(TARGETS ${MODULE_DIR_NAME}
    BUNDLE DESTINATION .
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
qt_generate_deploy_qml_app_script(
    TARGET ${MODULE_DIR_NAME}
    OUTPUT_SCRIPT LM_DEPLOY_SCRIPT
    NO_TRANSLATIONS         # the app has no translations; skip Qt's own .qm files
    NO_COMPILER_RUNTIME     # Windows: the MSVC runtime DLLs are installed below instead
)
install(SCRIPT ${LM_DEPLOY_SCRIPT})

# Windows: windeployqt only bundles the Visual C++ runtime when run from a Visual Studio developer
# environment, so install the MSVC runtime DLLs next to the executable with CMake's own module.
if (MSVC)
    set(CMAKE_INSTALL_SYSTEM_RUNTIME_DESTINATION ${CMAKE_INSTALL_BINDIR})
    include(InstallRequiredSystemLibraries)
endif()
