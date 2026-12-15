#include "SpeedProfileController.h"

#include <algorithm>

SpeedProfileController::SpeedProfileController(QObject *parent)
    : QObject(parent)
{
    connect(&m_demoTimer, &QTimer::timeout, this, [this]() {
        m_targetDistance = std::max(0.0, m_targetDistance - 8.0);
        if (m_targetDistance == 0.0)
            m_targetDistance = 1000.0;
        if (m_ackRequired)
            m_ackRequired = false;
        emit stateChanged();
    });
    m_demoTimer.start(1000);
}

double SpeedProfileController::currentSpeed() const { return m_currentSpeed; }
double SpeedProfileController::permittedSpeed() const { return m_permittedSpeed; }
double SpeedProfileController::targetSpeed() const { return m_targetSpeed; }
double SpeedProfileController::releaseSpeed() const { return m_releaseSpeed; }
double SpeedProfileController::targetDistance() const { return m_targetDistance; }
QString SpeedProfileController::supervisionStatus() const { return m_status; }
QString SpeedProfileController::activeMode() const { return m_activeMode; }
QString SpeedProfileController::activeLevel() const { return m_activeLevel; }
bool SpeedProfileController::radioStatus() const { return m_radioStatus; }
bool SpeedProfileController::ackRequired() const { return m_ackRequired; }
bool SpeedProfileController::interventionActive() const { return m_status == QStringLiteral("IntS"); }
QString SpeedProfileController::menuTitle() const { return m_menuTitle; }

void SpeedProfileController::setCurrentSpeed(double speed)
{
    m_currentSpeed = std::clamp(speed, 0.0, 400.0);
    updateStatus();
}

void SpeedProfileController::updateStatus()
{
    if (m_currentSpeed > m_permittedSpeed + 30.0)
    {
        m_status = QStringLiteral("IntS");
        m_ackRequired = true;
    }
    else if (m_currentSpeed > m_permittedSpeed + 10.0)
        m_status = QStringLiteral("WaS");
    else if (m_currentSpeed > m_permittedSpeed)
        m_status = QStringLiteral("OvS");
    else if (m_currentSpeed > m_targetSpeed)
        m_status = QStringLiteral("IndS");
    else
        m_status = QStringLiteral("NoS");

    emit stateChanged();
}

void SpeedProfileController::acknowledge()
{
    m_ackRequired = false;
    if (m_status == QStringLiteral("IntS") && m_currentSpeed <= m_permittedSpeed)
        m_status = QStringLiteral("NoS");
    emit stateChanged();
}

void SpeedProfileController::openMenu(const QString &title)
{
    m_menuTitle = title;
    emit menuChanged();
}

void SpeedProfileController::closeMenu()
{
    m_menuTitle.clear();
    emit menuChanged();
}

void SpeedProfileController::cycleDemo()
{
    static const double speeds[] = {80.0, 125.0, 135.0, 155.0, 90.0};
    static int index = 0;
    index = (index + 1) % 5;
    setCurrentSpeed(speeds[index]);
}
