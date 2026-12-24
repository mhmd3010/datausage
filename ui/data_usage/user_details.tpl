{include file="sections/header.tpl"}

<div class="du-wrap">
    {include file="data_usage/_nav.tpl" duTab="dashboard" duPageTitle="User Details" duBackUrl="{if $targetRouter}{$_url}plugin/data_usage_admin&router={$targetRouter->id}{else}{$_url}plugin/data_usage_admin{/if}"}

    <div class="row">
        <div class="col-sm-6 col-xs-12">
            <div class="small-box bg-purple">
                <div class="inner">
                    <h4 class="text-bold du-num">{$allTimeBytesFmt}</h4>
                    <p>All-Time Usage</p>
                </div>
                <div class="icon"><i class="ion ion-stats-bars" aria-hidden="true"></i></div>
                <span class="small-box-footer">Total Tracked Data</span>
            </div>
        </div>
        <div class="col-sm-6 col-xs-12">
            <div class="small-box bg-aqua">
                <div class="inner">
                    <h4 class="text-bold du-num">{$monthlyBytesFmt}</h4>
                    <p>{$currentMonthName}</p>
                </div>
                <div class="icon"><i class="ion ion-calendar" aria-hidden="true"></i></div>
                <span class="small-box-footer">This Month</span>
            </div>
        </div>
    </div>

    <div class="box box-primary">
        <div class="box-header with-border">
            <h3 class="box-title">Usage History</h3>
            <div class="box-tools pull-right">
                <div class="btn-group btn-group-xs" id="du_hist_range_group">
                    <button type="button" class="btn btn-default" data-range="24h" aria-pressed="false">24h</button>
                    <button type="button" class="btn btn-default" data-range="7d" aria-pressed="false">7d</button>
                    <button type="button" class="btn btn-primary active" data-range="30d" aria-pressed="true">30d</button>
                    <button type="button" class="btn btn-default" data-range="1y" aria-pressed="false">1y</button>
                </div>
            </div>
        </div>
        <div class="box-body">
            <div class="du-num" style="display:flex;justify-content:flex-end;gap:12px;margin-bottom:6px;">
                <button type="button" id="du_hleg_dl" class="btn btn-xs btn-link" aria-pressed="true" onclick="duToggleHistSeries('dl')" style="color:inherit;text-decoration:none;padding:0;"><span style="display:inline-block;width:10px;height:2px;background:#2563eb;vertical-align:middle;margin-right:4px;"></span>Download</button>
                <button type="button" id="du_hleg_ul" class="btn btn-xs btn-link" aria-pressed="true" onclick="duToggleHistSeries('ul')" style="color:inherit;text-decoration:none;padding:0;"><span style="display:inline-block;width:10px;height:2px;background:#16a34a;vertical-align:middle;margin-right:4px;"></span>Upload</button>
            </div>
            <div id="du_hist_svg_plot" style="position:relative;width:100%;height:190px;touch-action:none;"></div>
            <div style="margin-top:8px;display:flex;flex-direction:column;gap:2px;">
                <small class="text-muted du-num"><span style="display:inline-block;width:8px;height:2px;background:#2563eb;vertical-align:middle;margin-right:4px;"></span><span id="du_hist_dl_stats">Total: 0 B | Avg: 0 B | Max: 0 B</span></small>
                <small class="text-muted du-num"><span style="display:inline-block;width:8px;height:2px;background:#16a34a;vertical-align:middle;margin-right:4px;"></span><span id="du_hist_ul_stats">Total: 0 B | Avg: 0 B | Max: 0 B</span></small>
            </div>
        </div>
    </div>

    <div class="box box-primary">
        <div class="box-header with-border">
            <h3 class="box-title">Recent Sessions (Last 100)</h3>
            <div class="box-tools pull-right">
                {if !empty($routers) && count($routers) > 0}
                    <button type="button" class="btn btn-xs btn-default" onclick="checkLiveStatus('{$username|escape:'javascript'}', '{$userRouterId}', 'all', this)">
                        <i class="fa fa-refresh" aria-hidden="true"></i> Refresh
                    </button>
                    <button type="button" id="du_user_traffic_btn" class="btn btn-xs btn-info"{if empty($activeSessionId)} disabled title="User is offline"{/if} onclick="openTrafficModal('{$username|escape:'javascript'}', '{$userRouterId}', '{$userService|escape:'javascript'}')">
                        <i class="fa fa-line-chart" aria-hidden="true"></i> Traffic
                    </button>
                {/if}
                {if !empty($activeSessionId)}
                    <button type="button" class="btn btn-xs btn-danger" onclick="disconnectUser('{$activeSessionId|escape:'javascript'}', '{$activeRouterId}', '{$username|escape:'javascript'}')">
                        <i class="fa fa-power-off" aria-hidden="true"></i> Disconnect
                    </button>
                {/if}
            </div>
        </div>
        <div class="box-body">
            <div class="table-responsive">
                <table class="table table-bordered table-striped table-hover du-table">
                    <thead>
                        <tr>
                            <th>Session ID</th>
                            <th>Service</th>
                            <th>Router</th>
                            <th>IP / MAC</th>
                            <th>Status</th>
                            <th>Start Time</th>
                            <th>Closed Time</th>
                            <th>Duration</th>
                            <th>Upload</th>
                            <th>Download</th>
                            <th>Total</th>
                            <th>Close Reason</th>
                        </tr>
                    </thead>
                    <tbody>
                        {foreach $sessions as $s}
                            <tr>
                                <td class="du-mono">{$s['session_id']|escape}</td>
                                <td>
                                    {if $s['service'] == 'PPPoE'}
                                        <span class="label label-primary">PPPoE</span>
                                    {else}
                                        <span class="label label-warning">{$s['service']|escape}</span>
                                    {/if}
                                </td>
                                <td>{$s['router_name']|escape}</td>
                                <td class="col-ip-mac">
                                    <span class="du-mono">{$s['ip_address']|escape}</span>
                                    {if !empty($s['mac_address'])}
                                        <br><small class="text-muted du-mono">{$s['mac_address']|escape}</small>
                                    {/if}
                                </td>
                                <td class="col-status">
                                    {if $s['status'] == 'active'}
                                        <span class="label label-success">Online</span>
                                    {else}
                                        <span class="label label-default">Closed</span>
                                    {/if}
                                </td>
                                <td class="du-num" data-sort="{$s['start_time']|escape}">{$s['start_time']|escape}</td>
                                <td class="du-num" data-sort="{$s['closed_time']|default:''|escape}">{$s['closed_time']|default:'-'|escape}</td>
                                <td class="col-duration du-num">{$s['duration_fmt']|escape}</td>
                                <td class="col-upload du-num" data-sort="{$s['bytes_in']}"><span class="text-info">{$s['bytes_in_fmt']|escape}</span></td>
                                <td class="col-download du-num" data-sort="{$s['bytes_out']}"><span class="text-success">{$s['bytes_out_fmt']|escape}</span></td>
                                <td class="col-total du-num" data-sort="{$s['total_bytes']}"><strong>{$s['total_bytes_fmt']|escape}</strong></td>
                                <td class="col-reason">
                                    {if !empty($s['close_reason'])}
                                        <span class="label label-danger">{$s['close_reason']|escape}</span>
                                    {else}
                                        <span class="text-muted">-</span>
                                    {/if}
                                </td>
                            </tr>
                        {foreachelse}
                            <tr>
                                <td colspan="12" class="text-center text-muted">No session history found for this user.</td>
                            </tr>
                        {/foreach}
                    </tbody>
                </table>
            </div>
            {include file="pagination.tpl"}
        </div>
    </div>

    <form id="disconnectForm" method="POST" action="{$_url}plugin/data_usage_disconnect" style="display:none;">
        <input type="hidden" name="csrf_token" value="{$csrf_token}">
        <input type="hidden" name="session_id" id="dc_session_id">
        <input type="hidden" name="router_id" id="dc_router_id">
        <input type="hidden" name="username" id="dc_username">
        <input type="hidden" name="redirect_to" value="user">
    </form>

    <div class="modal fade" id="trafficModal" tabindex="-1" role="dialog" aria-labelledby="trafficModalLabel">
        <div class="modal-dialog modal-lg" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <span id="tm_status_badge" class="label label-success pull-right" style="margin-top:2px;">Live</span>
                    <h4 class="modal-title" id="trafficModalLabel">
                        Live Traffic &ndash; <span id="tm_username">{$username|escape}</span>
                    </h4>
                </div>
                <div class="modal-body">
                    <div id="tm_error_msg" class="alert alert-warning" style="display:none;"></div>
                    <div style="display:flex;align-items:center;justify-content:space-between;gap:8px;margin-bottom:10px;">
                        <div>
                            <label for="tm_window_select" class="sr-only">Window</label>
                            <select id="tm_window_select" class="form-control input-sm" onchange="setTrafficWindow(this.value)" style="width:auto;min-height:30px;height:30px;font-size:12px;">
                                <option value="30">30 pts</option>
                                <option value="60">60 pts</option>
                                <option value="120">120 pts</option>
                                <option value="200" selected>200 pts</option>
                            </select>
                        </div>
                        <div class="du-num" style="display:flex;flex-direction:column;align-items:flex-end;gap:2px;">
                            <button type="button" id="tm_leg_dl" class="btn btn-xs btn-link" aria-pressed="true" onclick="duToggleSeries('dl')" style="color:inherit;text-decoration:none;padding:0;line-height:1.3;"><span style="display:inline-block;width:10px;height:2px;background:#2563eb;vertical-align:middle;margin-right:4px;"></span>Down <strong id="tm_download_rate">0 bps</strong></button>
                            <button type="button" id="tm_leg_ul" class="btn btn-xs btn-link" aria-pressed="true" onclick="duToggleSeries('ul')" style="color:inherit;text-decoration:none;padding:0;line-height:1.3;"><span style="display:inline-block;width:10px;height:2px;background:#16a34a;vertical-align:middle;margin-right:4px;"></span>Up <strong id="tm_upload_rate">0 bps</strong></button>
                        </div>
                    </div>
                    <div id="tm_svg_plot" style="position:relative;width:100%;height:190px;touch-action:none;"></div>
                    <div style="margin-top:10px;display:flex;flex-direction:column;gap:2px;">
                        <small class="text-muted du-num"><span style="display:inline-block;width:8px;height:2px;background:#2563eb;vertical-align:middle;margin-right:4px;"></span><span id="tm_download_stats">Min: 0 bps | Avg: 0 bps | Max: 0 bps</span></small>
                        <small class="text-muted du-num"><span style="display:inline-block;width:8px;height:2px;background:#16a34a;vertical-align:middle;margin-right:4px;"></span><span id="tm_upload_stats">Min: 0 bps | Avg: 0 bps | Max: 0 bps</span></small>
                    </div>
                </div>
                <div class="modal-footer du-tm-footer">
                    <button type="button" class="btn btn-sm btn-default pull-left" onclick="clearTrafficChart()">Clear</button>
                    <button type="button" id="tm_resume_btn" class="btn btn-sm btn-primary" onclick="restartTrafficPolling()">Restart</button>
                    <button type="button" class="btn btn-sm btn-default" data-dismiss="modal">Close</button>
                </div>
            </div>
        </div>
    </div>
</div>

{include file="sections/footer.tpl"}

<script>
var duUserUrls = {
    liveStatus: '{$_url}plugin/data_usage_live_status',
    liveTraffic: '{$_url}plugin/data_usage_live_traffic'
};
var tmPollMs = parseInt('{$trafficPollMs|default:1000}', 10) || 1000;
var duUsageCharts = {$usageChartsJson};
var duHistState = { range: '30d', showDl: true, showUl: true };
{literal}
function duFmtBytes(b) {
    b = Number(b) || 0;
    if (b <= 0) return '0 B';
    var u = ['B', 'KB', 'MB', 'GB', 'TB'], i = 0;
    while (b >= 1024 && i < u.length - 1) { b /= 1024; i++; }
    return (i === 0 ? Math.round(b) : b.toFixed(2)) + ' ' + u[i];
}

function duToggleHistSeries(key) {
    if (key === 'dl') {
        if (duHistState.showDl && !duHistState.showUl) return;
        duHistState.showDl = !duHistState.showDl;
    } else if (key === 'ul') {
        if (duHistState.showUl && !duHistState.showDl) return;
        duHistState.showUl = !duHistState.showUl;
    }
    var ld = document.getElementById('du_hleg_dl');
    var lu = document.getElementById('du_hleg_ul');
    if (ld) { ld.style.opacity = duHistState.showDl ? '1' : '0.4'; ld.style.textDecoration = duHistState.showDl ? 'none' : 'line-through'; ld.setAttribute('aria-pressed', duHistState.showDl ? 'true' : 'false'); }
    if (lu) { lu.style.opacity = duHistState.showUl ? '1' : '0.4'; lu.style.textDecoration = duHistState.showUl ? 'none' : 'line-through'; lu.setAttribute('aria-pressed', duHistState.showUl ? 'true' : 'false'); }
    duRenderHistoryChart();
}

function duRenderHistoryChart() {
    var container = document.getElementById('du_hist_svg_plot');
    var data = duUsageCharts && duUsageCharts[duHistState.range];
    if (!container || !data) return;

    var labels = data.labels || [], dlArr = data.dl || [], ulArr = data.ul || [];
    var n = dlArr.length;
    var showDl = duHistState.showDl, showUl = duHistState.showUl;
    var dlSum = 0, dlMax = 0, ulSum = 0, ulMax = 0;
    for (var i = 0; i < n; i++) {
        dlSum += dlArr[i]; if (dlArr[i] > dlMax) dlMax = dlArr[i];
        ulSum += ulArr[i]; if (ulArr[i] > ulMax) ulMax = ulArr[i];
    }
    var dlStats = document.getElementById('du_hist_dl_stats');
    var ulStats = document.getElementById('du_hist_ul_stats');
    if (dlStats) dlStats.textContent = 'Total: ' + duFmtBytes(dlSum) + ' | Avg: ' + duFmtBytes(n ? dlSum / n : 0) + ' | Max: ' + duFmtBytes(dlMax);
    if (ulStats) ulStats.textContent = 'Total: ' + duFmtBytes(ulSum) + ' | Avg: ' + duFmtBytes(n ? ulSum / n : 0) + ' | Max: ' + duFmtBytes(ulMax);

    var W = Math.max(240, container.clientWidth || 560);
    var H = 190, padL = 68, padR = 10, padT = 10, padB = 22;
    var plotW = W - padL - padR, plotH = H - padT - padB;
    var maxVal = Math.max(showDl ? dlMax : 0, showUl ? ulMax : 0);
    var top = duNiceMax(maxVal || 1024);
    var X = function(idx) { return n <= 1 ? padL + plotW / 2 : padL + (idx / (n - 1)) * plotW; };
    var Y = function(v) { return padT + plotH - (Math.min(top, Math.max(0, v)) / top) * plotH; };

    var svg = '<svg viewBox="0 0 ' + W + ' ' + H + '" width="100%" height="' + H + '" style="display:block;overflow:visible;">'
        + '<defs>'
        + '<linearGradient id="du_hgrad_dl" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#2563eb" stop-opacity="0.24"/><stop offset="100%" stop-color="#2563eb" stop-opacity="0.02"/></linearGradient>'
        + '<linearGradient id="du_hgrad_ul" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#16a34a" stop-opacity="0.24"/><stop offset="100%" stop-color="#16a34a" stop-opacity="0.02"/></linearGradient>'
        + '</defs>';
    [0, 0.5, 1].forEach(function(f) {
        var y = Y(top * f).toFixed(1);
        svg += '<line x1="' + padL + '" x2="' + (W - padR) + '" y1="' + y + '" y2="' + y + '" stroke="rgba(128,128,128,0.18)" stroke-width="1"></line>';
        svg += '<text x="' + (padL - 8) + '" y="' + (parseFloat(y) + 4) + '" text-anchor="end" fill="currentColor" opacity="0.65" font-size="11">' + duFmtBytes(top * f) + '</text>';
    });
    svg += '<text x="' + padL + '" y="' + (H - 4) + '" text-anchor="start" fill="currentColor" opacity="0.65" font-size="11">' + (data.start || '') + '</text>';
    svg += '<text x="' + (W - padR) + '" y="' + (H - 4) + '" text-anchor="end" fill="currentColor" opacity="0.65" font-size="11">' + (data.end || '') + '</text>';

    var smoothPath = function(arr) {
        if (arr.length === 0) return '';
        var d = 'M' + X(0).toFixed(1) + ' ' + Y(arr[0]).toFixed(1);
        for (var j = 1; j < arr.length; j++) {
            var x0 = X(j - 1), y0 = Y(arr[j - 1]), x1 = X(j), y1 = Y(arr[j]);
            var mx = ((x0 + x1) / 2).toFixed(1);
            d += ' C' + mx + ' ' + y0.toFixed(1) + ' ' + mx + ' ' + y1.toFixed(1) + ' ' + x1.toFixed(1) + ' ' + y1.toFixed(1);
        }
        return d;
    };
    var drawLine = function(arr, color, gradId) {
        if (arr.length === 0) return '';
        if (arr.length === 1) return '<circle cx="' + X(0).toFixed(1) + '" cy="' + Y(arr[0]).toFixed(1) + '" r="3.5" fill="' + color + '"></circle>';
        var lineD = smoothPath(arr);
        var baseY = Y(0).toFixed(1);
        var areaD = lineD + ' L' + X(arr.length - 1).toFixed(1) + ' ' + baseY + ' L' + X(0).toFixed(1) + ' ' + baseY + ' Z';
        return '<path d="' + areaD + '" fill="url(#' + gradId + ')"></path>'
            + '<path d="' + lineD + '" fill="none" stroke="' + color + '" stroke-width="2.25" stroke-linejoin="round" stroke-linecap="round"></path>';
    };
    if (showDl) svg += drawLine(dlArr, '#2563eb', 'du_hgrad_dl');
    if (showUl) svg += drawLine(ulArr, '#16a34a', 'du_hgrad_ul');
    svg += '<line class="du-cross" x1="0" x2="0" y1="' + padT + '" y2="' + (H - padB) + '" stroke="rgba(128,128,128,0.4)" stroke-width="1" style="display:none;"></line>';
    svg += '<circle class="du-halo-dl" cx="0" cy="0" r="9" fill="#2563eb" opacity="0.2" style="display:none;"></circle>';
    svg += '<circle class="du-dot-dl" cx="0" cy="0" r="4.5" fill="#2563eb" stroke="#fff" stroke-width="2" style="display:none;"></circle>';
    svg += '<circle class="du-halo-ul" cx="0" cy="0" r="9" fill="#16a34a" opacity="0.2" style="display:none;"></circle>';
    svg += '<circle class="du-dot-ul" cx="0" cy="0" r="4.5" fill="#16a34a" stroke="#fff" stroke-width="2" style="display:none;"></circle>';
    svg += '</svg>';
    svg += '<div class="popover du-tip" style="display:none;position:absolute;top:6px;pointer-events:none;z-index:10;padding:6px 10px;min-width:130px;font-size:12px;"></div>';
    container.innerHTML = svg;

    var cross = container.querySelector('.du-cross');
    var haloDl = container.querySelector('.du-halo-dl'), dotDl = container.querySelector('.du-dot-dl');
    var haloUl = container.querySelector('.du-halo-ul'), dotUl = container.querySelector('.du-dot-ul');
    var tip = container.querySelector('.du-tip');
    var move = function(e) {
        if (n === 0) return;
        var rect = container.getBoundingClientRect();
        var clientX = e.clientX !== undefined ? e.clientX : (e.touches && e.touches[0] ? e.touches[0].clientX : 0);
        var relX = Math.max(padL, Math.min(W - padR, (clientX - rect.left) * (W / rect.width)));
        var frac = plotW > 0 ? (relX - padL) / plotW : 0;
        var idx = n <= 1 ? 0 : Math.round(frac * (n - 1));
        var cx = X(idx);
        cross.setAttribute('x1', cx); cross.setAttribute('x2', cx); cross.style.display = '';
        if (showDl) { var dy = Y(dlArr[idx]); haloDl.setAttribute('cx', cx); haloDl.setAttribute('cy', dy); haloDl.style.display = ''; dotDl.setAttribute('cx', cx); dotDl.setAttribute('cy', dy); dotDl.style.display = ''; } else { haloDl.style.display = 'none'; dotDl.style.display = 'none'; }
        if (showUl) { var uy = Y(ulArr[idx]); haloUl.setAttribute('cx', cx); haloUl.setAttribute('cy', uy); haloUl.style.display = ''; dotUl.setAttribute('cx', cx); dotUl.setAttribute('cy', uy); dotUl.style.display = ''; } else { haloUl.style.display = 'none'; dotUl.style.display = 'none'; }
        var tipHtml = '<div class="text-muted du-num" style="margin-bottom:3px;">' + (labels[idx] || '') + '</div>';
        if (showDl) tipHtml += '<div class="du-num"><span style="display:inline-block;width:9px;height:2px;background:#2563eb;vertical-align:middle;margin-right:5px;"></span>Down <strong>' + duFmtBytes(dlArr[idx]) + '</strong></div>';
        if (showUl) tipHtml += '<div class="du-num"><span style="display:inline-block;width:9px;height:2px;background:#16a34a;vertical-align:middle;margin-right:5px;"></span>Up <strong>' + duFmtBytes(ulArr[idx]) + '</strong></div>';
        tip.innerHTML = tipHtml;
        tip.style.display = 'block';
        var pxX = (cx / W) * rect.width;
        var tw = tip.offsetWidth || 140;
        tip.style.left = ((pxX + 12 + tw > rect.width) ? Math.max(4, pxX - 12 - tw) : (pxX + 12)) + 'px';
    };
    var leave = function() {
        cross.style.display = 'none'; haloDl.style.display = 'none'; dotDl.style.display = 'none'; haloUl.style.display = 'none'; dotUl.style.display = 'none'; tip.style.display = 'none';
    };
    container.onpointermove = move;
    container.onpointerleave = leave;
    container.onpointercancel = leave;
}

$(document).ready(function() {
    duRenderHistoryChart();
    $('#du_hist_range_group button').on('click', function() {
        $('#du_hist_range_group button').removeClass('active btn-primary').addClass('btn-default').attr('aria-pressed', 'false');
        $(this).addClass('active btn-primary').removeClass('btn-default').attr('aria-pressed', 'true');
        duHistState.range = $(this).data('range');
        duRenderHistoryChart();
    });
    window.addEventListener('resize', function() {
        duRenderHistoryChart();
    });

    $('#trafficModal').on('hidden.bs.modal', function () {
        closeTrafficModal();
    });
});

function disconnectUser(sessionId, routerId, username) {
    var submit = function() {
        document.getElementById('dc_session_id').value = sessionId;
        document.getElementById('dc_router_id').value = routerId;
        document.getElementById('dc_username').value = username;
        document.getElementById('disconnectForm').submit();
    };
    if (typeof Swal === 'undefined') {
        if (confirm('Disconnect active session for "' + username + '"?')) submit();
        return;
    }
    Swal.fire({
        title: 'Disconnect User?',
        text: 'Disconnect active session for "' + username + '"?',
        icon: 'warning',
        showCancelButton: true,
        confirmButtonText: 'Disconnect'
    }).then(function(result) {
        if (result.isConfirmed) submit();
    });
}

function checkLiveStatus(username, routerId, service, btn) {
    var $btn = $(btn);
    var origHtml = $btn.html();
    $btn.html('<i class="fa fa-spinner fa-spin" aria-hidden="true"></i> Refreshing...').prop('disabled', true);

    $.ajax({
        url: duUserUrls.liveStatus,
        type: 'POST',
        data: { username: username, router_id: routerId, service: service },
        dataType: 'json',
        success: function(res) {
            $btn.html(origHtml).prop('disabled', false);
            if (res.status !== 'success') {
                if (typeof Swal !== 'undefined') {
                    Swal.fire({ icon: 'error', title: 'Status Check', text: res.message || 'Failed to query live status' });
                }
                return;
            }
            var tBtn = document.getElementById('du_user_traffic_btn');
            if (tBtn) {
                tBtn.disabled = !res.online;
                tBtn.title = res.online ? '' : 'User is offline';
            }
            var $activeRow = $('.du-table tbody tr:has(.label-success)');
            if ($activeRow.length && res.online) {
                var ipMacHtml = '<span class="du-mono">' + (res.ip || '-') + '</span>';
                if (res.mac) {
                    ipMacHtml += '<br><small class="text-muted du-mono">' + res.mac + '</small>';
                }
                $activeRow.find('.col-ip-mac').html(ipMacHtml);
                $activeRow.find('.col-duration').text(res.uptime || '-');
                $activeRow.find('.col-upload').html('<span class="text-info du-num">' + res.upload + '</span>');
                $activeRow.find('.col-download').html('<span class="text-success du-num">' + res.download + '</span>');
                $activeRow.find('.col-total').html('<strong class="du-num">' + res.total + '</strong>');
                $activeRow.addClass('success');
                setTimeout(function() { $activeRow.removeClass('success'); }, 1200);
            } else if ($activeRow.length && !res.online) {
                $activeRow.find('.col-status').html('<span class="label label-default">Closed</span>');
                $activeRow.find('.col-reason').html('<span class="label label-danger">' + (res.last_disconnect_reason || 'Offline') + '</span>');
                $activeRow.addClass('warning');
                setTimeout(function() { $activeRow.removeClass('warning'); }, 1200);
            } else {
                location.reload();
            }
        },
        error: function() {
            $btn.html(origHtml).prop('disabled', false);
            if (typeof Swal !== 'undefined') {
                Swal.fire({ icon: 'error', title: 'Connection Error', text: 'Failed to query router API.' });
            }
        }
    });
}

var tmState = {
    isOpen: false,
    isPaused: false,
    isFetching: false,
    username: '',
    routerId: 0,
    service: 'PPPoE',
    endTime: 0,
    pollTimeout: null,
    chart: null,
    downloadHistory: [],
    uploadHistory: [],
    timeLabels: [],
    maxPoints: 200,
    showDl: true,
    showUl: true
};

function duToggleSeries(key) {
    if (key === 'dl') {
        if (tmState.showDl && !tmState.showUl) return;
        tmState.showDl = !tmState.showDl;
    } else if (key === 'ul') {
        if (tmState.showUl && !tmState.showDl) return;
        tmState.showUl = !tmState.showUl;
    }
    var ld = document.getElementById('tm_leg_dl');
    var lu = document.getElementById('tm_leg_ul');
    if (ld) { ld.style.opacity = tmState.showDl ? '1' : '0.4'; ld.style.textDecoration = tmState.showDl ? 'none' : 'line-through'; ld.setAttribute('aria-pressed', tmState.showDl ? 'true' : 'false'); }
    if (lu) { lu.style.opacity = tmState.showUl ? '1' : '0.4'; lu.style.textDecoration = tmState.showUl ? 'none' : 'line-through'; lu.setAttribute('aria-pressed', tmState.showUl ? 'true' : 'false'); }
    updateChartData();
}

function openTrafficModal(username, routerId, service) {
    tmState.username = username;
    tmState.routerId = routerId;
    tmState.service = service || 'PPPoE';
    tmState.isOpen = true;
    tmState.isPaused = false;
    tmState.isFetching = false;
    tmState.downloadHistory = [];
    tmState.uploadHistory = [];
    tmState.timeLabels = [];

    $('#tm_username').text(username);
    $('#tm_error_msg').hide().text('');
    $('#tm_pause_btn').text('Pause').removeClass('btn-success').addClass('btn-warning');
    $('#tm_download_rate').text('0 bps');
    $('#tm_upload_rate').text('0 bps');
    $('#tm_download_stats').text('Min: 0 bps | Avg: 0 bps | Max: 0 bps');
    $('#tm_upload_stats').text('Min: 0 bps | Avg: 0 bps | Max: 0 bps');
    setTrafficStatusUI(true);

    $('#trafficModal').modal('show');
    setTimeout(function() {
        initChartJs();
        restartTrafficPolling();
    }, 250);
}

function closeTrafficModal() {
    tmState.isOpen = false;
    tmState.isPaused = false;
    clearTimeout(tmState.pollTimeout);
    setTrafficStatusUI(false);
}

function setTrafficWindow(pts) {
    tmState.maxPoints = parseInt(pts, 10) || 200;
    while (tmState.downloadHistory.length > tmState.maxPoints) {
        tmState.downloadHistory.shift();
        tmState.uploadHistory.shift();
        tmState.timeLabels.shift();
    }
    updateStatsSummary();
    updateChartData();
}

function toggleTrafficPause() {
    if (!tmState.isOpen) return;
    tmState.isPaused = !tmState.isPaused;
    if (tmState.isPaused) {
        clearTimeout(tmState.pollTimeout);
        $('#tm_pause_btn').text('Resume').removeClass('btn-warning').addClass('btn-success');
        setTrafficStatusUI(false, 'Paused', 'label-warning');
    } else {
        $('#tm_pause_btn').text('Pause').removeClass('btn-success').addClass('btn-warning');
        if (Date.now() >= tmState.endTime) {
            tmState.endTime = Date.now() + 15000;
        }
        setTrafficStatusUI(true);
        pollTrafficChained();
    }
}

function clearTrafficChart() {
    tmState.downloadHistory = [];
    tmState.uploadHistory = [];
    tmState.timeLabels = [];
    $('#tm_download_rate').text('0 bps');
    $('#tm_upload_rate').text('0 bps');
    $('#tm_download_stats').text('Min: 0 bps | Avg: 0 bps | Max: 0 bps');
    $('#tm_upload_stats').text('Min: 0 bps | Avg: 0 bps | Max: 0 bps');
    updateChartData();
}

function restartTrafficPolling() {
    clearTimeout(tmState.pollTimeout);
    tmState.isOpen = true;
    tmState.isPaused = false;
    tmState.isFetching = false;
    tmState.endTime = Date.now() + 15000;
    $('#tm_error_msg').hide().text('');
    $('#tm_pause_btn').text('Pause').removeClass('btn-success').addClass('btn-warning');
    setTrafficStatusUI(true);
    pollTrafficChained();
}

function setTrafficStatusUI(isActive, labelText, badgeClass) {
    var badge = $('#tm_status_badge');
    badge.removeClass('label-success label-default label-warning label-danger');
    if (isActive) {
        badge.addClass('label-success').text('Live');
        $('#tm_download_state').text('(Live)');
        $('#tm_upload_state').text('(Live)');
        $('#tm_resume_btn').removeClass('btn-success').addClass('btn-primary');
    } else {
        var text = labelText || 'Stopped';
        badge.addClass(badgeClass || 'label-default').text(text);
        $('#tm_download_state').text('(' + text + ')');
        $('#tm_upload_state').text('(' + text + ')');
        $('#tm_resume_btn').removeClass('btn-primary').addClass('btn-success');
    }
}

function pollTrafficChained() {
    if (!tmState.isOpen || tmState.isPaused) return;
    if (Date.now() >= tmState.endTime) {
        setTrafficStatusUI(false);
        return;
    }
    if (tmState.isFetching) return;
    tmState.isFetching = true;

    $.ajax({
        url: duUserUrls.liveTraffic,
        type: 'GET',
        data: { router_id: tmState.routerId, username: tmState.username, service: tmState.service },
        dataType: 'json',
        success: function(res) {
            if (!tmState.isOpen || tmState.isPaused) return;
            if (res.status === 'success') {
                if (!res.online) {
                    $('#tm_error_msg').text('User is offline.').show();
                    setTrafficStatusUI(false, 'Offline', 'label-danger');
                    tmState.endTime = 0;
                    var tBtn = document.getElementById('du_user_traffic_btn');
                    if (tBtn) {
                        tBtn.disabled = true;
                        tBtn.title = 'User is offline';
                    }
                    return;
                }
                $('#tm_error_msg').hide().text('');
                if (res.poll_ms) tmPollMs = parseInt(res.poll_ms, 10) || tmPollMs;
                var downBps = parseFloat(res.download_bps) || 0;
                var upBps = parseFloat(res.upload_bps) || 0;
                $('#tm_download_rate').text(formatBpsJs(downBps));
                $('#tm_upload_rate').text(formatBpsJs(upBps));
                tmState.downloadHistory.push(downBps);
                tmState.uploadHistory.push(upBps);
                tmState.timeLabels.push(new Date().toLocaleTimeString([], { hour12: false }));
                while (tmState.downloadHistory.length > tmState.maxPoints) {
                    tmState.downloadHistory.shift();
                    tmState.uploadHistory.shift();
                    tmState.timeLabels.shift();
                }
                updateStatsSummary();
                updateChartData();
            } else {
                $('#tm_error_msg').text((res && res.message) || 'User offline or router unreachable.').show();
                setTrafficStatusUI(false, 'Offline', 'label-danger');
                tmState.endTime = 0;
            }
        },
        error: function() {
            if (!tmState.isOpen || tmState.isPaused) return;
            $('#tm_error_msg').text('Connection error while polling traffic.').show();
            setTrafficStatusUI(false, 'Error', 'label-danger');
        },
        complete: function() {
            tmState.isFetching = false;
            if (tmState.isOpen && !tmState.isPaused && Date.now() < tmState.endTime) {
                tmState.pollTimeout = setTimeout(pollTrafficChained, tmPollMs);
            } else if (tmState.isOpen && !tmState.isPaused && Date.now() >= tmState.endTime && $('#tm_status_badge').text() === 'Live') {
                setTrafficStatusUI(false);
            }
        }
    });
}

function updateStatsSummary() {
    if (!tmState.downloadHistory.length) return;
    var dMin = Infinity, dMax = 0, dSum = 0, uMin = Infinity, uMax = 0, uSum = 0;
    for (var i = 0; i < tmState.downloadHistory.length; i++) {
        var d = tmState.downloadHistory[i], u = tmState.uploadHistory[i];
        if (d < dMin) dMin = d;
        if (d > dMax) dMax = d;
        dSum += d;
        if (u < uMin) uMin = u;
        if (u > uMax) uMax = u;
        uSum += u;
    }
    var n = tmState.downloadHistory.length;
    $('#tm_download_stats').text('Min: ' + formatBpsJs(dMin === Infinity ? 0 : dMin) + ' | Avg: ' + formatBpsJs(dSum / n) + ' | Max: ' + formatBpsJs(dMax));
    $('#tm_upload_stats').text('Min: ' + formatBpsJs(uMin === Infinity ? 0 : uMin) + ' | Avg: ' + formatBpsJs(uSum / n) + ' | Max: ' + formatBpsJs(uMax));
}

function duNiceMax(v) {
    if (!v || v <= 0) return 1000;
    var p = Math.pow(10, Math.floor(Math.log10(v)));
    var n = v / p;
    return (n <= 1 ? 1 : n <= 2 ? 2 : n <= 5 ? 5 : 10) * p;
}

function duWindowLabel(maxPts, pollMs) {
    var secs = Math.round((maxPts * (pollMs || 1000)) / 1000);
    if (secs >= 60) return Math.round(secs / 60) + ' min ago';
    return secs + 's ago';
}

function duRenderSvgChart(container, labels, dlArr, ulArr, heightPx, maxPts, pollMs, showDl, showUl) {
    if (!container) return;
    if (showDl === undefined) showDl = true;
    if (showUl === undefined) showUl = true;
    var W = Math.max(240, container.clientWidth || 560);
    var H = heightPx || 190;
    var padL = 62, padR = 10, padT = 10, padB = 22;
    var plotW = W - padL - padR, plotH = H - padT - padB;
    var n = dlArr.length;
    var slots = Math.max(2, maxPts || 60);
    var maxVal = 0;
    for (var i = 0; i < n; i++) {
        if (showDl && dlArr[i] > maxVal) maxVal = dlArr[i];
        if (showUl && ulArr[i] > maxVal) maxVal = ulArr[i];
    }
    var top = duNiceMax(maxVal);
    var X = function(idx) {
        var slot = Math.max(0, slots - n + idx);
        return padL + (slot / (slots - 1)) * plotW;
    };
    var Y = function(v) { return padT + plotH - (Math.min(top, Math.max(0, v)) / top) * plotH; };

    var svg = '<svg viewBox="0 0 ' + W + ' ' + H + '" width="100%" height="' + H + '" style="display:block;overflow:visible;">'
        + '<defs>'
        + '<linearGradient id="du_lgrad_dl" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#2563eb" stop-opacity="0.24"/><stop offset="100%" stop-color="#2563eb" stop-opacity="0.02"/></linearGradient>'
        + '<linearGradient id="du_lgrad_ul" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#16a34a" stop-opacity="0.24"/><stop offset="100%" stop-color="#16a34a" stop-opacity="0.02"/></linearGradient>'
        + '</defs>';
    [0, 0.5, 1].forEach(function(f) {
        var y = Y(top * f).toFixed(1);
        svg += '<line x1="' + padL + '" x2="' + (W - padR) + '" y1="' + y + '" y2="' + y + '" stroke="rgba(128,128,128,0.18)" stroke-width="1"></line>';
        svg += '<text x="' + (padL - 8) + '" y="' + (parseFloat(y) + 4) + '" text-anchor="end" fill="currentColor" opacity="0.65" font-size="11">' + formatBpsJs(top * f) + '</text>';
    });
    svg += '<text x="' + padL + '" y="' + (H - 4) + '" text-anchor="start" fill="currentColor" opacity="0.65" font-size="11">' + duWindowLabel(slots, pollMs) + '</text>';
    svg += '<text x="' + (W - padR) + '" y="' + (H - 4) + '" text-anchor="end" fill="currentColor" opacity="0.65" font-size="11">now</text>';
    var smoothPath = function(arr) {
        if (arr.length === 0) return '';
        var d = 'M' + X(0).toFixed(1) + ' ' + Y(arr[0]).toFixed(1);
        for (var j = 1; j < arr.length; j++) {
            var x0 = X(j - 1), y0 = Y(arr[j - 1]), x1 = X(j), y1 = Y(arr[j]);
            var mx = ((x0 + x1) / 2).toFixed(1);
            d += ' C' + mx + ' ' + y0.toFixed(1) + ' ' + mx + ' ' + y1.toFixed(1) + ' ' + x1.toFixed(1) + ' ' + y1.toFixed(1);
        }
        return d;
    };
    var drawLine = function(arr, color, gradId) {
        if (arr.length === 0) return '';
        if (arr.length === 1) return '<circle cx="' + X(0).toFixed(1) + '" cy="' + Y(arr[0]).toFixed(1) + '" r="3.5" fill="' + color + '"></circle>';
        var lineD = smoothPath(arr);
        var baseY = Y(0).toFixed(1);
        var areaD = lineD + ' L' + X(arr.length - 1).toFixed(1) + ' ' + baseY + ' L' + X(0).toFixed(1) + ' ' + baseY + ' Z';
        return '<path d="' + areaD + '" fill="url(#' + gradId + ')"></path>'
            + '<path d="' + lineD + '" fill="none" stroke="' + color + '" stroke-width="2.25" stroke-linejoin="round" stroke-linecap="round"></path>';
    };
    if (showDl) svg += drawLine(dlArr, '#2563eb', 'du_lgrad_dl');
    if (showUl) svg += drawLine(ulArr, '#16a34a', 'du_lgrad_ul');
    svg += '<line class="du-cross" x1="0" x2="0" y1="' + padT + '" y2="' + (H - padB) + '" stroke="rgba(128,128,128,0.4)" stroke-width="1" style="display:none;"></line>';
    svg += '<circle class="du-halo-dl" cx="0" cy="0" r="9" fill="#2563eb" opacity="0.2" style="display:none;"></circle>';
    svg += '<circle class="du-dot-dl" cx="0" cy="0" r="4.5" fill="#2563eb" stroke="#fff" stroke-width="2" style="display:none;"></circle>';
    svg += '<circle class="du-halo-ul" cx="0" cy="0" r="9" fill="#16a34a" opacity="0.2" style="display:none;"></circle>';
    svg += '<circle class="du-dot-ul" cx="0" cy="0" r="4.5" fill="#16a34a" stroke="#fff" stroke-width="2" style="display:none;"></circle>';
    svg += '</svg>';
    svg += '<div class="popover du-tip" style="display:none;position:absolute;top:6px;pointer-events:none;z-index:10;padding:6px 10px;min-width:130px;font-size:12px;"></div>';
    container.innerHTML = svg;

    var cross = container.querySelector('.du-cross');
    var haloDl = container.querySelector('.du-halo-dl'), dotDl = container.querySelector('.du-dot-dl');
    var haloUl = container.querySelector('.du-halo-ul'), dotUl = container.querySelector('.du-dot-ul');
    var tip = container.querySelector('.du-tip');
    var move = function(e) {
        if (n === 0) return;
        var rect = container.getBoundingClientRect();
        var clientX = e.clientX !== undefined ? e.clientX : (e.touches && e.touches[0] ? e.touches[0].clientX : 0);
        var relX = Math.max(padL, Math.min(W - padR, (clientX - rect.left) * (W / rect.width)));
        var firstX = X(0);
        if (relX < firstX - 6) {
            cross.style.display = 'none';
            haloDl.style.display = 'none'; dotDl.style.display = 'none';
            haloUl.style.display = 'none'; dotUl.style.display = 'none';
            tip.style.display = 'none';
            return;
        }
        var frac = (W - padR - firstX) > 0 ? Math.max(0, Math.min(1, (relX - firstX) / (W - padR - firstX))) : 1;
        var idx = n <= 1 ? 0 : Math.round(frac * (n - 1));
        var cx = X(idx);
        cross.setAttribute('x1', cx);
        cross.setAttribute('x2', cx);
        cross.style.display = '';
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
        var tipHtml = '<div class="text-muted du-num" style="margin-bottom:3px;">' + (labels[idx] || '') + '</div>';
        if (showDl) tipHtml += '<div class="du-num"><span style="display:inline-block;width:9px;height:2px;background:#2563eb;vertical-align:middle;margin-right:5px;"></span>Down <strong>' + formatBpsJs(dlArr[idx]) + '</strong></div>';
        if (showUl) tipHtml += '<div class="du-num"><span style="display:inline-block;width:9px;height:2px;background:#16a34a;vertical-align:middle;margin-right:5px;"></span>Up <strong>' + formatBpsJs(ulArr[idx]) + '</strong></div>';
        tip.innerHTML = tipHtml;
        tip.style.display = 'block';
        var pxX = (cx / W) * rect.width;
        var tw = tip.offsetWidth || 140;
        var leftPos = (pxX + 12 + tw > rect.width) ? Math.max(4, pxX - 12 - tw) : (pxX + 12);
        tip.style.left = leftPos + 'px';
    };
    var leave = function() {
        cross.style.display = 'none';
        haloDl.style.display = 'none'; dotDl.style.display = 'none';
        haloUl.style.display = 'none'; dotUl.style.display = 'none';
        tip.style.display = 'none';
    };
    container.onpointermove = move;
    container.onpointerleave = leave;
    container.onpointercancel = leave;
}

function initChartJs() {
    updateChartData();
}

function updateChartData() {
    duRenderSvgChart(document.getElementById('tm_svg_plot'), tmState.timeLabels, tmState.downloadHistory, tmState.uploadHistory, 190, tmState.maxPoints, tmPollMs, tmState.showDl, tmState.showUl);
}

function formatBpsJs(bps) {
    if (!bps || bps <= 0) return '0 bps';
    if (bps >= 1000000000) return (bps / 1000000000).toFixed(2) + ' Gbps';
    if (bps >= 1000000) return (bps / 1000000).toFixed(2) + ' Mbps';
    if (bps >= 1000) return (bps / 1000).toFixed(2) + ' Kbps';
    return Math.round(bps) + ' bps';
}
{/literal}</script>
