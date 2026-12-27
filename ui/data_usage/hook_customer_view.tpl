<div class="box box-primary" id="du-customer-connection-card" style="display:none;">
    <div class="box-header with-border">
        <h3 class="box-title"><i class="fa fa-plug text-primary" aria-hidden="true"></i> Connection Details</h3>
        <div class="box-tools pull-right">
            <span id="du-cv-badge" class="label {if $duConn.online}label-success{else}label-danger{/if}">
                {if $duConn.online}Online{else}Offline{/if}
            </span>
        </div>
    </div>
    <div class="box-body">
        <p class="text-muted"><strong>{$duConn.subTitle|escape}</strong></p>
        <div class="row">
            <div class="col-xs-6 col-sm-3">
                <small class="text-muted text-uppercase">IP Address</small>
                <div id="du-cv-ip"><strong>{$duConn.ip|escape}</strong></div>
            </div>
            <div class="col-xs-6 col-sm-3">
                <small class="text-muted text-uppercase">MAC Address</small>
                <div id="du-cv-mac"><strong>{$duConn.mac|escape}</strong></div>
            </div>
            <div class="col-xs-6 col-sm-3">
                <small id="du-cv-uptime-label" class="text-muted text-uppercase">{if $duConn.online}Uptime{else}Last Session{/if}</small>
                <div id="du-cv-uptime"><strong>{$duConn.uptime|escape}</strong></div>
            </div>
            <div class="col-xs-6 col-sm-3">
                <small class="text-muted text-uppercase">Session Usage</small>
                <div id="du-cv-session"><strong>{$duConn.sessTotalFmt|escape}</strong></div>
            </div>
        </div>
        <div id="du-cv-traffic-box" style="display:none;">
            <hr>
            <div class="clearfix" style="margin-bottom:6px;">
                <button type="button" id="du-cv-leg-dl" class="btn btn-xs btn-link" aria-pressed="true" style="color:inherit;text-decoration:none;padding:0 4px 0 0;"><span style="display:inline-block;width:10px;height:2px;background:#2563eb;vertical-align:middle;margin-right:4px;"></span>Download <strong id="du-cv-dl">0 bps</strong></button>
                <button type="button" id="du-cv-leg-ul" class="btn btn-xs btn-link" aria-pressed="true" style="color:inherit;text-decoration:none;padding:0 4px;"><span style="display:inline-block;width:10px;height:2px;background:#16a34a;vertical-align:middle;margin-right:4px;"></span>Upload <strong id="du-cv-ul">0 bps</strong></button>
                <small id="du-cv-tstate" class="text-muted pull-right"></small>
            </div>
            <div id="du-cv-svg-plot" style="position:relative;width:100%;height:140px;touch-action:none;"></div>
        </div>
    </div>
    <div class="box-footer">
        <div class="row" style="margin-left:-3px;margin-right:-3px;margin-bottom:-6px;">
            {if $duConn.routerId > 0}
                <div class="col-xs-6 col-sm-3" style="padding-left:3px;padding-right:3px;margin-bottom:6px;">
                    <button type="button" id="du-cv-refresh-btn" class="btn btn-sm btn-default btn-block">
                        <i class="fa fa-refresh" aria-hidden="true"></i> Refresh
                    </button>
                </div>
                <div class="col-xs-6 col-sm-3" style="padding-left:3px;padding-right:3px;margin-bottom:6px;">
                    <button type="button" id="du-cv-traffic-btn" class="btn btn-sm btn-info btn-block"{if !$duConn.online} disabled title="User is offline"{/if}>
                        <i class="fa fa-tachometer" aria-hidden="true"></i> Traffic
                    </button>
                </div>
                <div class="col-xs-6 col-sm-3" style="padding-left:3px;padding-right:3px;margin-bottom:6px;">
                    <form id="du-cv-disconnect-form" method="POST" action="{$duConn.disconnectUrl|escape}" style="margin:0;">
                        <input type="hidden" name="csrf_token" value="{$duConn.csrfToken|escape}">
                        <input type="hidden" name="session_id" id="du-cv-dc-sid" value="{$duConn.sessionId|escape}">
                        <input type="hidden" name="router_id" value="{$duConn.routerId}">
                        <input type="hidden" name="username" value="{$duConn.username|escape}">
                        <input type="hidden" name="customer_id" value="{$duConn.customerId}">
                        <input type="hidden" name="redirect_to" value="customer_view">
                        <button type="button" id="du-cv-disconnect-btn" class="btn btn-sm btn-danger btn-block"{if !$duConn.online} disabled title="User is offline"{/if}>
                            <i class="fa fa-power-off" aria-hidden="true"></i> Disconnect
                        </button>
                    </form>
                </div>
            {/if}
            <div class="{if $duConn.routerId > 0}col-xs-6 col-sm-3{else}col-xs-12{/if}" style="padding-left:3px;padding-right:3px;margin-bottom:6px;">
                <a href="{$duConn.detailsUrl|escape}" class="btn btn-sm btn-primary btn-block">
                    <i class="fa fa-line-chart" aria-hidden="true"></i> Details
                </a>
            </div>
        </div>
    </div>
</div>
{include file="data_usage/_chart.tpl"}
<script>
var duConnCfg = {$duConnCfg};
{literal}
(function() {
    var cfg = duConnCfg;
    function mount() {
        var card = document.getElementById('du-customer-connection-card');
        if (!card) return;
        var rightCol = document.querySelector('.content .row > .col-sm-8, .content .row > .col-md-8, .row > .col-sm-8, .row > .col-md-8');
        if (rightCol) {
            rightCol.insertBefore(card, rightCol.firstChild);
        } else {
            var content = document.querySelector('.content');
            if (content) content.insertBefore(card, content.firstChild);
        }
        card.style.display = '';

        var rBtn = document.getElementById('du-cv-refresh-btn');
        var tBtn = document.getElementById('du-cv-traffic-btn');
        var dBtn = document.getElementById('du-cv-disconnect-btn');
        var dForm = document.getElementById('du-cv-disconnect-form');
        var dSid = document.getElementById('du-cv-dc-sid');
        var tBox = document.getElementById('du-cv-traffic-box');
        var tTimer = null, tRunning = false, tEnd = 0, dl = [], ul = [], lbl = [], showDl = true, showUl = true;
        var legDl = document.getElementById('du-cv-leg-dl');
        var legUl = document.getElementById('du-cv-leg-ul');
        if (legDl) legDl.addEventListener('click', function() {
            if (showDl && !showUl) return;
            showDl = !showDl;
            legDl.style.opacity = showDl ? '1' : '0.4';
            legDl.style.textDecoration = showDl ? 'none' : 'line-through';
            legDl.setAttribute('aria-pressed', showDl ? 'true' : 'false');
            renderSvgChart();
        });
        if (legUl) legUl.addEventListener('click', function() {
            if (showUl && !showDl) return;
            showUl = !showUl;
            legUl.style.opacity = showUl ? '1' : '0.4';
            legUl.style.textDecoration = showUl ? 'none' : 'line-through';
            legUl.setAttribute('aria-pressed', showUl ? 'true' : 'false');
            renderSvgChart();
        });

        if (dBtn && dForm) {
            dBtn.addEventListener('click', function() {
                if (typeof Swal !== 'undefined') {
                    Swal.fire({
                        title: 'Disconnect User?',
                        text: 'Disconnect "' + cfg.username + '" from the router?',
                        icon: 'warning',
                        showCancelButton: true,
                        confirmButtonColor: '#dd4b39',
                        focusCancel: true,
                        confirmButtonText: 'Disconnect'
                    }).then(function(result) {
                        if (result.isConfirmed) dForm.submit();
                    });
                } else if (confirm('Disconnect "' + cfg.username + '" from the router?')) {
                    dForm.submit();
                }
            });
        }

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
                        var uLabel = document.getElementById('du-cv-uptime-label');
                        if (b) {
                            b.className = 'label ' + (d.online ? 'label-success' : 'label-danger');
                            b.textContent = d.online ? 'Online' : 'Offline';
                        }
                        if (uLabel) uLabel.textContent = d.online ? 'Uptime' : 'Last Session';
                        if (d.ip) document.getElementById('du-cv-ip').innerHTML = '<strong>' + d.ip + '</strong>';
                        if (d.mac) document.getElementById('du-cv-mac').innerHTML = '<strong>' + d.mac + '</strong>';
                        if (d.uptime) document.getElementById('du-cv-uptime').innerHTML = '<strong>' + d.uptime + '</strong>';
                        if (d.total) document.getElementById('du-cv-session').innerHTML = '<strong>' + d.total + '</strong>';
                        if (d.session_id && dSid) dSid.value = d.session_id;
                        if (d.service) cfg.service = d.service;
                        if (tBtn) {
                            tBtn.disabled = !d.online;
                            tBtn.title = d.online ? '' : 'User is offline';
                        }
                        if (dBtn) {
                            dBtn.disabled = !d.online;
                            dBtn.title = d.online ? '' : 'User is offline';
                        }
                        if (!d.online && tRunning) stopT('User is offline');
                    })
                    .catch(function() {})
                    .finally(function() {
                        rBtn.disabled = false;
                        if (ic) ic.classList.remove('fa-spin');
                    });
            });
        }

        function stopT(msg) {
            tRunning = false;
            clearTimeout(tTimer);
            var st = document.getElementById('du-cv-tstate');
            if (st) st.textContent = msg || 'Stopped';
            if (tBtn) tBtn.innerHTML = '<i class="fa fa-tachometer" aria-hidden="true"></i> Traffic';
        }

        function formatBps(bps) {
            if (!bps || bps <= 0) return '0 bps';
            if (bps >= 1000000000) return (bps / 1000000000).toFixed(1) + ' Gbps';
            if (bps >= 1000000) return (bps / 1000000).toFixed(1) + ' Mbps';
            if (bps >= 1000) return (bps / 1000).toFixed(1) + ' Kbps';
            return Math.round(bps) + ' bps';
        }

        function renderSvgChart() {
            duRenderAreaChart(document.getElementById('du-cv-svg-plot'), {
                labels: lbl,
                dl: dl,
                ul: ul,
                showDl: showDl,
                showUl: showUl,
                fmt: formatBps,
                minTop: 1000,
                gradPrefix: 'du_cvgrad',
                height: 140,
                padL: 62,
                fallbackWidth: 480,
                rightAnchorSlots: 60,
                startLabel: duWindowLabel(60, cfg.pollMs || 1000),
                endLabel: 'now'
            });
        }

        function ensureChart() {
            renderSvgChart();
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
                        renderSvgChart();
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
                tBtn.innerHTML = '<i class="fa fa-stop" aria-hidden="true"></i> Stop';
                document.getElementById('du-cv-tstate').textContent = 'Connecting...';
                pollT();
            });
        }
    }
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', mount);
    } else {
        mount();
    }
})();
{/literal}</script>
