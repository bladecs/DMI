#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>

#include "SpeedProfileController.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;

    SpeedProfileController dmiState;
    engine.rootContext()->setContextProperty(QStringLiteral("dmiState"), &dmiState);

    const QUrl url(QStringLiteral("qrc:/dmi/Main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [url](QObject *obj, const QUrl &objUrl) {
        if (!obj && url == objUrl)
            QCoreApplication::exit(-1);
    }, Qt::QueuedConnection);
    engine.load(url);

    return app.exec();
}
