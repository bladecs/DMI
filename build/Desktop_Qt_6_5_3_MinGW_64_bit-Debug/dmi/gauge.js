.pragma library

// ── Warna ETCS DMI (ERA Table 4) ────────────────────────────────
var C = {
    white:  "#FFFFFF",
    grey:   "#C3C3C3",
    mgrey:  "#969696",   // mediumGrey nr 4
    dgrey:  "#555555",   // darkGrey  nr 5
    yellow: "#DFDF00",
    orange: "#EA9100",
    red:    "#BF0002",
    black:  "#000000"
}

// Pointer/needle color per supervision status (Table 8 simplified)
function statusColor(st) {
    switch (st) {
    case "IndS": return C.yellow
    case "OvS":
    case "WaS":  return C.orange
    case "IntS": return C.red
    default:     return C.grey    // NoS
    }
}

// Speed → canvas angle. 0° = 12-o'clock (top), CW positive.
// Returns radians in Qt canvas convention (0=3-o'clock, CCW positive).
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

// Draw arc band between two speeds at ring radius rIn..rOut
function band(ctx, g, a, b, rIn, rOut, col) {
    if (b <= a || col === "none") return
    ctx.lineWidth = rOut - rIn
    ctx.strokeStyle = col
    ctx.beginPath()
    ctx.arc(g.cx, g.cy, (rIn + rOut) / 2, angOf(a, g.maxV), angOf(b, g.maxV), false)
    ctx.stroke()
}

// CSG (B2) — Design §4.4, Table 9. Only for mode FS and AD.
// d.monitoring: "CSM"|"TSM"|"RSM"
// d.status:     "NoS"|"IndS"|"OvS"|"WaS"|"IntS"
// d.targetMode: bool (CSM+target info, National Value)
function drawCSG(ctx, g, d) {
    var mon   = d.monitoring || "CSM"
    var st    = d.status
    var isAD  = d.mode === "AD"
    var perm  = Math.max(0, Math.min(d.perm,     g.maxV))
    var vt    = Math.max(0, Math.min(d.vt   || 0, perm))
    var vr    = Math.max(0, Math.min(d.vRelease || 0, vt))
    var vsbi  = Math.max(perm, Math.min(d.vsbi  || g.maxV, g.maxV))

    // Stub: -149° to 0 km/h always darkGrey (§8.2.1.4)
    var ang149 = -149 * Math.PI / 180 - Math.PI / 2
    var ang0   = angOf(0, g.maxV)
    ctx.lineWidth = 9; ctx.strokeStyle = C.dgrey
    ctx.beginPath()
    ctx.arc(g.cx, g.cy, 132.5, ang149, ang0, false)
    ctx.stroke()

    // Main segments 0..maxV per Table 9
    var hookCol = C.white  // default hook color at Vperm boundary

    if (mon === "CSM") {
        if (st === "NoS") {
            if (d.targetMode) {
                band(ctx, g, 0, vt,   128, 137, C.dgrey)
                band(ctx, g, vt, perm, 128, 137, C.white)
                hookCol = C.white
            } else {
                band(ctx, g, 0, perm, 128, 137, C.dgrey)
                hookCol = C.white
            }
        } else if (st === "OvS" || st === "WaS") {
            if (d.targetMode) {
                band(ctx, g, 0, vt,    128, 137, C.dgrey)
                band(ctx, g, vt, perm, 128, 137, C.white)
                band(ctx, g, perm, vsbi, 116, 137, isAD ? C.white : C.orange)
            } else {
                band(ctx, g, 0, perm, 128, 137, C.dgrey)
                band(ctx, g, perm, vsbi, 116, 137, isAD ? C.dgrey : C.orange)
            }
            hookCol = isAD ? C.white : C.orange
        } else if (st === "IntS" && !isAD) {
            band(ctx, g, 0, perm,    128, 137, C.dgrey)
            band(ctx, g, perm, vsbi, 116, 137, C.red)
            hookCol = C.red
        }
    } else if (mon === "TSM") {
        if (st === "IndS") {
            band(ctx, g, 0, vr,    128, 137, C.mgrey)
            band(ctx, g, vr, vt,   128, 137, C.dgrey)
            band(ctx, g, vt, perm, 128, 137, isAD ? C.white : C.yellow)
            hookCol = isAD ? C.white : C.yellow
        } else if (st === "OvS" || st === "WaS") {
            band(ctx, g, 0, vr,    128, 137, C.mgrey)
            band(ctx, g, vr, vt,   128, 137, C.dgrey)
            band(ctx, g, vt, perm, 128, 137, isAD ? C.white : C.yellow)
            band(ctx, g, perm, vsbi, 116, 137, isAD ? C.white : C.orange)
            hookCol = isAD ? C.white : C.orange
        } else if (st === "IntS" && !isAD) {
            band(ctx, g, 0, vr,    128, 137, C.mgrey)
            band(ctx, g, vr, vt,   128, 137, C.dgrey)
            band(ctx, g, vt, perm, 128, 137, C.yellow)
            band(ctx, g, perm, vsbi, 116, 137, C.red)
            hookCol = C.red
        }
    } else if (mon === "RSM") {
        band(ctx, g, 0, vr,    128, 137, C.mgrey)
        band(ctx, g, vt, perm, 128, 137, isAD ? C.white : C.yellow)
        hookCol = isAD ? C.white : C.yellow
    }

    // Hook at Vperm: 6 wide (along arc) × 20 long (radially), sisi atas = Vperm (§8.2.1.4)
    // Rendered as a thick radial line at Vperm angle
    var hA = angOf(perm, g.maxV)
    function pt(r, a) { return [g.cx + r * Math.cos(a), g.cy + r * Math.sin(a)] }
    var h1 = pt(117, hA), h2 = pt(137, hA)
    ctx.lineWidth = 6; ctx.strokeStyle = hookCol
    ctx.beginPath(); ctx.moveTo(h1[0], h1[1]); ctx.lineTo(h2[0], h2[1]); ctx.stroke()
}

// d = { v, perm, vt, vRelease, vsbi, maxV, mode, monitoring, status, targetMode, fontFamily, px }
function draw(ctx, d, cx, cy) {
    var g = { cx: cx, cy: cy, maxV: d.maxV }
    function pt(r, a) { return [cx + r * Math.cos(a), cy + r * Math.sin(a)] }

    ctx.clearRect(0, 0, ctx.canvas ? ctx.canvas.width : 640, ctx.canvas ? ctx.canvas.height : 480)
    ctx.lineCap = "butt"

    // ── Speed scale ticks & labels ───────────────────────────────
    ctx.strokeStyle = C.white; ctx.lineWidth = 1
    for (var s = 0; s <= d.maxV; s += 10) {
        var a  = angOf(s, d.maxV)
        var p1 = pt(125, a), p2 = pt(isLongLine(s, d.maxV) ? 100 : 110, a)
        ctx.beginPath(); ctx.moveTo(p1[0], p1[1]); ctx.lineTo(p2[0], p2[1]); ctx.stroke()
    }
    ctx.fillStyle = C.white
    ctx.font = d.px(16) + "px " + d.fontFamily
    ctx.textAlign = "center"; ctx.textBaseline = "middle"
    var labels = labelValues(d.maxV)
    for (var i = 0; i < labels.length; ++i) {
        var q = pt(84, angOf(labels[i], d.maxV))
        ctx.fillText(String(labels[i]), q[0], q[1])
    }

    var st      = d.status
    var statCol = statusColor(st)
    var v       = Math.max(0, Math.min(d.v, d.maxV))

    // ── CSG (only FS/AD) ─────────────────────────────────────────
    var showCSG = (d.mode === "FS" || d.mode === "AD")
    if (showCSG) {
        drawCSG(ctx, g, d)
    }

    // ── Needle (jarum) — Design §4.2, Figure 34 ─────────────────
    // Profile: 0→82 half-width 4.5 (=9 wide), 82→90 taper, 90→105 half-width 1.5 (=3 wide)
    var nA = angOf(v, d.maxV)
    var ux = Math.cos(nA), uy = Math.sin(nA)
    var prof = [[0, 4.5], [82, 4.5], [90, 1.5], [105, 1.5]]
    ctx.beginPath()
    for (var k = 0; k < prof.length; ++k) {
        var r = prof[k][0], hw = prof[k][1]
        var nx = cx + r * ux - hw * uy, ny = cy + r * uy + hw * ux
        if (k === 0) ctx.moveTo(nx, ny); else ctx.lineTo(nx, ny)
    }
    for (k = prof.length - 1; k >= 0; --k) {
        r = prof[k][0]; hw = prof[k][1]
        ctx.lineTo(cx + r * ux + hw * uy, cy + r * uy - hw * ux)
    }
    ctx.closePath()
    ctx.fillStyle = statCol; ctx.fill()

    // ── Hub circle Ø50 (r=25) + digital speed ───────────────────
    ctx.beginPath(); ctx.arc(cx, cy, 25, 0, 2 * Math.PI, false)
    ctx.fillStyle = statCol; ctx.fill()

    // Digital speed: black normally, white if IntS (§8.2.1.3)
    ctx.fillStyle = st === "IntS" ? C.white : C.black
    ctx.font = "bold " + d.px(22) + "px " + d.fontFamily
    ctx.textAlign = "right"; ctx.textBaseline = "middle"
    ctx.fillText(String(Math.round(d.v)), cx + 21, cy + 1)
}
