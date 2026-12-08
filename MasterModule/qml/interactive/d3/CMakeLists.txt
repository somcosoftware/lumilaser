# QML module "interactive.d3": the 3D human model.
qt_add_library(lm_interactive_d3 STATIC)
qt_add_qml_module(lm_interactive_d3
    URI interactive.d3
    QML_FILES
        Model3D.qml
)
# QML modules imported by this one: linking them builds them first, so the QML tools see their types.
target_link_libraries(lm_interactive_d3 PRIVATE SubModules)
