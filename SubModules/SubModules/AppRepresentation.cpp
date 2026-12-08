#include "AppRepresentation.h"

#include "HistoryManager.h"
#include "ParametersManager.h"
#include "StateController.h"
#include "HumanViewController.h"
#include "WindowManager.h"



AppRepresentation::AppRepresentation():
    parametersManager(new ParametersManager()),
    historyManager(new HistoryManager()),
    windowManager(new WindowManager()),
    stateController(new StateController()),
    humanViewController(new HumanViewController())
{
    // Safety rules in C++, whatever page QML has loaded: the LED/laser can be switched on only in
    // the Procedure state, and leaving that state switches it off.
    QObject::connect(stateController, &StateController::procedureLeft, parametersManager, [this] {
        parametersManager->setProcedureActive(false);
    });
    QObject::connect(stateController, &StateController::currentStateChanged, parametersManager, [this] {
        if (stateController->currentState() == StateController::Procedure)
            parametersManager->setProcedureActive(true);
    });
}

AppRepresentation* AppRepresentation::getInstance() {
    static AppRepresentation* instance = new AppRepresentation();
    return instance;
}

AppRepresentation::~AppRepresentation() {
    delete parametersManager;
    delete historyManager;
    delete windowManager;
    delete stateController;
    delete humanViewController;
}
