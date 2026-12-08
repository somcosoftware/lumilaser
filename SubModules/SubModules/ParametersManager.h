#pragma once

#include "Protocol.h"

#include <QObject>
#include <QList>
#include <QTimer>
#include <optional>

#ifdef RASPBERRY_PI
#include <gpiod.hpp>
#endif

class ParametersManager : public QObject {
    QList<Protocol*> _protocols;
    int _currentOperation;

    Q_OBJECT
    Q_PROPERTY(QString currentOperationName READ currentOperationName NOTIFY currentOperationNameChanged FINAL)
    Q_PROPERTY(QString operationBodyPart READ operationBodyPart WRITE setOperationBodyPart NOTIFY operationBodyPartChanged FINAL)
    Q_PROPERTY(QString operationMuscle READ operationMuscle WRITE setOperationMuscle NOTIFY operationMuscleChanged FINAL)

    Q_PROPERTY(int maxTime READ maxTime CONSTANT)
    Q_PROPERTY(int currentTime READ currentTime WRITE setCurrentTime NOTIFY currentTimeChanged FINAL)
    Q_PROPERTY(double currentPower READ currentPower WRITE setCurrentPower NOTIFY currentPowerChanged FINAL)
    Q_PROPERTY(int currentDutyCycle READ currentDutyCycle WRITE setCurrentDutyCycle NOTIFY currentDutyCycleChanged FINAL)
    Q_PROPERTY(double currentFluence READ currentFluence WRITE setCurrentFluence NOTIFY currentFluenceChanged FINAL)

    Q_PROPERTY(QList<Protocol*> predefinedProtocols READ predefinedProtocols CONSTANT)

    // True while the LED/laser output is switched on (requested state, also without GPIO hardware).
    Q_PROPERTY(bool emissionActive READ emissionActive NOTIFY emissionActiveChanged FINAL)

public:
    explicit ParametersManager();
    explicit ParametersManager(const ParametersManager&) = delete;
    ParametersManager& operator=(const ParametersManager&) = delete;
    ~ParametersManager();

    QList<Protocol*> predefinedProtocols() const;

    Q_INVOKABLE void setOperationIndex(int index);
    QString currentOperationName() const;

    int currentTime() const;
    Q_INVOKABLE void setCurrentTime(int newCurrentTime);

    double currentPower() const;
    Q_INVOKABLE void setCurrentPower(double newCurrentPower);

    int currentDutyCycle() const;
    Q_INVOKABLE void setCurrentDutyCycle(int newCurrentDutyCycle);

    double currentFluence() const;
    Q_INVOKABLE void setCurrentFluence(double newCurrentFluence);

    int maxTime() const;

    QString operationMuscle() const;
    Q_INVOKABLE void setOperationMuscle(const QString &newOperationMuscle);

    QString operationBodyPart() const;
    Q_INVOKABLE void setOperationBodyPart(const QString &newOperationBodyPart);

    bool emissionActive() const;
    // Drives the LED and laser lines inactive whatever QML does. `reason` is logged.
    void switchEmissionOff(const char *reason);
    // Opens (true) or closes (false) the emission window. Called when the Procedure state is
    // entered or left. Closing it switches emission off.
    void setProcedureActive(bool active);

public slots:
    void startOperation();
    // Natural completion: the whole time was delivered.
    void endOperation();
    // The user stopped the procedure; `deliveredSeconds` is the time actually delivered.
    void stopOperation(int deliveredSeconds);
    void resetParameters();
    void setLedPower(bool on);

signals:
    void operationStarted();
    void operationEnded(int currentOperation);
    void currentOperationNameChanged();
    void operationMuscleChanged();
    void operationBodyPartChanged();

    void currentTimeChanged();
    void currentPowerChanged();
    void currentDutyCycleChanged();
    void currentFluenceChanged();
    void emissionActiveChanged();

private:
    QList<Protocol*> initPredefinedProtocols() const;

    void logOperation(int deliveredSeconds, bool stopped) const;
    QString logCurrentDate() const;

    void setupGpio();
    void setEmission(bool on, const char *reason);

    int _currentTime = 0;
    double _currentPower = 0.0;
    int _currentDutyCycle = 0;
    double _currentFluence = 0.0;
    QString m_operationMuscle = "";
    QString m_operationBodyPart = "";
    bool m_emissionActive = false;
    // Emission can be switched on only once per Procedure state, and only while in it.
    bool m_emissionAllowed = false;
    // Switches emission off if QML has not done so by the end of the set time.
    QTimer m_emissionCutoff;

#ifdef RASPBERRY_PI
    std::optional<gpiod::line_request> m_request;
#endif
};
