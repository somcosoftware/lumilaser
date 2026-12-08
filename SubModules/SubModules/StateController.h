#ifndef STATECONTROLLER_H
#define STATECONTROLLER_H

#include <QObject>

class StateController : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool usePredefined READ usePredefined WRITE setUsePredefined NOTIFY usePredefinedChanged FINAL)
    Q_PROPERTY(State currentState READ currentState WRITE setCurrentState NOTIFY currentStateChanged FINAL)

public:
    enum State {
        Home,
        ProcedureSelect,
        PreDefinedProtocols,
        CustomProcedureAdjustParameters,
        BodyPartSelection,
        MuscleSelection,
        PreDefinedProcedureAdjustParameters,
        Procedure,
        History,
        Service
    };
    Q_ENUM(State);

    explicit StateController();
    explicit StateController(const StateController&) = delete;
    StateController& operator=(const StateController&) = delete;

    State currentState() const;
    Q_INVOKABLE void setCurrentState(StateController::State newCurrentState);

    bool usePredefined() const;
    Q_INVOKABLE void setUsePredefined(bool newUsePredefined);

signals:
    void currentStateChanged();
    void usePredefinedChanged();
    // Emitted when the state changes from Procedure to any other state.
    void procedureLeft();

private:
    State m_currentState = StateController::State::Home;
    bool m_usePredefined = false;
};

#endif // STATECONTROLLER_H
