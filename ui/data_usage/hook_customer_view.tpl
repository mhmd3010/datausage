<div class="cv-card" id="du-customer-connection-card" style="display:none;">
    <div class="cv-card-header">
        <h4 class="cv-card-title"><i class="fa fa-plug text-primary"></i> Connection Details</h4>
    </div>
    <div class="cv-card-body">
        <div class="subscription-card" style="margin-bottom:0;">
            <div class="sub-header">
                <div class="sub-title"><span style="font-size:15px;">{$duConn.subTitle|escape}</span></div>
                <div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;">
                    <span id="du-cv-badge" class="c-badge {if $duConn.online}c-badge-success{else}c-badge-danger{/if}">
                        <span class="c-dot {if $duConn.online}c-dot-success{else}c-dot-danger{/if}"></span>
                        {if $duConn.online}Online{else}Offline{/if}
                    </span>
                </div>
            </div>
            <div class="sub-meta-grid">
                <div class="sub-meta-item">
                    <span class="sub-meta-item-label">IP Address</span>
                    <span id="du-cv-ip" class="sub-meta-item-value" style="font-family:monospace;">{$duConn.ip|escape}</span>
                </div>
                <div class="sub-meta-item">
                    <span class="sub-meta-item-label">MAC Address</span>
                    <span id="du-cv-mac" class="sub-meta-item-value" style="font-family:monospace;">{$duConn.mac|escape}</span>
                </div>
                <div class="sub-meta-item">
                    <span id="du-cv-uptime-label" class="sub-meta-item-label">{if $duConn.online}Uptime{else}Last Session{/if}</span>
                    <span id="du-cv-uptime" class="sub-meta-item-value">{$duConn.uptime|escape}</span>
                </div>
                <div class="sub-meta-item">
                    <span class="sub-meta-item-label">Session Usage</span>
                    <span id="du-cv-session" class="sub-meta-item-value">{$duConn.sessTotalFmt|escape}</span>
                </div>
            </div>
            <div id="du-cv-traffic-box" style="display:none;margin-top:14px;padding-top:14px;border-top:1px solid #e5e7eb;">
                <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;margin-bottom:8px;">
                    <div style="display:flex;align-items:center;gap:14px;font-size:13px;">
                        <span><strong style="color:#2563eb;">Download: <span id="du-cv-dl">0 bps</span></strong></span>
                        <span><strong style="color:#ea580c;">Upload: <span id="du-cv-ul">0 bps</span></strong></span>
                        <span id="du-cv-tstate" class="text-muted" style="font-size:11px;"></span>
                    </div>
                    <button type="button" id="du-cv-tstop" class="btn btn-xs btn-default">Stop</button>
                </div>
                <div style="position:relative;height:110px;width:100%;"><canvas id="du-cv-chart"></canvas></div>
            </div>
            <div class="sub-actions">
                {if $duConn.routerId > 0}
                <button type="button" id="du-cv-refresh-btn" class="btn btn-sm btn-default" title="Refresh from router"><i class="fa fa-refresh"></i> Refresh</button>
                <button type="button" id="du-cv-traffic-btn" class="btn btn-sm btn-info"{if !$duConn.online} disabled title="User is offline"{/if}><i class="fa fa-tachometer"></i> Live Traffic</button>
                {/if}
                <a href="{$duConn.detailsUrl|escape}" class="btn btn-sm btn-primary"><i class="fa fa-line-chart"></i> Full Usage</a>
            </div>
            <div style="margin-top:6px;text-align:right;font-size:10px;opacity:0.45;">Developed by <a href="https://t.me/mhmd_3010" target="_blank" rel="noopener noreferrer" style="color:inherit;text-decoration:underline;">mahmud</a></div>
        </div>
    </div>
</div>
<script>
(function() {
    var cfg = {$duConnCfg};
    function mount() {
        var card = document.getElementById('du-customer-connection-card');
        if (!card) return;
        var tabs = document.querySelector('.cv-tabs');
        var isLegacy = !(tabs && tabs.closest('.cv-card'));
        if (!isLegacy) {
            var c = tabs.closest('.cv-card');
            c.parentNode.insertBefore(card, c);
        } else {
            card.className = 'box box-primary';
            var hdr = card.querySelector('.cv-card-header');
            if (hdr) hdr.className = 'box-header with-border';
            var ttl = card.querySelector('.cv-card-title');
            if (ttl) ttl.className = 'box-title';
            var bdy = card.querySelector('.cv-card-body');
            if (bdy) bdy.className = 'box-body';
            var subHdr = card.querySelector('.sub-header');
            if (subHdr) { subHdr.style.display = 'flex'; subHdr.style.justifyContent = 'space-between'; subHdr.style.alignItems = 'center'; subHdr.style.marginBottom = '12px'; }
            var badge = document.getElementById('du-cv-badge');
            if (badge) {
                var isOn = badge.classList.contains('c-badge-success');
                badge.className = 'label ' + (isOn ? 'label-success' : 'label-danger');
                badge.textContent = isOn ? 'Online' : 'Offline';
            }
            var grid = card.querySelector('.sub-meta-grid');
            if (grid) {
                grid.className = 'row';
                grid.style.marginBottom = '12px';
                var items = grid.querySelectorAll('.sub-meta-item');
                for (var i = 0; i < items.length; i++) {
                    items[i].className = 'col-xs-6 col-sm-3';
                    items[i].style.marginBottom = '8px';
                    var lblEl = items[i].querySelector('.sub-meta-item-label');
                    if (lblEl) { lblEl.className = 'text-muted'; lblEl.style.cssText = 'display:block;font-size:11px;text-transform:uppercase;'; }
                    var valEl = items[i].querySelector('.sub-meta-item-value');
                    if (valEl) { valEl.style.cssText = (valEl.style.cssText || '') + ';display:block;font-weight:600;font-size:13px;'; }
                }
            }
            var acts = card.querySelector('.sub-actions');
            if (acts) { acts.className = 'text-right'; acts.style.marginTop = '12px'; }
            var rightCol = document.querySelector('.content .row > .col-sm-8, .content .row > .col-md-8, .row > .col-sm-8, .row > .col-md-8');
            if (rightCol) {
                rightCol.insertBefore(card, rightCol.firstChild);
            } else {
                var content = document.querySelector('.content');
                if (content) content.insertBefore(card, content.firstChild);
            }
        }
        card.style.display = '';

        var rBtn = document.getElementById('du-cv-refresh-btn');
        if (rBtn) {
            rBtn.addEventListener('click', function() {
                rBtn.disabled = true;
                var ic = rBtn.querySelector('i');
                if (ic) ic.classList.add('fa-spin');
                fetch(cfg.statusUrl + '&router_id=' + encodeURIComponent(cfg.routerId) + '&username=' + encodeURIComponent(cfg.username) + '&service=all', { credentials: 'same-origin' })
                    .then(function(r) { return r.json(); })
                    .then(function(d) {
                        if (!d || d.status !== 'success') return;
                        var b = document.getElementById('du-cv-badge');
                        var ul = document.getElementById('du-cv-uptime-label');
                        if (b) {
                            if (isLegacy) {
                                b.className = 'label ' + (d.online ? 'label-success' : 'label-danger');
                                b.textContent = d.online ? 'Online' : 'Offline';
                            } else {
                                b.className = 'c-badge ' + (d.online ? 'c-badge-success' : 'c-badge-danger');
                                b.innerHTML = '<span class="c-dot ' + (d.online ? 'c-dot-success' : 'c-dot-danger') + '"></span> ' + (d.online ? 'Online' : 'Offline');
                            }
                        }
                        if (ul) ul.textContent = d.online ? 'Uptime' : 'Last Session';
                        if (d.ip) document.getElementById('du-cv-ip').textContent = d.ip;
                        if (d.mac) document.getElementById('du-cv-mac').textContent = d.mac;
                        if (d.uptime) document.getElementById('du-cv-uptime').textContent = d.uptime;
                        if (d.total) document.getElementById('du-cv-session').textContent = d.total;
                        if (d.service) cfg.service = d.service;
                        if (tBtn) {
                            tBtn.disabled = !d.online;
                            tBtn.title = d.online ? '' : 'User is offline';
                        }
                        if (!d.online && tRunning) {
                            stopT('User is offline');
                        }
                    })
                    .catch(function() {})
                    .finally(function() {
                        rBtn.disabled = false;
                        if (ic) ic.classList.remove('fa-spin');
                    });
            });
        }

        var tBtn = document.getElementById('du-cv-traffic-btn');
        var tBox = document.getElementById('du-cv-traffic-box');
        var tStop = document.getElementById('du-cv-tstop');
        var tTimer = null, tRunning = false, tEnd = 0, tChart = null, dl = [], ul = [], lbl = [];

        function stopT(msg) {
            tRunning = false;
            clearTimeout(tTimer);
            var st = document.getElementById('du-cv-tstate');
            if (st) st.textContent = msg || 'Stopped';
            if (tBtn) tBtn.innerHTML = '<i class="fa fa-tachometer"></i> Live Traffic';
        }

        function formatBps(bps) {
            if (!bps || bps <= 0) return '0 bps';
            if (bps >= 1000000000) return (bps / 1000000000).toFixed(1) + ' Gbps';
            if (bps >= 1000000) return (bps / 1000000).toFixed(1) + ' Mbps';
            if (bps >= 1000) return (bps / 1000).toFixed(1) + ' kbps';
            return Math.round(bps) + ' bps';
        }

        function ensureChart() {
            if (tChart) return;
            if (typeof Chart === 'undefined') {
                var st = document.getElementById('du-cv-tstate');
                if (st) st.textContent = 'Chart.js not loaded';
                return;
            }
            var cv = document.getElementById('du-cv-chart');
            if (!cv) return;
            tChart = new Chart(cv.getContext('2d'), {
                type: 'line',
                data: {
                    labels: lbl,
                    datasets: [
                        { label: 'Download', data: dl, borderColor: '#2563eb', backgroundColor: '#2563eb', fill: false, tension: 0.15, borderWidth: 1.75, pointRadius: 0, pointHoverRadius: 4 },
                        { label: 'Upload', data: ul, borderColor: '#ea580c', backgroundColor: '#ea580c', fill: false, tension: 0.15, borderWidth: 1.75, pointRadius: 0, pointHoverRadius: 4 }
                    ]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    animation: false,
                    layout: { padding: { left: 0, right: 10, top: 4, bottom: 0 } },
                    interaction: { mode: 'index', intersect: false },
                    plugins: {
                        legend: {
                            display: true,
                            position: 'top',
                            align: 'end',
                            labels: { boxWidth: 14, boxHeight: 2, font: { size: 11 }, color: '#475569', padding: 8 }
                        },
                        tooltip: {
                            callbacks: {
                                label: function(c) { return c.dataset.label + ': ' + formatBps(c.raw); }
                            }
                        }
                    },
                    scales: {
                        x: { afterFit: function(axis) { axis.height = 22; }, grid: { display: false, drawBorder: false }, ticks: { maxRotation: 0, minRotation: 0, autoSkip: true, maxTicksLimit: 4, font: { size: 10 }, color: '#94a3b8' } },
                        y: { beginAtZero: true, suggestedMax: 1000, afterFit: function(axis) { axis.width = 64; }, grid: { color: '#f1f5f9', drawBorder: false }, ticks: { maxTicksLimit: 3, font: { size: 10 }, color: '#64748b', callback: function(v) { return formatBps(v); } } }
                    }
                }
            });
        }

        function pollT() {
            if (!tRunning) return;
            if (Date.now() >= tEnd) { stopT('Paused (30s limit)'); return; }
            fetch(cfg.trafficUrl + '&router_id=' + encodeURIComponent(cfg.routerId) + '&username=' + encodeURIComponent(cfg.username) + '&service=' + encodeURIComponent(cfg.service), { credentials: 'same-origin' })
                .then(function(r) { return r.json(); })
                .then(function(d) {
                    if (!tRunning) return;
                    if (d && d.status === 'success') {
                        if (!d.online) {
                            stopT('User is offline');
                            if (tBtn) { tBtn.disabled = true; tBtn.title = 'User is offline'; }
                            return;
                        }
                        document.getElementById('du-cv-dl').textContent = d.download_fmt || '0 bps';
                        document.getElementById('du-cv-ul').textContent = d.upload_fmt || '0 bps';
                        document.getElementById('du-cv-tstate').textContent = 'Live';
                        dl.push(parseFloat(d.download_bps) || 0);
                        ul.push(parseFloat(d.upload_bps) || 0);
                        lbl.push(new Date().toLocaleTimeString([], { hour12: false }));
                        if (dl.length > 60) { dl.shift(); ul.shift(); lbl.shift(); }
                        if (tChart) tChart.update('none');
                        if (d.poll_ms) cfg.pollMs = parseInt(d.poll_ms, 10) || cfg.pollMs;
                    } else {
                        stopT((d && d.message) || 'Offline');
                        return;
                    }
                    if (tRunning) tTimer = setTimeout(pollT, cfg.pollMs);
                })
                .catch(function() { stopT('Error'); });
        }

        if (tBtn && tBox) {
            tBtn.addEventListener('click', function() {
                if (tRunning) { stopT('Stopped'); return; }
                tBox.style.display = 'block';
                ensureChart();
                tRunning = true;
                tEnd = Date.now() + 30000;
                tBtn.innerHTML = '<i class="fa fa-stop"></i> Stop Traffic';
                document.getElementById('du-cv-tstate').textContent = 'Connecting...';
                pollT();
            });
        }
        if (tStop) {
            tStop.addEventListener('click', function() { stopT('Stopped'); });
        }
    }
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', mount);
    } else {
        mount();
    }
})();
</script>
