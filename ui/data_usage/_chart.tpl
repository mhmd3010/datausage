<script>{literal}
window.duFmtBytes = window.duFmtBytes || function(b) {
    b = Number(b) || 0;
    if (b <= 0) return '0 B';
    var u = ['B', 'KB', 'MB', 'GB', 'TB'], i = 0;
    while (b >= 1024 && i < u.length - 1) { b /= 1024; i++; }
    return (i === 0 ? Math.round(b) : b.toFixed(2)) + ' ' + u[i];
};

window.duNiceMax = window.duNiceMax || function(v, minVal) {
    if (!v || v <= 0) return minVal || 1000;
    var p = Math.pow(10, Math.floor(Math.log10(v)));
    var n = v / p;
    return (n <= 1 ? 1 : n <= 2 ? 2 : n <= 5 ? 5 : 10) * p;
};

window.duWindowLabel = window.duWindowLabel || function(maxPts, pollMs) {
    var secs = Math.round((maxPts * (pollMs || 1000)) / 1000);
    if (secs >= 60) return Math.round(secs / 60) + ' min ago';
    return secs + 's ago';
};

window.duRenderAreaChart = function(container, opts) {
    if (!container || !opts) return;
    var labels = opts.labels || [];
    var dlArr = opts.dl || [];
    var ulArr = opts.ul || [];
    var n = dlArr.length;
    var showDl = opts.showDl !== false;
    var showUl = opts.showUl !== false;
    var fmt = opts.fmt || window.duFmtBytes;
    var minTop = opts.minTop || 1000;
    var prefix = opts.gradPrefix || 'du_grad';
    var H = opts.height || 190;
    var padL = opts.padL || 62;
    var padR = 10, padT = 10, padB = 22;
    var W = Math.max(240, container.clientWidth || opts.fallbackWidth || 560);
    var plotW = W - padL - padR, plotH = H - padT - padB;
    var slots = opts.rightAnchorSlots ? Math.max(2, opts.rightAnchorSlots) : 0;

    var esc = function(v) {
        return String(v == null ? '' : v)
            .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
    };

    var maxVal = 0;
    for (var i = 0; i < n; i++) {
        if (showDl && dlArr[i] > maxVal) maxVal = dlArr[i];
        if (showUl && ulArr[i] > maxVal) maxVal = ulArr[i];
    }
    var top = window.duNiceMax(maxVal || minTop, minTop);
    var X = function(idx) {
        if (slots) {
            var slot = Math.max(0, slots - n + idx);
            return padL + (slot / (slots - 1)) * plotW;
        }
        return n <= 1 ? padL + plotW / 2 : padL + (idx / (n - 1)) * plotW;
    };
    var Y = function(v) { return padT + plotH - (Math.min(top, Math.max(0, v)) / top) * plotH; };

    var gradDl = prefix + '_dl', gradUl = prefix + '_ul';
    var svg = '<svg viewBox="0 0 ' + W + ' ' + H + '" width="100%" height="' + H + '" style="display:block;overflow:visible;">'
        + '<defs>'
        + '<linearGradient id="' + gradDl + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#2563eb" stop-opacity="0.24"/><stop offset="100%" stop-color="#2563eb" stop-opacity="0.02"/></linearGradient>'
        + '<linearGradient id="' + gradUl + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#16a34a" stop-opacity="0.24"/><stop offset="100%" stop-color="#16a34a" stop-opacity="0.02"/></linearGradient>'
        + '</defs>';
    [0, 0.5, 1].forEach(function(f) {
        var y = Y(top * f).toFixed(1);
        svg += '<line x1="' + padL + '" x2="' + (W - padR) + '" y1="' + y + '" y2="' + y + '" stroke="rgba(128,128,128,0.18)" stroke-width="1"></line>';
        svg += '<text x="' + (padL - 8) + '" y="' + (parseFloat(y) + 4) + '" text-anchor="end" fill="currentColor" opacity="0.65" font-size="11">' + esc(fmt(top * f)) + '</text>';
    });
    svg += '<text x="' + padL + '" y="' + (H - 4) + '" text-anchor="start" fill="currentColor" opacity="0.65" font-size="11">' + esc(opts.startLabel || '') + '</text>';
    svg += '<text x="' + (W - padR) + '" y="' + (H - 4) + '" text-anchor="end" fill="currentColor" opacity="0.65" font-size="11">' + esc(opts.endLabel || '') + '</text>';

    var drawLine = function(arr, color, gradId) {
        if (!arr.length) return '';
        if (arr.length === 1) return '<circle cx="' + X(0).toFixed(1) + '" cy="' + Y(arr[0]).toFixed(1) + '" r="3.5" fill="' + color + '"></circle>';
        var d = 'M' + X(0).toFixed(1) + ' ' + Y(arr[0]).toFixed(1);
        for (var j = 1; j < arr.length; j++) {
            var x0 = X(j - 1), y0 = Y(arr[j - 1]), x1 = X(j), y1 = Y(arr[j]);
            var mx = ((x0 + x1) / 2).toFixed(1);
            d += ' C' + mx + ' ' + y0.toFixed(1) + ' ' + mx + ' ' + y1.toFixed(1) + ' ' + x1.toFixed(1) + ' ' + y1.toFixed(1);
        }
        var baseY = Y(0).toFixed(1);
        var area = d + ' L' + X(arr.length - 1).toFixed(1) + ' ' + baseY + ' L' + X(0).toFixed(1) + ' ' + baseY + ' Z';
        return '<path d="' + area + '" fill="url(#' + gradId + ')"></path>'
            + '<path d="' + d + '" fill="none" stroke="' + color + '" stroke-width="2.25" stroke-linejoin="round" stroke-linecap="round"></path>';
    };
    if (showDl) svg += drawLine(dlArr, '#2563eb', gradDl);
    if (showUl) svg += drawLine(ulArr, '#16a34a', gradUl);
    svg += '<line class="du-cross" x1="0" x2="0" y1="' + padT + '" y2="' + (H - padB) + '" stroke="rgba(128,128,128,0.4)" stroke-width="1" style="display:none;"></line>';
    svg += '<circle class="du-halo-dl" cx="0" cy="0" r="9" fill="#2563eb" opacity="0.2" style="display:none;"></circle>';
    svg += '<circle class="du-dot-dl" cx="0" cy="0" r="4.5" fill="#2563eb" stroke="#fff" stroke-width="2" style="display:none;"></circle>';
    svg += '<circle class="du-halo-ul" cx="0" cy="0" r="9" fill="#16a34a" opacity="0.2" style="display:none;"></circle>';
    svg += '<circle class="du-dot-ul" cx="0" cy="0" r="4.5" fill="#16a34a" stroke="#fff" stroke-width="2" style="display:none;"></circle></svg>';
    svg += '<div class="popover du-tip" style="display:none;position:absolute;top:6px;pointer-events:none;z-index:10;padding:6px 10px;min-width:130px;font-size:12px;"></div>';
    container.innerHTML = svg;

    var cross = container.querySelector('.du-cross');
    var haloDl = container.querySelector('.du-halo-dl'), dotDl = container.querySelector('.du-dot-dl');
    var haloUl = container.querySelector('.du-halo-ul'), dotUl = container.querySelector('.du-dot-ul');
    var tip = container.querySelector('.du-tip');
    var hide = function() {
        cross.style.display = 'none';
        haloDl.style.display = 'none'; dotDl.style.display = 'none';
        haloUl.style.display = 'none'; dotUl.style.display = 'none';
        tip.style.display = 'none';
    };
    container.onpointermove = function(e) {
        if (!n) return;
        var rect = container.getBoundingClientRect();
        var clientX = e.clientX !== undefined ? e.clientX : (e.touches && e.touches[0] ? e.touches[0].clientX : 0);
        var relX = Math.max(padL, Math.min(W - padR, (clientX - rect.left) * (W / rect.width)));
        var idx;
        if (slots) {
            var firstX = X(0);
            if (relX < firstX - 6) { hide(); return; }
            var rSpan = W - padR - firstX;
            var rFrac = rSpan > 0 ? Math.max(0, Math.min(1, (relX - firstX) / rSpan)) : 1;
            idx = n <= 1 ? 0 : Math.round(rFrac * (n - 1));
        } else {
            idx = n <= 1 ? 0 : Math.round(((relX - padL) / (plotW || 1)) * (n - 1));
        }
        var cx = X(idx);
        cross.setAttribute('x1', cx); cross.setAttribute('x2', cx); cross.style.display = '';
        if (showDl) {
            var dy = Y(dlArr[idx]);
            haloDl.setAttribute('cx', cx); haloDl.setAttribute('cy', dy); haloDl.style.display = '';
            dotDl.setAttribute('cx', cx); dotDl.setAttribute('cy', dy); dotDl.style.display = '';
        } else { haloDl.style.display = 'none'; dotDl.style.display = 'none'; }
        if (showUl) {
            var uy = Y(ulArr[idx]);
            haloUl.setAttribute('cx', cx); haloUl.setAttribute('cy', uy); haloUl.style.display = '';
            dotUl.setAttribute('cx', cx); dotUl.setAttribute('cy', uy); dotUl.style.display = '';
        } else { haloUl.style.display = 'none'; dotUl.style.display = 'none'; }
        var tipHtml = '<div class="text-muted du-num" style="margin-bottom:3px;">' + esc(labels[idx] || '') + '</div>';
        if (showDl) tipHtml += '<div class="du-num"><span style="display:inline-block;width:9px;height:2px;background:#2563eb;vertical-align:middle;margin-right:5px;"></span>Down <strong>' + esc(fmt(dlArr[idx])) + '</strong></div>';
        if (showUl) tipHtml += '<div class="du-num"><span style="display:inline-block;width:9px;height:2px;background:#16a34a;vertical-align:middle;margin-right:5px;"></span>Up <strong>' + esc(fmt(ulArr[idx])) + '</strong></div>';
        tip.innerHTML = tipHtml;
        tip.style.display = 'block';
        var pxX = (cx / W) * rect.width;
        var tw = tip.offsetWidth || 140;
        tip.style.left = ((pxX + 12 + tw > rect.width) ? Math.max(4, pxX - 12 - tw) : (pxX + 12)) + 'px';
    };
    container.onpointerleave = hide;
    container.onpointercancel = hide;
};
{/literal}</script>
