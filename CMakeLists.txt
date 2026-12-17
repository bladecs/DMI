cmake_minimum_required(VERSION 3.16)

project(DMI VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.4 REQUIRED COMPONENTS Quick Multimedia)

qt_standard_project_setup()

qt_add_executable(appdmi
    main.cpp
    SpeedProfileController.h
    SpeedProfileController.cpp
)

qt_add_qml_module(appdmi
    URI dmi
    VERSION 1.0
    QML_FILES
        Main.qml
        DmiScreen.qml
        GridCell.qml
        PlanningView.qml
        ControlDemo.qml
        gauge.js
        qml/components/AreaA_TargetDistance.qml
        qml/components/AreaB_Speedometer.qml
        qml/components/AreaD_Planning.qml
        qml/components/AreaE_Messages.qml
        qml/components/AreaF_SoftKeys.qml
        qml/managers/AssetRegistry.qml
        qml/managers/DmiStateModel.qml
)

set_target_properties(appdmi PROPERTIES
    MACOSX_BUNDLE_GUI_IDENTIFIER org.erra.dmi
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appdmi PRIVATE Qt6::Quick Qt6::Multimedia)

file(GLOB_RECURSE DMI_SYMBOLS CONFIGURE_DEPENDS
    assets/symbols/*.bmp
)

qt_add_resources(appdmi "dmi_assets"
    PREFIX "/assets"
    BASE "assets"
    FILES
        assets/sounds/S_info.wav
        assets/sounds/S1_toofast.wav
        assets/sounds/S2_warning.wav
        assets/sounds/click.wav
        ${DMI_SYMBOLS}
)

include(GNUInstallDirs)
install(TARGETS appdmi
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
