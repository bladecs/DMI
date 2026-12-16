#include "AssetScanner.h"
#include <QDirIterator>
#include <QFileInfo>

AssetScanner::AssetScanner(QObject *parent)
    : QObject(parent)
{
    m_symbolCategories = {
        "ATO",
        "Driver Request",
        "Level",
        "Level Crossing",
        "Limited Supervision",
        "Mode",
        "Navigation",
        "Planning",
        "Setting",
        "Status",
        "Supervised Manoeuvre",
        "Track Conditions"
    };
    rescan();
}

void AssetScanner::rescan()
{
    m_symbolsByCategory.clear();
    m_audioFiles.clear();
    m_totalSymbolCount = 0;
    m_totalAudioCount = 0;

    const QStringList imageExts = {"png", "svg", "jpg", "jpeg", "bmp"};
    const QStringList audioExts = {"wav", "mp3", "ogg"};

    for (const QString &category : m_symbolCategories) {
        QVariantList items;
        const QString qrcDir = QStringLiteral(":/qt/qml/dmi/assets/symbols/%1").arg(category);
        QDirIterator it(qrcDir, QDir::Files, QDirIterator::Subdirectories);
        while (it.hasNext()) {
            it.next();
            QFileInfo info = it.fileInfo();
            if (imageExts.contains(info.suffix().toLower())) {
                QVariantMap entry;
                entry["name"] = info.fileName();
                entry["baseName"] = info.completeBaseName();
                entry["category"] = category;
                entry["url"] = QStringLiteral("qrc") + info.filePath();
                items.append(entry);
                m_totalSymbolCount++;
            }
        }
        m_symbolsByCategory[category] = items;
    }

    const QString audioQrcDir = QStringLiteral(":/qt/qml/dmi/assets/sounds");
    QDirIterator audioIt(audioQrcDir, QDir::Files, QDirIterator::Subdirectories);
    while (audioIt.hasNext()) {
        audioIt.next();
        QFileInfo info = audioIt.fileInfo();
        if (audioExts.contains(info.suffix().toLower())) {
            m_audioFiles.append(QStringLiteral("qrc") + info.filePath());
            m_totalAudioCount++;
        }
    }

    emit assetsChanged();
}

QString AssetScanner::findSymbolUrl(const QString &category, const QString &keyword) const
{
    const QVariantList items = m_symbolsByCategory.value(category).toList();
    if (items.isEmpty())
        return QString();

    if (keyword.isEmpty())
        return items.first().toMap().value("url").toString();

    for (const QVariant &v : items) {
        QVariantMap map = v.toMap();
        if (map.value("name").toString().contains(keyword, Qt::CaseInsensitive)) {
            return map.value("url").toString();
        }
    }
    return items.first().toMap().value("url").toString();
}

QString AssetScanner::findAudioUrl(const QString &fileName) const
{
    for (const QString &url : m_audioFiles) {
        if (url.endsWith("/" + fileName, Qt::CaseInsensitive)) {
            return url;
        }
    }
    return QStringLiteral("qrc:/qt/qml/dmi/assets/sounds/%1").arg(fileName);
}
