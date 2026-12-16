#pragma once

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QTimer>

// Antarmuka OBU (pengganti RailDriver). Hubungan ke PLC HIMatrix F30 (OBU ETCS) lewat OPC UA.
// STATUS: hanya simulasi protokol. Tipe data dan NodeId dari proyek HIMatrix belum tersedia,
// jadi nilai dihitung di sini dan daftar node ada di obu_nodes.json (placeholder, tipe "TBD").
// Saat node sudah ada, bagian simulasi diganti dengan QOpcUaClient (modul Qt OpcUa).
class ObuLink : public QObject
{
    Q_OBJECT

    // Status koneksi
    Q_PROPERTY(bool connected READ connected NOTIFY connectionChanged)
    Q_PROPERTY(QString deviceStatus READ deviceStatus NOTIFY connectionChanged)
    Q_PROPERTY(QString ledStatus READ ledStatus NOTIFY connectionChanged)
    Q_PROPERTY(QVariantList rawBytes READ rawBytes NOTIFY rawDataUpdated)
    Q_PROPERTY(int packetCount READ packetCount NOTIFY rawDataUpdated)

    // Masukan pengemudi (disimulasikan dari panel; nanti dari OBU)
    Q_PROPERTY(int reverser READ reverser WRITE setReverser NOTIFY controlsChanged)
    Q_PROPERTY(double throttle READ throttle WRITE setThrottle NOTIFY controlsChanged)
    Q_PROPERTY(double dynamicBrake READ dynamicBrake WRITE setDynamicBrake NOTIFY controlsChanged)
    Q_PROPERTY(double autoBrake READ autoBrake WRITE setAutoBrake NOTIFY controlsChanged)
    Q_PROPERTY(double indBrake READ indBrake WRITE setIndBrake NOTIFY controlsChanged)
    Q_PROPERTY(bool bailOff READ bailOff NOTIFY controlsChanged)
    Q_PROPERTY(int wiperState READ wiperState NOTIFY controlsChanged)
    Q_PROPERTY(int headlightState READ headlightState NOTIFY controlsChanged)
    Q_PROPERTY(bool emergencyBrake READ emergencyBrake WRITE setEmergencyBrake NOTIFY controlsChanged)
    Q_PROPERTY(bool pantographUp READ pantographUp WRITE setPantographUp NOTIFY controlsChanged)
    Q_PROPERTY(bool bellActive READ bellActive NOTIFY controlsChanged)
    Q_PROPERTY(QString tractionBlockReason READ tractionBlockReason NOTIFY controlsChanged)
    Q_PROPERTY(double emergencyThreshold READ emergencyThreshold WRITE setEmergencyThreshold NOTIFY controlsChanged)
    Q_PROPERTY(int lastPressedButton READ lastPressedButton NOTIFY buttonPressed)

    // Telemetri (dari OBU; sementara disimulasikan)
    Q_PROPERTY(double actualSpeed READ actualSpeed WRITE setActualSpeed NOTIFY telemetryChanged)   // km/h
    Q_PROPERTY(double permittedSpeed READ permittedSpeed WRITE setPermittedSpeed NOTIFY telemetryChanged)
    Q_PROPERTY(double targetSpeed READ targetSpeed WRITE setTargetSpeed NOTIFY telemetryChanged)
    Q_PROPERTY(double targetDistance READ targetDistance WRITE setTargetDistance NOTIFY telemetryChanged)
    Q_PROPERTY(bool etcsIntervention READ etcsIntervention NOTIFY telemetryChanged)

public:
    explicit ObuLink(QObject *parent = nullptr);

    bool connected() const { return m_connected; }
    QString deviceStatus() const { return m_deviceStatus; }
    QString ledStatus() const { return m_ledStatus; }
    QVariantList rawBytes() const { return m_rawBytes; }
    int packetCount() const { return m_packetCount; }

    int reverser() const { return m_reverser; }
    double throttle() const { return m_throttle; }
    double dynamicBrake() const { return m_dynamicBrake; }
    double autoBrake() const { return m_autoBrake; }
    double indBrake() const { return m_indBrake; }
    bool bailOff() const { return m_indBrake > 0.95; }
    int wiperState() const { return m_wiperState; }
    int headlightState() const { return m_headlightState; }
    bool emergencyBrake() const { return m_emergencyBrake; }
    bool pantographUp() const { return m_pantographUp; }
    bool bellActive() const { return m_bellActive; }
    QString tractionBlockReason() const { return m_tractionBlockReason; }
    double emergencyThreshold() const { return m_emergencyThreshold; }
    int lastPressedButton() const { return m_lastPressedButton; }

    double actualSpeed() const { return m_actualSpeed; }
    double permittedSpeed() const { return m_permittedSpeed; }
    double targetSpeed() const { return m_targetSpeed; }
    double targetDistance() const { return m_targetDistance; }
    bool etcsIntervention() const { return m_permittedSpeed > 0 && m_actualSpeed > m_permittedSpeed; }

    void setReverser(int v);
    void setThrottle(double v);
    void setDynamicBrake(double v);
    void setAutoBrake(double v);
    void setIndBrake(double v);
    void setEmergencyBrake(bool v);
    void setPantographUp(bool v);
    void setEmergencyThreshold(double v);
    void setActualSpeed(double v);
    void setPermittedSpeed(double v);
    void setTargetSpeed(double v);
    void setTargetDistance(double v);

    Q_INVOKABLE void reconnectDevice();   // simulasi: sambung ulang sesi OPC UA
    Q_INVOKABLE void resetEmergency();    // lepas rem darurat (latch)
    Q_INVOKABLE void acknowledgeAlerter();
    Q_INVOKABLE int nodeCount() const { return m_nodeCount; }

signals:
    void connectionChanged();
    void controlsChanged();
    void telemetryChanged();
    void rawDataUpdated();
    void buttonPressed(int buttonNumber, const QString &actionName);

private slots:
    void step();   // satu langkah simulasi (100 ms)

private:
    void loadNodeMap();
    void updateTractionReason();
    void buildPlaceholderFrame();

    bool m_connected = true;
    QString m_deviceStatus = QStringLiteral("SIMULASI OPC UA (belum terhubung ke HIMatrix F30)");
    QString m_ledStatus = QStringLiteral("-");
    QVariantList m_rawBytes;
    int m_packetCount = 0;
    int m_nodeCount = 0;

    int m_reverser = 0;
    double m_throttle = 0.0;
    double m_dynamicBrake = 0.0;
    double m_autoBrake = 0.0;
    double m_indBrake = 0.0;
    int m_wiperState = 0;
    int m_headlightState = 0;
    bool m_emergencyBrake = false;
    bool m_emergencyLatch = false;
    bool m_pantographUp = true;
    bool m_bellActive = false;
    QString m_tractionBlockReason = QStringLiteral("N");
    double m_emergencyThreshold = 0.94;
    int m_lastPressedButton = 0;

    double m_actualSpeed = 0.0;
    double m_permittedSpeed = 0.0;
    double m_targetSpeed = 0.0;
    double m_targetDistance = 0.0;

    QTimer m_timer;
};
