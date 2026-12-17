import QtQuick

// Section D planning view — Design §1.4.12, ERA §8.3
// Size: 244×269 (inner content area, clipped by parent)
// All coordinates are relative to this item's top-left.
Canvas {
    id: root

    property int planRange: 4000
    property string mode: "FS"

    // ── Sample planning data (replaced by EVC state later) ──────────
    property var mrsp: [
        {d:800,  v:120},
        {d:1200, v:80},
        {d:2000, v:140},
        {d:3000, v:0}
    ]
    property real ceiling: 160    // km/h at front of train
    property real eoa: 3000       // m
    property real indicationMarker: 900  // m, -1 = none
    property int  mrdtIndex: 1    // which mrsp entry is MRDT (terkait indication marker)

    property var gradients: [
        {start:0,    length:500,  grade:5},
        {start:500,  length:900,  grade:-12},
        {start:1400, length:1000, grade:0},
        {start:2400, length:600,  grade:3}
    ]

    property var orders: [
        {d:300,  col:0},
        {d:450,  col:1},
        {d:1000, col:2},
        {d:1500, col:0},
        {d:1700, col:1},
        {d:2500, col:2},
        {d:2900, col:0}
    ]

    // ── Colors ───────────────────────────────────────────────────────
    readonly property string cGrey:     "#c3c3c3"
    readonly property string cMGrey:    "#969696"
    readonly property string cDGrey:    "#555555"
    readonly property string cYellow:   "#dfdf00"
    readonly property string cBlack:    "#000000"
    readonly property string cPaspDark: "#21314a"
    readonly property string cPaspLight:"#294a6b"
    readonly property string cBg:       "#031122"

    // ── Layout constants (Design §1.4.12b, relative to inner D content)
    // D1: x=0..39, D2: x=40..64, D3: x=65..89, D4: x=90..114
    // D5: x=115..132, D6: x=133..146, D7: x=147..239, D8: x=240..245
    // Rows: y=0..14 is D12 header (outside clip), y=15..284 is content (y=0 here)
    readonly property int xD1end: 40    // end of scale column
    readonly property int xD5:    115
    readonly property int xD6:    133
    readonly property int xD7:    147   // start of PASP area
    readonly property int xD8:    240
    readonly property int yTop:   0     // clipped top (y=15 in full D)
    readonly property int yBot:   269   // clipped bottom

    // y = 283 at d=0, y=21 at max (garis ke-9) — Design §1.4.12c
    // Note: our canvas starts at y=0 corresponding to spec y=15 (content top)
    // so we subtract 15 from spec y: planY_canvas = planY_spec - 15
    function planY(d) {
        var R = planRange
        var d2 = R / 40.0
        var specY
        if (d <= d2)
            specY = 283.0 - 33.0 * d / d2
        else
            specY = 250.0 - 229.0 * Math.log(d / d2) / Math.log(40.0)
        return Math.round(specY - 15)   // shift: canvas origin = spec y=15
    }

    property var deps: [planRange, mode, mrsp, ceiling, indicationMarker,
                        gradients, orders, eoa]
    onDepsChanged: requestPaint()
    Component.onCompleted: requestPaint()

    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)

        var R = planRange
        var dEnd = eoa   // limit all drawing to EOA

        // ── 1. PASP background (D7+D8) ───────────────────────────────
        ctx.fillStyle = cPaspDark
        ctx.fillRect(xD7, 0, 99, yBot)

        // ── 2. PASP diagram (Design §1.4.12i) ────────────────────────
        var W = [0, 23, 47, 70, 93]  // quarters → cell width
        function quartersFor(ratio) {
            if (ratio >= 0.75) return 3
            if (ratio >= 0.50) return 2
            if (ratio > 0)    return 1
            return 0
        }
        var quarters = 4
        var shown = 0
        var increaseSeen = false
        var prevV = ceiling
        var prevD = 0

        ctx.fillStyle = cPaspLight
        var sortedMrsp = mrsp.slice().sort(function(a,b){return a.d-b.d})
        for (var mi = 0; mi < sortedMrsp.length; mi++) {
            var disc = sortedMrsp[mi]
            if (disc.d > dEnd) break
            var yFrom = planY(prevD)
            var yTo   = planY(disc.d)
            if (yTo < yFrom) {
                ctx.fillRect(xD7, yTo, W[quarters], yFrom - yTo)
            }
            if (disc.v === 0) { prevD = disc.d; break }
            if (disc.v > prevV) {
                increaseSeen = true
            } else if (!increaseSeen && shown < 3) {
                var q = quartersFor(disc.v / ceiling)
                if (q < quarters) { quarters = q; shown++ }
            }
            prevV = disc.v
            prevD = disc.d
        }
        // draw remaining segment to end
        var yFromEnd = planY(prevD)
        var yToEnd   = Math.max(planY(Math.min(dEnd, R)), 0)
        if (yFromEnd > yToEnd) {
            ctx.fillRect(xD7, yToEnd, W[quarters], yFromEnd - yToEnd)
        }

        // ── 3. Distance scale (Design §1.4.12e) ──────────────────────
        var scaleData = {
            1000:  {lines:[0,25,50,75,100,125,250,500,1000],    labeled:[0,125,250,500,1000]},
            2000:  {lines:[0,50,100,150,200,250,500,1000,2000], labeled:[0,250,500,1000,2000]},
            4000:  {lines:[0,100,200,300,400,500,1000,2000,4000],labeled:[0,500,1000,2000,4000]},
            8000:  {lines:[0,200,400,600,800,1000,2000,4000,8000],labeled:[0,1000,2000,4000,8000]},
            16000: {lines:[0,400,800,1200,1600,2000,4000,8000,16000],labeled:[0,2000,4000,8000,16000]},
            32000: {lines:[0,800,1600,2400,3200,4000,8000,16000,32000],labeled:[0,4000,8000,16000,32000]}
        }
        var sd = scaleData[R] || scaleData[4000]
        var prominentSet = new Set([sd.lines[0], sd.lines[5], sd.lines[8]])
        for (var li = 0; li < sd.lines.length; li++) {
            var ld = sd.lines[li]
            var ly = planY(ld)
            var prominent = prominentSet.has(ld)
            ctx.strokeStyle = prominent ? cMGrey : cDGrey
            ctx.lineWidth   = prominent ? 2 : 1
            ctx.beginPath()
            ctx.moveTo(xD1end, ly)
            ctx.lineTo(xD1end + 200, ly)
            ctx.stroke()
        }
        // scale numbers in D1 (right-aligned at x=39)
        ctx.fillStyle  = cMGrey
        ctx.font       = "10px sans-serif"
        ctx.textAlign  = "right"
        ctx.textBaseline = "middle"
        for (var ni = 0; ni < sd.labeled.length; ni++) {
            var nd = sd.labeled[ni]
            ctx.fillText(String(nd), xD1end - 1, planY(nd))
        }

        // ── 4. Indication marker (Design §1.4.12j) ───────────────────
        if (indicationMarker >= 0 && indicationMarker <= R) {
            var iy = planY(indicationMarker)
            ctx.fillStyle = cYellow
            ctx.fillRect(xD7, iy - 2, 93, 2)
        }

        // ── 5. Gradient (Design §1.4.12g) ────────────────────────────
        for (var gi = 0; gi < gradients.length; gi++) {
            var gr = gradients[gi]
            if (gr.start > dEnd || gr.start > R) continue
            var gEnd = Math.min(gr.start + gr.length, dEnd, R)
            var gyBot = planY(gr.start)
            var gyTop = planY(gEnd)
            var gh = gyBot - gyTop
            if (gh <= 0) continue

            var rising = gr.grade >= 0
            ctx.fillStyle   = rising ? cGrey : cDGrey
            ctx.fillRect(xD5, gyTop, 18, gh)

            // top/left border lines
            ctx.strokeStyle = rising ? "#ffffff" : cGrey
            ctx.lineWidth = 1
            ctx.beginPath(); ctx.moveTo(xD5, gyTop); ctx.lineTo(xD5+18, gyTop); ctx.stroke()
            ctx.beginPath(); ctx.moveTo(xD5, gyTop); ctx.lineTo(xD5, gyBot);    ctx.stroke()
            // bottom border
            ctx.strokeStyle = cBlack
            ctx.beginPath(); ctx.moveTo(xD5, gyBot); ctx.lineTo(xD5+18, gyBot); ctx.stroke()

            // text if tall enough
            if (gh >= 28 && gr.grade !== 0) {
                ctx.fillStyle = rising ? cBlack : cGrey
                ctx.font = "9px sans-serif"; ctx.textAlign = "center"; ctx.textBaseline = "middle"
                var sign = gr.grade > 0 ? "+" : "-"
                if (gh >= 42) {
                    ctx.fillText(sign, xD5 + 9, gyTop + 7)
                    ctx.fillText(Math.abs(gr.grade) + "°", xD5 + 9, gyTop + gh/2)
                    ctx.fillText(sign, xD5 + 9, gyBot - 7)
                } else {
                    ctx.fillText(Math.abs(gr.grade) + "°", xD5 + 9, gyTop + gh/2)
                }
            }
        }

        // ── 6. Speed discontinuities (Design §1.4.12h) ───────────────
        var prevSpeed = ceiling
        for (var si = 0; si < sortedMrsp.length; si++) {
            var sp = sortedMrsp[si]
            if (sp.d > dEnd || sp.d > R) break
            var sy = planY(sp.d)
            var isIncrease = sp.v > prevSpeed
            var isMrdt = (si === mrdtIndex)
            var sColor = isMrdt ? cYellow : cMGrey

            // symbol: straddles D6/D7 boundary at x=133; center x=137 (10px left of boundary)
            ctx.fillStyle = sColor
            ctx.fillRect(xD6 + 2, sy - 10, 16, 2)   // horizontal bar of arrow symbol (simplified)
            if (isIncrease) {
                // up arrow stub
                ctx.fillRect(xD6 + 9, sy - 18, 2, 10)
                ctx.fillRect(xD6 + 5, sy - 18, 10, 2)
            } else {
                // down arrow stub
                ctx.fillRect(xD6 + 9, sy - 2, 2, 10)
                ctx.fillRect(xD6 + 5, sy + 6, 10, 2)
            }

            // speed number at x=158, right of D7 boundary
            ctx.fillStyle = sColor
            ctx.font = "10px sans-serif"; ctx.textAlign = "left"; ctx.textBaseline = isIncrease ? "bottom" : "top"
            ctx.fillText(String(sp.v), xD7 + 11, sy)

            prevSpeed = sp.v
        }
    }
}
