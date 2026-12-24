{include file="customer/header.tpl"}

<div class="row">
    <div class="col-md-12">
        <div class="box box-primary box-solid">
            <div class="box-header with-border">
                <h3 class="box-title">Connection Details</h3>
                <div class="box-tools pull-right">
                    <span class="label {if $summary['online']}label-success{else}label-default{/if}">
                        {if $summary['online']}Online{else}Offline{/if}
                    </span>
                </div>
            </div>
            <div class="box-body no-padding">
                <table class="table table-bordered table-striped table-hover" style="margin-bottom:0;">
                    <tr>
                        <td class="text-muted text-uppercase"><small>Connection</small></td>
                        <td>{$connMeta|escape}</td>
                    </tr>
                    <tr>
                        <td class="text-muted text-uppercase"><small>{if $summary['online']}Uptime{else}Last Session{/if}</small></td>
                        <td style="font-variant-numeric:tabular-nums;">{$summary['uptime']|escape}</td>
                    </tr>
                    <tr>
                        <td class="text-muted text-uppercase"><small>IP Address</small></td>
                        <td style="font-family:ui-monospace,SFMono-Regular,Menlo,Monaco,Consolas,monospace;font-variant-numeric:tabular-nums;">{$summary['ip']|escape}</td>
                    </tr>
                    <tr>
                        <td class="text-muted text-uppercase"><small>MAC Address</small></td>
                        <td style="font-family:ui-monospace,SFMono-Regular,Menlo,Monaco,Consolas,monospace;font-variant-numeric:tabular-nums;">{$summary['mac']|escape}</td>
                    </tr>
                    <tr>
                        <td class="text-muted text-uppercase"><small>Session Usage</small></td>
                        <td style="font-variant-numeric:tabular-nums;"><strong>{$sessTotalFmt|escape}</strong></td>
                    </tr>
                </table>
            </div>
        </div>
    </div>
</div>

<div class="row">
    <div class="col-md-12">
        <div class="box box-primary">
            <div class="box-header with-border">
                <h3 class="box-title">Usage History</h3>
                <div class="box-tools pull-right">
                    <div class="btn-group btn-group-xs" id="du_cust_range_group">
                        <button type="button" class="btn btn-default" data-range="24h" aria-pressed="false">24h</button>
                        <button type="button" class="btn btn-default" data-range="7d" aria-pressed="false">7d</button>
                        <button type="button" class="btn btn-primary active" data-range="30d" aria-pressed="true">30d</button>
                        <button type="button" class="btn btn-default" data-range="1y" aria-pressed="false">1y</button>
                    </div>
                </div>
            </div>
            <div class="box-body">
                <div style="display:flex;justify-content:flex-end;gap:12px;margin-bottom:6px;">
                    <button type="button" id="du_cleg_dl" class="btn btn-xs btn-link" aria-pressed="true" onclick="duCustToggle('dl')" style="color:inherit;text-decoration:none;padding:0;"><span style="display:inline-block;width:10px;height:2px;background:#2563eb;vertical-align:middle;margin-right:4px;"></span>Download</button>
                    <button type="button" id="du_cleg_ul" class="btn btn-xs btn-link" aria-pressed="true" onclick="duCustToggle('ul')" style="color:inherit;text-decoration:none;padding:0;"><span style="display:inline-block;width:10px;height:2px;background:#16a34a;vertical-align:middle;margin-right:4px;"></span>Upload</button>
                </div>
                <div id="du_cust_svg_plot" style="position:relative;width:100%;height:190px;touch-action:none;"></div>
                <div style="margin-top:8px;display:flex;flex-direction:column;gap:2px;">
                    <small class="text-muted" style="font-variant-numeric:tabular-nums;"><span style="display:inline-block;width:8px;height:2px;background:#2563eb;vertical-align:middle;margin-right:4px;"></span><span id="du_cust_dl_stats">Total: 0 B | Avg: 0 B | Max: 0 B</span></small>
                    <small class="text-muted" style="font-variant-numeric:tabular-nums;"><span style="display:inline-block;width:8px;height:2px;background:#16a34a;vertical-align:middle;margin-right:4px;"></span><span id="du_cust_ul_stats">Total: 0 B | Avg: 0 B | Max: 0 B</span></small>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="row">
    <div class="col-md-12">
        <div class="box box-primary box-solid">
            <div class="box-header with-border">
                <h3 class="box-title">Daily Usage</h3>
                <div class="box-tools pull-right">
                    <span class="label label-info" style="font-variant-numeric:tabular-nums;">{$monthName}: {$monthCurFmt|escape}</span>
                </div>
            </div>
            <div class="box-body">
                <div class="table-responsive">
                    <table class="table table-bordered table-striped table-hover" style="margin-bottom:0;">
                    <thead>
                        <tr>
                            <th>Date</th>
                            <th>Service</th>
                            <th>Upload</th>
                            <th>Download</th>
                            <th>Total</th>
                        </tr>
                    </thead>
                    <tbody>
                        {foreach $dailyRows as $row}
                            <tr>
                                <td style="font-variant-numeric:tabular-nums;white-space:nowrap;"><strong>{$row['usage_date']|escape}</strong></td>
                                <td>{$row['service']|escape}</td>
                                <td style="font-variant-numeric:tabular-nums;white-space:nowrap;">{$row['upload_fmt']|escape}</td>
                                <td style="font-variant-numeric:tabular-nums;white-space:nowrap;">{$row['download_fmt']|escape}</td>
                                <td style="font-variant-numeric:tabular-nums;white-space:nowrap;"><strong>{$row['total_fmt']|escape}</strong></td>
                            </tr>
                        {foreachelse}
                            <tr>
                                <td colspan="5" class="text-center text-muted">No daily usage records yet.</td>
                            </tr>
                        {/foreach}
                    </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

{include file="customer/footer.tpl"}

<script>
var duCustCharts = {$usageChartsJson};
{literal}
(function() {
    var st = { range: '30d', showDl: true, showUl: true };
    function fmtBytes(b) {
        b = Number(b) || 0;
        if (b <= 0) return '0 B';
        var u = ['B', 'KB', 'MB', 'GB', 'TB'], i = 0;
        while (b >= 1024 && i < u.length - 1) { b /= 1024; i++; }
        return (i === 0 ? Math.round(b) : b.toFixed(2)) + ' ' + u[i];
    }
    function niceMax(v) {
        if (!v || v <= 0) return 1024;
        var p = Math.pow(10, Math.floor(Math.log10(v))), n = v / p;
        return (n <= 1 ? 1 : n <= 2 ? 2 : n <= 5 ? 5 : 10) * p;
    }
    function render() {
        var container = document.getElementById('du_cust_svg_plot');
        var data = duCustCharts && duCustCharts[st.range];
        if (!container || !data) return;
        var labels = data.labels || [], dlArr = data.dl || [], ulArr = data.ul || [], n = dlArr.length;
        var dlSum = 0, dlMax = 0, ulSum = 0, ulMax = 0;
        for (var i = 0; i < n; i++) {
            dlSum += dlArr[i]; if (dlArr[i] > dlMax) dlMax = dlArr[i];
            ulSum += ulArr[i]; if (ulArr[i] > ulMax) ulMax = ulArr[i];
        }
        var dEl = document.getElementById('du_cust_dl_stats');
        var uEl = document.getElementById('du_cust_ul_stats');
        if (dEl) dEl.textContent = 'Total: ' + fmtBytes(dlSum) + ' | Avg: ' + fmtBytes(n ? dlSum / n : 0) + ' | Max: ' + fmtBytes(dlMax);
        if (uEl) uEl.textContent = 'Total: ' + fmtBytes(ulSum) + ' | Avg: ' + fmtBytes(n ? ulSum / n : 0) + ' | Max: ' + fmtBytes(ulMax);

        var W = Math.max(240, container.clientWidth || 560), H = 190, padL = 68, padR = 10, padT = 10, padB = 22;
        var plotW = W - padL - padR, plotH = H - padT - padB;
        var top = niceMax(Math.max(st.showDl ? dlMax : 0, st.showUl ? ulMax : 0) || 1024);
        var X = function(idx) { return n <= 1 ? padL + plotW / 2 : padL + (idx / (n - 1)) * plotW; };
        var Y = function(v) { return padT + plotH - (Math.min(top, Math.max(0, v)) / top) * plotH; };

        var svg = '<svg viewBox="0 0 ' + W + ' ' + H + '" width="100%" height="' + H + '" style="display:block;overflow:visible;">'
            + '<defs>'
            + '<linearGradient id="du_cgrad_dl" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#2563eb" stop-opacity="0.24"/><stop offset="100%" stop-color="#2563eb" stop-opacity="0.02"/></linearGradient>'
            + '<linearGradient id="du_cgrad_ul" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#16a34a" stop-opacity="0.24"/><stop offset="100%" stop-color="#16a34a" stop-opacity="0.02"/></linearGradient>'
            + '</defs>';
        [0, 0.5, 1].forEach(function(f) {
            var y = Y(top * f).toFixed(1);
            svg += '<line x1="' + padL + '" x2="' + (W - padR) + '" y1="' + y + '" y2="' + y + '" stroke="rgba(128,128,128,0.18)" stroke-width="1"></line>';
            svg += '<text x="' + (padL - 8) + '" y="' + (parseFloat(y) + 4) + '" text-anchor="end" fill="currentColor" opacity="0.65" font-size="11">' + fmtBytes(top * f) + '</text>';
        });
        svg += '<text x="' + padL + '" y="' + (H - 4) + '" text-anchor="start" fill="currentColor" opacity="0.65" font-size="11">' + (data.start || '') + '</text>';
        svg += '<text x="' + (W - padR) + '" y="' + (H - 4) + '" text-anchor="end" fill="currentColor" opacity="0.65" font-size="11">' + (data.end || '') + '</text>';
        var line = function(arr, color, gradId) {
            if (!arr.length) return '';
            if (arr.length === 1) return '<circle cx="' + X(0).toFixed(1) + '" cy="' + Y(arr[0]).toFixed(1) + '" r="3.5" fill="' + color + '"></circle>';
            var d = 'M' + X(0).toFixed(1) + ' ' + Y(arr[0]).toFixed(1);
            for (var j = 1; j < arr.length; j++) {
                var x0 = X(j - 1), y0 = Y(arr[j - 1]), x1 = X(j), y1 = Y(arr[j]), mx = ((x0 + x1) / 2).toFixed(1);
                d += ' C' + mx + ' ' + y0.toFixed(1) + ' ' + mx + ' ' + y1.toFixed(1) + ' ' + x1.toFixed(1) + ' ' + y1.toFixed(1);
            }
            var baseY = Y(0).toFixed(1);
            var area = d + ' L' + X(arr.length - 1).toFixed(1) + ' ' + baseY + ' L' + X(0).toFixed(1) + ' ' + baseY + ' Z';
            return '<path d="' + area + '" fill="url(#' + gradId + ')"></path>'
                + '<path d="' + d + '" fill="none" stroke="' + color + '" stroke-width="2.25" stroke-linejoin="round" stroke-linecap="round"></path>';
        };
        if (st.showDl) svg += line(dlArr, '#2563eb', 'du_cgrad_dl');
        if (st.showUl) svg += line(ulArr, '#16a34a', 'du_cgrad_ul');
        svg += '<line class="du-cross" x1="0" x2="0" y1="' + padT + '" y2="' + (H - padB) + '" stroke="rgba(128,128,128,0.4)" stroke-width="1" style="display:none;"></line>';
        svg += '<circle class="du-halo-dl" cx="0" cy="0" r="9" fill="#2563eb" opacity="0.2" style="display:none;"></circle>';
        svg += '<circle class="du-dot-dl" cx="0" cy="0" r="4.5" fill="#2563eb" stroke="#fff" stroke-width="2" style="display:none;"></circle>';
        svg += '<circle class="du-halo-ul" cx="0" cy="0" r="9" fill="#16a34a" opacity="0.2" style="display:none;"></circle>';
        svg += '<circle class="du-dot-ul" cx="0" cy="0" r="4.5" fill="#16a34a" stroke="#fff" stroke-width="2" style="display:none;"></circle></svg>';
        svg += '<div class="popover du-tip" style="display:none;position:absolute;top:6px;pointer-events:none;z-index:10;padding:6px 10px;min-width:130px;font-size:12px;"></div>';
        container.innerHTML = svg;

        var cross = container.querySelector('.du-cross'), haloDl = container.querySelector('.du-halo-dl'), dotDl = container.querySelector('.du-dot-dl'), haloUl = container.querySelector('.du-halo-ul'), dotUl = container.querySelector('.du-dot-ul'), tip = container.querySelector('.du-tip');
        container.onpointermove = function(e) {
            if (!n) return;
            var rect = container.getBoundingClientRect();
            var cxRaw = e.clientX !== undefined ? e.clientX : (e.touches && e.touches[0] ? e.touches[0].clientX : 0);
            var relX = Math.max(padL, Math.min(W - padR, (cxRaw - rect.left) * (W / rect.width)));
            var idx = n <= 1 ? 0 : Math.round(((relX - padL) / (plotW || 1)) * (n - 1));
            var cx = X(idx);
            cross.setAttribute('x1', cx); cross.setAttribute('x2', cx); cross.style.display = '';
            if (st.showDl) { var dy = Y(dlArr[idx]); haloDl.setAttribute('cx', cx); haloDl.setAttribute('cy', dy); haloDl.style.display = ''; dotDl.setAttribute('cx', cx); dotDl.setAttribute('cy', dy); dotDl.style.display = ''; } else { haloDl.style.display = 'none'; dotDl.style.display = 'none'; }
            if (st.showUl) { var uy = Y(ulArr[idx]); haloUl.setAttribute('cx', cx); haloUl.setAttribute('cy', uy); haloUl.style.display = ''; dotUl.setAttribute('cx', cx); dotUl.setAttribute('cy', uy); dotUl.style.display = ''; } else { haloUl.style.display = 'none'; dotUl.style.display = 'none'; }
            var html = '<div class="text-muted" style="margin-bottom:3px;">' + (labels[idx] || '') + '</div>';
            if (st.showDl) html += '<div><span style="display:inline-block;width:9px;height:2px;background:#2563eb;vertical-align:middle;margin-right:5px;"></span>Down <strong>' + fmtBytes(dlArr[idx]) + '</strong></div>';
            if (st.showUl) html += '<div><span style="display:inline-block;width:9px;height:2px;background:#16a34a;vertical-align:middle;margin-right:5px;"></span>Up <strong>' + fmtBytes(ulArr[idx]) + '</strong></div>';
            tip.innerHTML = html; tip.style.display = 'block';
            var pxX = (cx / W) * rect.width, tw = tip.offsetWidth || 140;
            tip.style.left = ((pxX + 12 + tw > rect.width) ? Math.max(4, pxX - 12 - tw) : (pxX + 12)) + 'px';
        };
        container.onpointerleave = container.onpointercancel = function() {
            cross.style.display = 'none'; haloDl.style.display = 'none'; dotDl.style.display = 'none'; haloUl.style.display = 'none'; dotUl.style.display = 'none'; tip.style.display = 'none';
        };
    }
    window.duCustToggle = function(key) {
        if (key === 'dl') { if (st.showDl && !st.showUl) return; st.showDl = !st.showDl; }
        else { if (st.showUl && !st.showDl) return; st.showUl = !st.showUl; }
        var ld = document.getElementById('du_cleg_dl'), lu = document.getElementById('du_cleg_ul');
        if (ld) { ld.style.opacity = st.showDl ? '1' : '0.4'; ld.style.textDecoration = st.showDl ? 'none' : 'line-through'; ld.setAttribute('aria-pressed', st.showDl ? 'true' : 'false'); }
        if (lu) { lu.style.opacity = st.showUl ? '1' : '0.4'; lu.style.textDecoration = st.showUl ? 'none' : 'line-through'; lu.setAttribute('aria-pressed', st.showUl ? 'true' : 'false'); }
        render();
    };
    document.addEventListener('DOMContentLoaded', function() {
        render();
        var grp = document.getElementById('du_cust_range_group');
        if (grp) {
            grp.querySelectorAll('button').forEach(function(btn) {
                btn.addEventListener('click', function() {
                    grp.querySelectorAll('button').forEach(function(b) { b.className = 'btn btn-default'; b.setAttribute('aria-pressed', 'false'); });
                    btn.className = 'btn btn-primary active'; btn.setAttribute('aria-pressed', 'true');
                    st.range = btn.getAttribute('data-range');
                    render();
                });
            });
        }
        window.addEventListener('resize', render);
    });
})();
{/literal}</script>
