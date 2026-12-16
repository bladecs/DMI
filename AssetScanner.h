#ifndef ASSETSCANNER_H
#define ASSETSCANNER_H

#include <QObject>
#include <QStringList>
#include <QVariantMap>

class AssetScanner : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantMap symbolsByCategory READ symbolsByCategory NOTIFY assetsChanged)
    Q_PROPERTY(QStringList symbolCategories READ symbolCategories NOTIFY assetsChanged)
    Q_PROPERTY(QStringList audioFiles READ audioFiles NOTIFY assetsChanged)
    Q_PROPERTY(int totalSymbolCount READ totalSymbolCount NOTIFY assetsChanged)
    Q_PROPERTY(int totalAudioCount READ totalAudioCount NOTIFY assetsChanged)

public:
    explicit AssetScanner(QObject *parent = nullptr);

    Q_INVOKABLE void rescan();
    Q_INVOKABLE QString findSymbolUrl(const QString &category, const QString &keyword) const;
    Q_INVOKABLE QString findAudioUrl(const QString &fileName) const;

    QVariantMap symbolsByCategory() const { return m_symbolsByCategory; }
    QStringList symbolCategories() const { return m_symbolCategories; }
    QStringList audioFiles() const { return m_audioFiles; }
    int totalSymbolCount() const { return m_totalSymbolCount; }
    int totalAudioCount() const { return m_totalAudioCount; }

signals:
    void assetsChanged();

private:
    QVariantMap m_symbolsByCategory;
    QStringList m_symbolCategories;
    QStringList m_audioFiles;
    int m_totalSymbolCount = 0;
    int m_totalAudioCount = 0;
};

#endif // ASSETSCANNER_H
