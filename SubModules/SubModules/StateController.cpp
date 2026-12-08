#include "StateController.h"
#include <qdebug.h>

StateController::StateController()
    : QObject(nullptr)
{}

StateController::State StateController::currentState() const
{
    return m_currentState;
}

void StateController::setCurrentState(StateController::State newCurrentState)
{
    if (m_currentState == newCurrentState)
        return;
    const bool leavingProcedure = m_currentState == Procedure;
    m_currentState = newCurrentState;
    // Before currentStateChanged, so the LED/laser is off before QML unloads the timer page.
    if (leavingProcedure)
        emit procedureLeft();
    emit currentStateChanged();
}

bool StateController::usePredefined() const
{
    return m_usePredefined;
}

void StateController::setUsePredefined(bool newUsePredefined)
{
    if (m_usePredefined == newUsePredefined)
        return;
    m_usePredefined = newUsePredefined;
    emit usePredefinedChanged();
}
