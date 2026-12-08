# QML module "visual": display-only building blocks (text, icons, parameter tiles, stats overlay).
qt_add_library(lm_visual STATIC)
set_source_files_properties(Fonts.qml Format.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(lm_visual
    URI visual
    QML_FILES
        DottedShape.qml
        Fonts.qml
        Format.qml
        Icon.qml
        ParametersTile.qml
        PerformanceStatsOverlay.qml
        Text.qml
)
# QML modules imported by this one: linking them builds them first, so the QML tools see their types.
target_link_libraries(lm_visual PRIVATE SubModules)
