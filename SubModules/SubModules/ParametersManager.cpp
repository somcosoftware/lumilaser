#include "ParametersManager.h"
#include "Protocol.h"
#include "AppRepresentation.h"
#include "HistoryManager.h"

#include <QCoreApplication>
#include <QDateTime>
#include <QLoggingCategory>
#include <QRandomGenerator>

#include <QDebug>
#include <algorithm>
#include <filesystem>

namespace {

// Every LED/laser state change is logged here, with or without GPIO hardware.
Q_LOGGING_CATEGORY(lcEmission, "lasermedical.emission")

// Extra time on top of the set procedure time before the C++ cutoff switches emission off.
constexpr int EMISSION_CUTOFF_MARGIN_S = 3;

#ifdef RASPBERRY_PI
const std::filesystem::path CHIP_PATH("/dev/gpiochip0");
// Line 17 (BCM GPIO 17) is pin 11 of the 40-pin header.
const gpiod::line::offset LASER_GPIO_LINE = 17;
// Line 18 (BCM GPIO 18) is pin 12 of the 40-pin header.
const gpiod::line::offset LED_GPIO_LINE = 18;
#endif

}

ParametersManager::ParametersManager():
    QObject(nullptr),
    _protocols(initPredefinedProtocols()),
    _currentOperation(-1)
{
    resetParameters();

    m_emissionCutoff.setSingleShot(true);
    connect(&m_emissionCutoff, &QTimer::timeout, this, [this] {
        qCWarning(lcEmission) << "Emission time limit reached: switching off";
        switchEmissionOff("emission time limit reached");
    });

#ifdef RASPBERRY_PI
    setupGpio();
#else
    qCInfo(lcEmission) << "Built without RASPBERRY_PI: no GPIO, LED/laser changes are only logged";
#endif

    if (auto *app = QCoreApplication::instance()) {
        connect(app, &QCoreApplication::aboutToQuit, this, [this] {
            switchEmissionOff("application about to quit");
        });
    } else {
        qCWarning(lcEmission) << "ParametersManager created before the application: no switch-off on quit";
    }
}

void ParametersManager::setupGpio() {
#ifdef RASPBERRY_PI
    // libgpiod throws (std::system_error and others) when the chip is missing, access is denied
    // or a line is busy. Keep running without hardware instead of terminating.
    try {
        m_request = gpiod::chip(CHIP_PATH).prepare_request().set_consumer("lumilaser")
        .add_line_settings({LASER_GPIO_LINE, LED_GPIO_LINE},
            gpiod::line_settings().set_direction(
                gpiod::line::direction::OUTPUT).set_output_value(gpiod::line::value::INACTIVE)).do_request();

        m_request->set_values({LED_GPIO_LINE, LASER_GPIO_LINE}, {gpiod::line::value::INACTIVE, gpiod::line::value::INACTIVE});
        qCInfo(lcEmission) << "GPIO lines" << LED_GPIO_LINE << "(LED) and" << LASER_GPIO_LINE
                           << "(laser) requested on" << CHIP_PATH.c_str() << "- LED+laser OFF";
    } catch (const std::exception &e) {
        m_request.reset();
        qCCritical(lcEmission) << "GPIO unavailable on" << CHIP_PATH.c_str()
                               << "- running without LED/laser hardware:" << e.what();
    }
#endif
}

ParametersManager::~ParametersManager() {
    switchEmissionOff("ParametersManager destroyed");
    qDeleteAll(_protocols);
}

QList<Protocol*> ParametersManager::predefinedProtocols() const {
    return _protocols;
}

void ParametersManager::setOperationIndex(int index) {
    _currentOperation = index;
    emit currentOperationNameChanged();
    resetParameters();
}

void ParametersManager::startOperation() {
    setEmission(true, "procedure started");
    emit operationStarted();
}

void ParametersManager::endOperation() {
    logOperation(_currentTime, false);
    setEmission(false, "procedure ended");
    emit operationEnded(_currentOperation);
}

void ParametersManager::stopOperation(int deliveredSeconds) {
    setEmission(false, "procedure stopped");
    logOperation(std::clamp(deliveredSeconds, 0, std::max(_currentTime, 0)), true);
    emit operationEnded(_currentOperation);
}

void ParametersManager::resetParameters() {
    if (_currentOperation != -1) {
        setCurrentTime(_protocols.at(_currentOperation)->recommendedTime());
        setCurrentPower(_protocols.at(_currentOperation)->recommendedPower());
        setCurrentDutyCycle(_protocols.at(_currentOperation)->recommendedDutyCycle());
        setCurrentFluence(_protocols.at(_currentOperation)->recommendedFluence());
    } else {
        setCurrentTime(45);
        setCurrentPower(5.25);
        setCurrentDutyCycle(39);
        setCurrentFluence(7.6);
    }
}

void ParametersManager::setLedPower(bool on)
{
    setEmission(on, on ? "setLedPower(true)" : "setLedPower(false)");
}

void ParametersManager::switchEmissionOff(const char *reason)
{
    setEmission(false, reason);
}

void ParametersManager::setProcedureActive(bool active)
{
    m_emissionAllowed = active;
    if (!active)
        switchEmissionOff("left the Procedure state");
}

// The only place that drives the LED and laser GPIO lines. In this demo both outputs are LEDs, so
// both lines are always switched together. If they are ever driven separately, every switch-off
// path must still switch off both.
// The lines are written on every call, also when the state does not change.
void ParametersManager::setEmission(bool on, const char *reason)
{
    if (on && !m_emissionActive) {
        if (!m_emissionAllowed) {
            qCWarning(lcEmission) << "LED+laser ON refused (not in a procedure, or already used):" << reason;
            return;
        }
        // One emission per procedure; the cutoff limits it to the set time.
        m_emissionAllowed = false;
        const int limitSeconds = _currentTime + EMISSION_CUTOFF_MARGIN_S;
        m_emissionCutoff.start(std::chrono::seconds(limitSeconds));
    } else if (!on) {
        m_emissionCutoff.stop();
    }

    const bool changed = m_emissionActive != on;
    m_emissionActive = on;

#ifdef RASPBERRY_PI
    const bool gpioAvailable = m_request.has_value();
#else
    const bool gpioAvailable = false;
#endif
    qCInfo(lcEmission).nospace() << "LED+laser " << (on ? "ON" : "OFF")
                                 << (changed ? "" : " (unchanged)") << ": " << reason
                                 << (gpioAvailable ? "" : " [no GPIO]");

#ifdef RASPBERRY_PI
    if (m_request) {
        const auto value = on ? gpiod::line::value::ACTIVE : gpiod::line::value::INACTIVE;
        try {
            m_request->set_values({LED_GPIO_LINE, LASER_GPIO_LINE}, {value, value});
        } catch (const std::exception &e) {
            qCCritical(lcEmission) << "Failed to drive the LED/laser GPIO lines"
                                   << (on ? "active:" : "inactive:") << e.what();
        }
    }
#endif

    if (changed)
        emit emissionActiveChanged();
}

bool ParametersManager::emissionActive() const
{
    return m_emissionActive;
}

QList<Protocol*> ParametersManager::initPredefinedProtocols() const {
    QList<Protocol *> list;

    // Function to get time: random unless we're on Raspberry Pi
    auto getTime = []() -> int {
#ifdef RASPBERRY_PI
        return 10;
#else
        return QRandomGenerator::global()->bounded(1, 300); // random time between 1 and 300
#endif
    };

    list.append(new Protocol("Pain Relief Pulse", "qrc:/icons/PainReliefPulse.png", getTime(), 1.2, 5, 3.3));
    list.append(new Protocol("Muscle Recovery Boost", "qrc:/icons/MuscleRecoveryBoost.png", getTime(), 1.0, 4, 3.0));
    list.append(new Protocol("Deep Tissue Revive", "qrc:/icons/DeepTissueRevive.png", getTime(), 1.5, 6, 3.6));
    list.append(new Protocol("Joint Care Therapy", "qrc:/icons/JointCareTherapy.png", getTime(), 1.1, 5, 3.2));
    list.append(new Protocol("Tension Release Mode", "qrc:/icons/TensionReleaseMode.png", getTime(), 1.2, 5, 3.5));
    list.append(new Protocol("Post-Surgery Heal", "qrc:/icons/PostSurgeryHeal.png", getTime(), 6.9, 6, 3.8));

    return list;
}

void ParametersManager::logOperation(int deliveredSeconds, bool stopped) const {

    auto* app = AppRepresentation::getInstance();
    app->historyManager->pushRecord(currentOperationName(), logCurrentDate(), deliveredSeconds, _currentPower, _currentDutyCycle, _currentFluence, stopped);
}

QString ParametersManager::logCurrentDate() const {
    return QDateTime::currentDateTime().toString("MM-dd-yyyy");
}

QString ParametersManager::currentOperationName() const
{
    return _currentOperation == -1 ? "Custom procedure" : _protocols.at(_currentOperation)->name();
}

int ParametersManager::currentTime() const
{
    return _currentTime;
}

void ParametersManager::setCurrentTime(int newCurrentTime)
{
    // Limited here, not only by the slider: the slider limits what it shows and writes nothing back
    // when that does not change, so the countdown and the history could use a longer time.
    newCurrentTime = std::clamp(newCurrentTime, 1, maxTime());
    if (_currentTime == newCurrentTime)
        return;
    _currentTime = newCurrentTime;
    emit currentTimeChanged();
}

double ParametersManager::currentPower() const
{
    return _currentPower;
}

void ParametersManager::setCurrentPower(double newCurrentPower)
{
    if (qFuzzyCompare(_currentPower, newCurrentPower))
        return;
    _currentPower = newCurrentPower;
    emit currentPowerChanged();
}

int ParametersManager::currentDutyCycle() const
{
    return _currentDutyCycle;
}

void ParametersManager::setCurrentDutyCycle(int newCurrentDutyCycle)
{
    if (_currentDutyCycle == newCurrentDutyCycle)
        return;
    _currentDutyCycle = newCurrentDutyCycle;
    emit currentDutyCycleChanged();
}

double ParametersManager::currentFluence() const
{
    return _currentFluence;
}

void ParametersManager::setCurrentFluence(double newCurrentFluence)
{
    if (qFuzzyCompare(_currentFluence, newCurrentFluence))
        return;
    _currentFluence = newCurrentFluence;
    emit currentFluenceChanged();
}

int ParametersManager::maxTime() const
{
#ifdef RASPBERRY_PI
    return 10;
#else
    return 300;
#endif
}

QString ParametersManager::operationMuscle() const
{
    return m_operationMuscle;
}

void ParametersManager::setOperationMuscle(const QString &newOperationMuscle)
{
    if (m_operationMuscle == newOperationMuscle)
        return;
    m_operationMuscle = newOperationMuscle;
    emit operationMuscleChanged();
}

QString ParametersManager::operationBodyPart() const
{
    return m_operationBodyPart;
}

void ParametersManager::setOperationBodyPart(const QString &newOperationBodyPart)
{
    if (m_operationBodyPart == newOperationBodyPart)
        return;
    m_operationBodyPart = newOperationBodyPart;
    emit operationBodyPartChanged();
}
