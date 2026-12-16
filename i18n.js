.pragma library
// Teks layar DMI dalam empat bahasa (Rev14): en (English), de (Deutsch), id (Bahasa Indonesia), ja (日本語).
// Pilih lewat SE03 "Language" di jendela Settings; urutan pilihan en -> de -> id -> ja.
// Simbol ETCS (pictogram) tidak diterjemahkan karena sudah bebas bahasa. Teks log panel operator tetap Indonesia.
// Kunci yang tidak ada di bahasa terpilih jatuh ke en; bila tidak ada di en, kunci itu sendiri yang tampil.

var LANGS = ["en", "de", "id", "ja"];
var NAMES = { en: "English", de: "Deutsch", id: "Bahasa Indonesia", ja: "日本語" };

var S = {
    en: {
        mode: "Mode", adv: "ADV", km: "KM", planning: "PLANNING",
        settings: "Settings", luminance: "Luminance", volume: "Volume", language: "Language", level: "Level",
        yes: "Yes", close: "CLOSE", set: "SET",
        f1: "OVERRIDE", f2: "DIST INFO", f3: "SETTINGS", f4: "TUNNEL", f5: "TRACK\nFREE", f6: "GEO POS",
        f7: "ATO", f8: "SKIP STOP", f9: "ACK",
        dw_title: "Train data", dw_len: "Train length (m)", dw_vmax: "Vmax (km/h)", dw_weight: "Weight (t)",
        dw_cars: "Number of cars", dw_question: "Train data complete?", dw_yes: "YES",
        msg_tsr: "Temporary speed restriction 60 km/h", msg_panto: "Pantograph lowered ahead",
        ack_head: "Acknowledgement required", ack_btn: "Confirm", ack_mode: "Mode", ack_brake: "Release emergency brake",
        mode_FS: "Full Supervision", mode_OS: "On Sight", mode_SR: "Staff Responsible", mode_SH: "Shunting",
        mode_RV: "Reversing", mode_UN: "Unfitted", mode_NL: "Non-leading", mode_SB: "Stand By",
        mode_SN: "National System", mode_PT: "Post Trip", mode_TR: "Trip", mode_LS: "Limited Supervision",
        mode_SM: "Supervised Manoeuvre", mode_AD: "Automatic Driving", mode_SF: "System Failure"
    },
    de: {
        mode: "Modus", adv: "ADV", km: "km", planning: "PLANUNG",
        settings: "Einstellungen", luminance: "Helligkeit", volume: "Lautstärke", language: "Sprache", level: "Stufe",
        yes: "Ja", close: "SCHLIESSEN", set: "EINST.",
        f1: "OVERRIDE", f2: "Distanz", f3: "Einst.", f4: "Tunnel", f5: "TAF", f6: "Position",
        f7: "ATO", f8: "Halt aus.", f9: "Quitt.",
        dw_title: "Zugdaten", dw_len: "Zuglänge (m)", dw_vmax: "Vmax (km/h)", dw_weight: "Masse (t)",
        dw_cars: "Wagenanzahl", dw_question: "Zugdaten vollständig?", dw_yes: "JA",
        msg_tsr: "Geschwindigkeitsbeschränkung 60 km/h", msg_panto: "Stromabnehmer vorne gesenkt",
        ack_head: "Quittierung erforderlich", ack_btn: "Bestätigen", ack_mode: "Modus", ack_brake: "Notbremse lösen",
        mode_FS: "Volle Überwachung", mode_OS: "Sichtfahrt", mode_SR: "Verantwortung Personal", mode_SH: "Rangieren",
        mode_RV: "Rückwärtsfahrt", mode_UN: "Unausgerüstet", mode_NL: "Nicht führend", mode_SB: "Bereitschaft",
        mode_SN: "Nationales System", mode_PT: "Nach Fahrtende", mode_TR: "Auslösung", mode_LS: "Eingeschr. Überwachung",
        mode_SM: "Überwachtes Rangieren", mode_AD: "Automatikbetrieb", mode_SF: "Systemausfall"
    },
    id: {
        mode: "Mode", adv: "ADV", km: "KM", planning: "PERENCANAAN",
        settings: "Pengaturan", luminance: "Kecerahan", volume: "Volume", language: "Bahasa", level: "Level",
        yes: "Ya", close: "TUTUP", set: "SET",
        f1: "OVERRIDE", f2: "JARAK", f3: "PENGATUR", f4: "TEROWONGAN", f5: "TRACK FREE", f6: "POSISI",
        f7: "ATO", f8: "LEWATI", f9: "ACK",
        dw_title: "Data kereta", dw_len: "Panjang kereta (m)", dw_vmax: "Vmaks (km/h)", dw_weight: "Berat (t)",
        dw_cars: "Jumlah gerbong", dw_question: "Data kereta lengkap?", dw_yes: "YA",
        msg_tsr: "Batas kecepatan sementara 60 km/h", msg_panto: "Pantograph diturunkan di depan",
        ack_head: "Perlu konfirmasi", ack_btn: "Konfirmasi", ack_mode: "Mode", ack_brake: "Lepas rem darurat",
        mode_FS: "Supervisi Penuh", mode_OS: "Jalan Pandang", mode_SR: "Tanggung Jawab Petugas", mode_SH: "Manuver Langsir",
        mode_RV: "Mundur", mode_UN: "Tanpa ETCS", mode_NL: "Tidak Memimpin", mode_SB: "Siaga",
        mode_SN: "Sistem Nasional", mode_PT: "Pasca Perjalanan", mode_TR: "Trip", mode_LS: "Supervisi Terbatas",
        mode_SM: "Manuver Diawasi", mode_AD: "Mengemudi Otomatis", mode_SF: "Kegagalan Sistem"
    },
    ja: {
        mode: "モード", adv: "ADV", km: "km", planning: "計画",
        settings: "設定", luminance: "輝度", volume: "音量", language: "言語", level: "レベル",
        yes: "はい", close: "閉じる", set: "設定",
        f1: "上書き", f2: "距離", f3: "設定", f4: "トンネル", f5: "TAF", f6: "位置",
        f7: "ATO", f8: "停止省略", f9: "確認",
        dw_title: "列車データ", dw_len: "列車長 (m)", dw_vmax: "最高速度 (km/h)", dw_weight: "重量 (t)",
        dw_cars: "車両数", dw_question: "列車データは完全ですか?", dw_yes: "はい",
        msg_tsr: "臨時速度制限 60 km/h", msg_panto: "前方でパンタグラフ降下",
        ack_head: "確認が必要", ack_btn: "確認", ack_mode: "モード", ack_brake: "非常ブレーキを解除",
        mode_FS: "完全監視", mode_OS: "見通し運転", mode_SR: "乗務員責任", mode_SH: "入換",
        mode_RV: "後退", mode_UN: "非ETCS", mode_NL: "非先頭", mode_SB: "待機",
        mode_SN: "国内システム", mode_PT: "トリップ後", mode_TR: "トリップ", mode_LS: "限定監視",
        mode_SM: "監視付き操作", mode_AD: "自動運転", mode_SF: "システム故障"
    }
};

// Kembalikan teks untuk kunci. Bila kunci tidak ada di bahasa terpilih, pakai en; bila tidak ada juga, kunci itu sendiri.
function tr(lang, key) {
    var d = S[lang] || S.en;
    if (d[key] !== undefined) return d[key];
    if (S.en[key] !== undefined) return S.en[key];
    return key;
}

// Bahasa berikutnya dalam urutan en -> de -> id -> ja -> en.
function next(lang) {
    var i = LANGS.indexOf(lang);
    return LANGS[(i + 1) % LANGS.length];
}

function name(lang) {
    return NAMES[lang] || lang;
}
