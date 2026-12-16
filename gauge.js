.pragma library

// ── Warna ETCS DMI ───────────────────────────────────────────────
var C = {
    white:  "#FFFFFF",
    grey:   "#C3C3C3",
    dgrey:  "#555555",
    yellow: "#DFDF00",
    orange: "#EA9100",
    red:    "#BF0002",
    black:  "#000000"
}

// Warna jarum / hub / band overspeed per status
function statusColor(st) {
    switch (st) {
    case "IndS": return C.yellow
    case "OvS":
    case "WaS":  return C.orange
    case "IntS": return C.red
    default:     return C.grey            // NoS
    }
}

function angOf(v, maxV) {
    var deg
    if (maxV === 400)
        deg = v <= 200 ? -144 + 192 * (v / 200) : 48 + 96 * ((v - 200) / 200)
    else
        deg = -144 + 288 * (v / maxV)
    return deg * Math.PI / 180 - Math.PI / 2
}
function isLongLine(s, maxV) {
    if (maxV === 400) return s % 50 === 0 && s !== 250 && s !== 350
    return s % 20 === 0
}
function labelValues(maxV) {
    if (maxV === 400) return [0, 50, 100, 150, 200, 300, 400]
    var out = []
    for (var n = 0; n <= maxV; n += 20) out.push(n)
    return out
}

// Busur dari kecepatan a → b, tepi dalam rIn, tepi luar rOut
function band(ctx, g, a, b, rIn, rOut, col) {
    if (b <= a) return
    ctx.lineWidth = rOut - rIn
    ctx.strokeStyle = col
    ctx.beginPath()
    ctx.arc(g.cx, g.cy, (rIn + rOut) / 2, angOf(a, g.maxV), angOf(b, g.maxV), false)
    ctx.stroke()
}

// d = { v, perm, vt, maxV, status, targetMode, noMonitor, fontFamily, px }
function draw(ctx, d, cx, cy) {
    var g = { cx: cx, cy: cy, maxV: d.maxV }
    var maxV = d.maxV
    function pt(r, a) { return [cx + r * Math.cos(a), cy + r * Math.sin(a)] }

    ctx.clearRect(0, 0, ctx.canvas ? ctx.canvas.width : 640, ctx.canvas ? ctx.canvas.height : 480)
    ctx.lineCap = "butt"

    // ── skala ──
    ctx.strokeStyle = C.white
    ctx.lineWidth = 1
    for (var s = 0; s <= maxV; s += 10) {
        var a = angOf(s, maxV)
        var p1 = pt(125, a), p2 = pt(isLongLine(s, maxV) ? 100 : 110, a)
        ctx.beginPath(); ctx.moveTo(p1[0], p1[1]); ctx.lineTo(p2[0], p2[1]); ctx.stroke()
    }
    ctx.fillStyle = C.white
    ctx.font = d.px(16) + "px " + d.fontFamily
    ctx.textAlign = "center"; ctx.textBaseline = "middle"
    var labels = labelValues(maxV)
    for (var i = 0; i < labels.length; ++i) {
        var q = pt(84, angOf(labels[i], maxV))
        ctx.fillText(String(labels[i]), q[0], q[1])
    }

    var st      = d.status
    var statCol = statusColor(st)
    var v       = Math.max(0, Math.min(d.v, maxV))
    var perm    = Math.max(0, Math.min(d.perm, maxV))
    var vtRaw   = Number(d.vt)
    var vt      = isFinite(vtRaw) ? Math.max(0, Math.min(vtRaw, perm)) : 0
    var trig    = st !== "NoS"                    // ada trigger → warna kuning muncul
    var showTgt = trig                            // segmen kuning Vtarget→Vperm (tidak tergantung targetMode)

    if (!d.noMonitor) {
        // stub abu gelap di bawah angka 0
        ctx.lineWidth = 9; ctx.strokeStyle = C.dgrey
        ctx.beginPath()
        ctx.arc(cx, cy, 132.5, angOf(0, maxV) - 5 * Math.PI / 180, angOf(0, maxV), false)
        ctx.stroke()

        // band utama r 128→137
        var yStart = showTgt ? vt : perm
        band(ctx, g, 0, yStart, 128, 137, C.grey)              // 0 → Vtarget : abu
        if (showTgt) {
            band(ctx, g, 0, vt, 128, 131, C.yellow)            // garis kuning tipis di sisi dalam
            band(ctx, g, vt, perm, 128, 137, C.yellow)         // Vtarget → Vperm : kuning penuh
        }

        // band overspeed Vperm → v (lebih tebal, menjorok ke dalam)
        if (v > perm && (st === "OvS" || st === "WaS" || st === "IntS"))
            band(ctx, g, perm, v, 116.5, 136.5, statCol)

        // hook Vperm
        var hA = angOf(perm, maxV)
        var h1 = pt(116.5, hA), h2 = pt(137, hA)
        ctx.lineWidth = 5
        // kuning hanya kalau segmen target tampil; overspeed tanpa target → warna status
        ctx.strokeStyle = showTgt ? C.yellow : (v > perm && trig ? statCol : C.grey)
        ctx.beginPath(); ctx.moveTo(h1[0], h1[1]); ctx.lineTo(h2[0], h2[1]); ctx.stroke()
    }

    // ── jarum ──
    var nA = angOf(v, maxV)
    var ux = Math.cos(nA), uy = Math.sin(nA)
    var prof = [[0, 4.5], [82, 4.5], [90, 1.5], [105, 1.5]]
    ctx.beginPath()
    for (var k = 0; k < prof.length; ++k) {
        var r = prof[k][0], h = prof[k][1]
        var nx = cx + r * ux - h * uy, ny = cy + r * uy + h * ux
        if (k === 0) ctx.moveTo(nx, ny); else ctx.lineTo(nx, ny)
    }
    for (k = prof.length - 1; k >= 0; --k) {
        r = prof[k][0]; h = prof[k][1]
        ctx.lineTo(cx + r * ux + h * uy, cy + r * uy - h * ux)
    }
    ctx.closePath()
    ctx.fillStyle = statCol
    ctx.fill()

    // ── hub + angka ──
    ctx.beginPath(); ctx.arc(cx, cy, 25, 0, 2 * Math.PI, false)
    ctx.fillStyle = statCol; ctx.fill()

    ctx.fillStyle = st === "IntS" ? C.white : C.black
    ctx.font = "bold " + d.px(22) + "px " + d.fontFamily
    ctx.textAlign = "right"; ctx.textBaseline = "middle"
    ctx.fillText(String(Math.round(d.v)), cx + 21, cy + 1)
}
