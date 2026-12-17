#include <QtQml/qqmlprivate.h>
#include <QtCore/qdir.h>
#include <QtCore/qurl.h>
#include <QtCore/qhash.h>
#include <QtCore/qstring.h>

namespace QmlCacheGeneratedCode {
namespace _dmi_Main_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _dmi_DmiScreen_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _dmi_GridCell_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _dmi_PlanningView_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _dmi_ControlDemo_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _dmi_gauge_js { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _dmi_qml_components_AreaA_TargetDistance_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _dmi_qml_components_AreaB_Speedometer_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _dmi_qml_components_AreaD_Planning_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _dmi_qml_components_AreaE_Messages_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _dmi_qml_components_AreaF_SoftKeys_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _dmi_qml_managers_AssetRegistry_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _dmi_qml_managers_DmiStateModel_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::TypedFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}

}
namespace {
struct Registry {
    Registry();
    ~Registry();
    QHash<QString, const QQmlPrivate::CachedQmlUnit*> resourcePathToCachedUnit;
    static const QQmlPrivate::CachedQmlUnit *lookupCachedUnit(const QUrl &url);
};

Q_GLOBAL_STATIC(Registry, unitRegistry)


Registry::Registry() {
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/Main.qml"), &QmlCacheGeneratedCode::_dmi_Main_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/DmiScreen.qml"), &QmlCacheGeneratedCode::_dmi_DmiScreen_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/GridCell.qml"), &QmlCacheGeneratedCode::_dmi_GridCell_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/PlanningView.qml"), &QmlCacheGeneratedCode::_dmi_PlanningView_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/ControlDemo.qml"), &QmlCacheGeneratedCode::_dmi_ControlDemo_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/gauge.js"), &QmlCacheGeneratedCode::_dmi_gauge_js::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/qml/components/AreaA_TargetDistance.qml"), &QmlCacheGeneratedCode::_dmi_qml_components_AreaA_TargetDistance_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/qml/components/AreaB_Speedometer.qml"), &QmlCacheGeneratedCode::_dmi_qml_components_AreaB_Speedometer_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/qml/components/AreaD_Planning.qml"), &QmlCacheGeneratedCode::_dmi_qml_components_AreaD_Planning_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/qml/components/AreaE_Messages.qml"), &QmlCacheGeneratedCode::_dmi_qml_components_AreaE_Messages_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/qml/components/AreaF_SoftKeys.qml"), &QmlCacheGeneratedCode::_dmi_qml_components_AreaF_SoftKeys_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/qml/managers/AssetRegistry.qml"), &QmlCacheGeneratedCode::_dmi_qml_managers_AssetRegistry_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/dmi/qml/managers/DmiStateModel.qml"), &QmlCacheGeneratedCode::_dmi_qml_managers_DmiStateModel_qml::unit);
    QQmlPrivate::RegisterQmlUnitCacheHook registration;
    registration.structVersion = 0;
    registration.lookupCachedQmlUnit = &lookupCachedUnit;
    QQmlPrivate::qmlregister(QQmlPrivate::QmlUnitCacheHookRegistration, &registration);
}

Registry::~Registry() {
    QQmlPrivate::qmlunregister(QQmlPrivate::QmlUnitCacheHookRegistration, quintptr(&lookupCachedUnit));
}

const QQmlPrivate::CachedQmlUnit *Registry::lookupCachedUnit(const QUrl &url) {
    if (url.scheme() != QLatin1String("qrc"))
        return nullptr;
    QString resourcePath = QDir::cleanPath(url.path());
    if (resourcePath.isEmpty())
        return nullptr;
    if (!resourcePath.startsWith(QLatin1Char('/')))
        resourcePath.prepend(QLatin1Char('/'));
    return unitRegistry()->resourcePathToCachedUnit.value(resourcePath, nullptr);
}
}
int QT_MANGLE_NAMESPACE(qInitResources_qmlcache_appdmi)() {
    ::unitRegistry();
    return 1;
}
Q_CONSTRUCTOR_FUNCTION(QT_MANGLE_NAMESPACE(qInitResources_qmlcache_appdmi))
int QT_MANGLE_NAMESPACE(qCleanupResources_qmlcache_appdmi)() {
    return 1;
}
