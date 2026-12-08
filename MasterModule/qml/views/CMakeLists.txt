# QML module "views": the pages shown next to or over the 3D view.
qt_add_library(lm_views STATIC)
qt_add_qml_module(lm_views
    URI views
    QML_FILES
        BodyPartSelectorView.qml
        D3View.qml
        HistoryView.qml
        MuscleSelectionView.qml
        ParametersView.qml
        ProtocolsView.qml
        ServiceView.qml
)
# QML modules imported by this one: linking them builds them first, so the QML tools see their types.
target_link_libraries(lm_views PRIVATE lm_arranging lm_interactive lm_interactive_d3 lm_visual SubModules)
