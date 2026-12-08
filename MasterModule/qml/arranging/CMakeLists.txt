# QML module "arranging": page background and side menu.
qt_add_library(lm_arranging STATIC)
set_source_files_properties(BodyParts.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(lm_arranging
    URI arranging
    QML_FILES
        BaseBackground.qml
        BodyParts.qml
        SideMenu.qml
)
# QML modules imported by this one: linking them builds them first, so the QML tools see their types.
target_link_libraries(lm_arranging PRIVATE lm_visual lm_interactive SubModules)
