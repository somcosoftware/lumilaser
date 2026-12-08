# QML module "interactive": buttons, sliders, dials and the body-part hit areas.
qt_add_library(lm_interactive STATIC)
qt_add_qml_module(lm_interactive
    URI interactive
    QML_FILES
        BodyPartAreas.qml
        GlowingDial.qml
        GlowingSlider.qml
        SideMenuButton.qml
        WideIconButton.qml
)
# QML modules imported by this one: linking them builds them first, so the QML tools see their types.
target_link_libraries(lm_interactive PRIVATE lm_visual SubModules)
