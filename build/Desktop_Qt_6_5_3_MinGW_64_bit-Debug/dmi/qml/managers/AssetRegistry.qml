pragma Singleton
import QtQuick

QtObject {
    readonly property string assetsRoot: "qrc:/assets/symbols/"

    function mode(code) {
        var modes = ({
            "FS": "Mode/MO_11.bmp",
            "OS": "Mode/MO_03.bmp",
            "SR": "Mode/MO_14.bmp",
            "SH": "Mode/MO_02.bmp",
            "SB": "Mode/MO_03.bmp",
            "TR": "Mode/MO_18.bmp",
            "PT": "Mode/MO_19.bmp"
        })
        return assetsRoot + (modes[code] || "Mode/MO_11.bmp")
    }
    function level(code) {
        var levels = ({
            "L0": "Level/LE_01.bmp",
            "LNTC": "Level/LE_02.bmp",
            "L1": "Level/LE_03.bmp",
            "L2": "Level/LE_04.bmp",
            "L3": "Level/LE_12.bmp"
        })
        return assetsRoot + (levels[code] || "Level/LE_04.bmp")
    }
    function status(code) {
        var statuses = ({
            "RADIO": "Status/ST_02.bmp",
            "BRAKE": "Status/ST_01.bmp",
            "ACK": "Status/ST_05.bmp",
            "SETTINGS": "Setting/SE_04.bmp"
        })
        return assetsRoot + (statuses[code] || "Status/ST_01.bmp")
    }
    function planning(code) {
        return assetsRoot + "PL_" + code + ".svg"
    }
}
