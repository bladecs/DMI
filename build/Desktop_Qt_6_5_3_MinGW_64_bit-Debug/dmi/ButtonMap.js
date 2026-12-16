.pragma library
// Pemetaan tombol OBU (1-28 = tombol program, sesuai OBU manual 2025 halaman 4)
// ke fungsi DMI ERTMS/ETCS. Tombol 1-9 = tombol fisik area F (F1..F9) pada layar DMI.
// Ubah pemetaan di sini; DMI dan panel OBU membacanya.

var PROGRAMMABLE = {
    1:  { label: "OVERRIDE",   action: "override",    symbol: "MO03" },
    2:  { label: "DIST INFO",  action: "toggleDist",  symbol: "DR01" },
    3:  { label: "SETTINGS",   action: "settings",    symbol: "SE04" },
    4:  { label: "TUNNEL",     action: "tunnel",      symbol: "DR05" },
    5:  { label: "TRACK FREE", action: "trackFree",   symbol: "" },   // DR02 (75x46) hanya di kotak pertanyaan
    6:  { label: "GEO POS",    action: "geo",         symbol: "DR03" },
    7:  { label: "ATO",        action: "atoEngage",   symbol: "ATO01" },
    8:  { label: "SKIP STOP",  action: "atoSkip",     symbol: "ATO17" },
    9:  { label: "ACK",        action: "ack",         symbol: "DR04" },
    10: { label: "CLOSE",      action: "close",       symbol: "NA11" },
    11: { label: "ENTER",      action: "enter",       symbol: "NA20" },
    12: { label: "PREVIOUS",   action: "prev",        symbol: "NA18" },
    13: { label: "NEXT",       action: "next",        symbol: "NA17" },
    14: { label: "MORE",       action: "more",        symbol: "NA23" },
    15: { label: "SCROLL UP",  action: "scrollUp",    symbol: "NA13" },
    16: { label: "SCROLL DN",  action: "scrollDn",    symbol: "NA14" },
    17: { label: "SCALE +",    action: "scaleUp",     symbol: "NA03" },
    18: { label: "SCALE -",    action: "scaleDn",     symbol: "NA04" },
    19: { label: "DELETE",     action: "delete",      symbol: "NA21" },
    20: { label: "MODE NEXT",  action: "modeCycle",   symbol: "MO01" },
    21: { label: "LEVEL NEXT", action: "levelCycle",  symbol: "LE04" },
    22: { label: "RADIO",      action: "radio",       symbol: "ST03" },
    23: { label: "ADHESION",   action: "adhesion",    symbol: "ST02" },
    24: { label: "NEXT BLOCK", action: "nextBlock",   symbol: "" },
    25: { label: "CLR ORDERS", action: "clearOrders", symbol: "" },
    26: { label: "TEXT MSG",   action: "textMsg",     symbol: "" },
    27: { label: "RESET",      action: "reset",       symbol: "" },
    28: { label: "-",          action: "",            symbol: "" }
};

// Tombol non-program (29-44): fungsi tetap sesuai manual OBU
var FIXED = {
    29: "Zoom / rocker: skala perencanaan (NA03/NA04)",
    30: "Pan 4-arah: gulir daftar (NA13/NA14), bukan rem darurat",
    31: "LED speedometer: kecepatan dikirim ke layar 7-segmen",
    32: "Gear shift (A/B): ganti skala speed dial 180 / 250 / 400 km/h",
    33: "E-brake: rem darurat (ST01); tekan lagi untuk lepas bila berhenti",
    34: "Alerter: acknowledge (Ack) pesan / intervensi",
    35: "Sander: aktif/nonaktif pasir (indikator)",
    36: "Pantograph: naik/turun (TC01 bila turun)",
    37: "Bell: bel (TC35 Sound horn)",
    38: "Horn / whistle: klakson (TC35) saat ditahan",
    39: "Reverser: FWD - N - REV",
    40: "Combined throttle & dynamic brake (gate di tengah)",
    41: "Automatic brake (detent sebelum e-brake)",
    42: "Independent brake (geser kanan = bail-off)",
    43: "Rotary wiper: kecerahan layar SE01 (0-2)",
    44: "Rotary headlight: volume SE02 (0-2)"
};

// Pintasan keyboard -> nomor tombol Obu. Dipakai saat MacroWorks (Software Mode)
// mengirim keystroke, atau sebagai pengganti bila perangkat tidak mengirim laporan vendor.
// Atur di MacroWorks: tombol program N -> tombol keyboard yang sama dengan daftar ini.
var KEYS = [];
for (var i = 0; i < 12; ++i) KEYS.push({ seq: "F" + (13 + i), btn: 1 + i });        // F13..F24 -> #1..#12
for (var j = 0; j < 12; ++j) KEYS.push({ seq: "Ctrl+F" + (1 + j), btn: 13 + j });   // Ctrl+F1..F12 -> #13..#24
for (var k = 0; k < 4; ++k) KEYS.push({ seq: "Shift+F" + (1 + k), btn: 25 + k });   // Shift+F1..F4 -> #25..#28
KEYS.push({ seq: "Shift+F5", btn: 34 });                                             // Alerter ACK

function actionOf(n) {
    let e = PROGRAMMABLE[n];
    return e ? e.action : "";
}

function labelOf(n) {
    let e = PROGRAMMABLE[n];
    return e ? e.label : "";
}
