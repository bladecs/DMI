#include "ObuLink.h"

#include <QCoreApplication>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <algorithm>
#include <cmath>

namespace {
constexpr int kTickMs = 100;          // periode simulasi (100 ms)
constexpr double kDt = kTickMs / 1000.0;
constexpr double kMaxSpeed = 400.0;   // km/h, sesuai skala dial
}

ObuLink::ObuLink(QObject *parent) : QObject(parent)
{
    loadNodeMap();
    connect(&m_timer, &QTimer::timeout, this, &ObuLink::step);
    m_timer.start(kTickMs);
}

// Daftar node OPC UA (placeholder). File dicari di folder aplikasi: obu_nodes.json.
// Tipe data dan NodeId dikosongkan ("TBD") sampai proyek HIMatrix diberikan.
void ObuLink::loadNodeMap()
{
    QFile f(QCoreApplication::applicationDirPath() + QStringLiteral("/obu_nodes.json"));
    if (!f.open(QIODevice::ReadOnly)) {
        m_deviceStatus = QStringLiteral("SIMULASI OPC UA: obu_nodes.json tidak ditemukan");
        return;
    }
    const QJsonObject root = QJsonDocument::fromJson(f.readAll()).object();
    m_nodeCount = root.value(QStringLiteral("nodes")).toArray().size();
    m_deviceStatus = QStringLiteral("SIMULASI OPC UA (%1 node placeholder)").arg(m_nodeCount);
}

// ---------------- Masukan pengemudi ----------------
void ObuLink::setReverser(int v) { if (m_reverser != v) { m_reverser = v; emit controlsChanged(); } }
void ObuLink::setThrottle(double v) { m_throttle = std::clamp(v, 0.0, 1.0); emit controlsChanged(); }
void ObuLink::setDynamicBrake(double v) { m_dynamicBrake = std::clamp(v, 0.0, 1.0); emit controlsChanged(); }
void ObuLink::setAutoBrake(double v) { m_autoBrake = std::clamp(v, 0.0, 1.0); emit controlsChanged(); }
void ObuLink::setIndBrake(double v) { m_indBrake = std::clamp(v, 0.0, 1.0); emit controlsChanged(); }
void ObuLink::setPantographUp(bool v) { m_pantographUp = v; emit controlsChanged(); }
void ObuLink::setEmergencyThreshold(double v) { m_emergencyThreshold = std::clamp(v, 0.5, 1.0); emit controlsChanged(); }

void ObuLink::setEmergencyBrake(bool v)
{
    // Rem darurat dikunci (latch) sampai dilepas lewat resetEmergency()
    if (v) m_emergencyLatch = true;
    m_emergencyBrake = m_emergencyLatch;
    emit controlsChanged();
}

// ---------------- Telemetri (simulasi; nanti dari OBU) ----------------
void ObuLink::setActualSpeed(double v) { m_actualSpeed = std::clamp(v, 0.0, kMaxSpeed); emit telemetryChanged(); }
void ObuLink::setPermittedSpeed(double v) { m_permittedSpeed = v; emit telemetryChanged(); }
void ObuLink::setTargetSpeed(double v) { m_targetSpeed = v; emit telemetryChanged(); }
void ObuLink::setTargetDistance(double v) { m_targetDistance = v; emit telemetryChanged(); }

void ObuLink::reconnectDevice()
{
    m_connected = true;
    m_deviceStatus = QStringLiteral("SIMULASI OPC UA: sesi disambung ulang");
    emit connectionChanged();
}

void ObuLink::resetEmergency()
{
    m_emergencyLatch = false;
    m_emergencyBrake = false;
    emit controlsChanged();
}

void ObuLink::acknowledgeAlerter()
{
    m_lastPressedButton = 0;
    emit buttonPressed(0, QStringLiteral("ALERTER_ACK"));
}

// ---------------- Simulasi satu langkah (100 ms) ----------------
void ObuLink::step()
{
    // Gaya sederhana: traksi naik, rem menurunkan kecepatan (km/h per detik)
    double accel = 0.0;
    if (m_reverser != 0 && !m_emergencyBrake && m_pantographUp)
        accel += 6.0 * m_throttle;
    accel -= 8.0 * m_dynamicBrake + 10.0 * m_autoBrake + 12.0 * m_indBrake;
    if (m_emergencyBrake) accel -= 30.0;
    if (m_actualSpeed <= 0.0 && accel < 0.0) accel = 0.0;

    double v = std::clamp(m_actualSpeed + accel * kDt, 0.0, kMaxSpeed);
    m_actualSpeed = v;

    if (m_targetDistance > 0.0)
        m_targetDistance = std::max(0.0, m_targetDistance - (v / 3.6) * kDt);

    // Rem darurat otomatis bila rem otomatis melewati ambang (tanpa latch)
    if (m_autoBrake > m_emergencyThreshold) m_emergencyLatch = true;
    m_emergencyBrake = m_emergencyLatch;

    m_bellActive = false;
    updateTractionReason();
    buildPlaceholderFrame();
    emit telemetryChanged();
    emit controlsChanged();
}

void ObuLink::updateTractionReason()
{
    if (m_emergencyBrake) m_tractionBlockReason = QStringLiteral("E-BRAKE");
    else if (!m_pantographUp) m_tractionBlockReason = QStringLiteral("PANTOGRAF TURUN");
    else if (m_reverser == 0) m_tractionBlockReason = QStringLiteral("REVERSER N");
    else m_tractionBlockReason = QStringLiteral("SIAP JALAN");
}

// Bingkai byte placeholder untuk tampilan diagnostik. Format sebenarnya (Subset-026 atau
// variabel OPC UA) belum ditentukan; byte ini hanya menunjukkan bahwa data mengalir.
void ObuLink::buildPlaceholderFrame()
{
    ++m_packetCount;
    auto clampByte = [](double x) { return int(std::clamp(std::round(x), 0.0, 255.0)); };
    QVariantList b;
    b << (m_packetCount & 0xFF)
      << clampByte(m_actualSpeed / 2.0)
      << clampByte(m_permittedSpeed / 2.0)
      << clampByte(m_targetSpeed / 2.0)
      << clampByte(m_targetDistance / 16.0)
      << (m_reverser + 1)
      << clampByte(m_throttle * 255.0)
      << clampByte(m_dynamicBrake * 255.0)
      << clampByte(m_autoBrake * 255.0)
      << clampByte(m_indBrake * 255.0)
      << (m_emergencyBrake ? 1 : 0)
      << (m_pantographUp ? 1 : 0);
    m_rawBytes = b;
    emit rawDataUpdated();
}
