#pragma once

#include <QObject>
#include <QString>
#include <QTimer>

class SpeedProfileController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(double currentSpeed READ currentSpeed NOTIFY stateChanged)
    Q_PROPERTY(double permittedSpeed READ permittedSpeed NOTIFY stateChanged)
    Q_PROPERTY(double targetSpeed READ targetSpeed NOTIFY stateChanged)
    Q_PROPERTY(double releaseSpeed READ releaseSpeed NOTIFY stateChanged)
    Q_PROPERTY(double targetDistance READ targetDistance NOTIFY stateChanged)
    Q_PROPERTY(QString supervisionStatus READ supervisionStatus NOTIFY stateChanged)
    Q_PROPERTY(QString activeMode READ activeMode NOTIFY stateChanged)
    Q_PROPERTY(QString activeLevel READ activeLevel NOTIFY stateChanged)
    Q_PROPERTY(bool radioStatus READ radioStatus NOTIFY stateChanged)
    Q_PROPERTY(bool ackRequired READ ackRequired NOTIFY stateChanged)
    Q_PROPERTY(bool interventionActive READ interventionActive NOTIFY stateChanged)
    Q_PROPERTY(QString menuTitle READ menuTitle NOTIFY menuChanged)

public:
    explicit SpeedProfileController(QObject *parent = nullptr);

    double currentSpeed() const;
    double permittedSpeed() const;
    double targetSpeed() const;
    double releaseSpeed() const;
    double targetDistance() const;
    QString supervisionStatus() const;
    QString activeMode() const;
    QString activeLevel() const;
    bool radioStatus() const;
    bool ackRequired() const;
    bool interventionActive() const;
    QString menuTitle() const;

    Q_INVOKABLE void setCurrentSpeed(double speed);
    Q_INVOKABLE void acknowledge();
    Q_INVOKABLE void openMenu(const QString &title);
    Q_INVOKABLE void closeMenu();
    Q_INVOKABLE void cycleDemo();

signals:
    void stateChanged();
    void menuChanged();

private:
    void updateStatus();

    double m_currentSpeed = 42.0;
    double m_permittedSpeed = 120.0;
    double m_targetSpeed = 80.0;
    double m_releaseSpeed = 40.0;
    double m_targetDistance = 640.0;
    QString m_status = QStringLiteral("IndS");
    QString m_activeMode = QStringLiteral("FS");
    QString m_activeLevel = QStringLiteral("L2");
    bool m_radioStatus = true;
    bool m_ackRequired = false;
    QString m_menuTitle;
    QTimer m_demoTimer;
};
