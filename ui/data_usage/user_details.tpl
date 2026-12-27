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
                    <div class="row" style="margin-bottom:10px;">
                        <div class="col-xs-5">
                            <label for="tm_window_select" class="sr-only">Window</label>
                            <select id="tm_window_select" class="form-control input-sm" onchange="setTrafficWindow(this.value)" style="width:auto;">
                                <option value="30">30 pts</option>
                                <option value="60">60 pts</option>
                                <option value="120">120 pts</option>
                                <option value="200" selected>200 pts</option>
                            </select>
                        </div>
                        <div class="col-xs-7 text-right du-num">
                            <button type="button" id="tm_leg_dl" class="btn btn-xs btn-link" aria-pressed="true" onclick="duToggleSeries('dl')" style="color:inherit;text-decoration:none;padding:0;line-height:1.3;display:block;margin-left:auto;"><span style="display:inline-block;width:10px;height:2px;background:#2563eb;vertical-align:middle;margin-right:4px;"></span>Down <strong id="tm_download_rate">0 bps</strong></button>
                            <button type="button" id="tm_leg_ul" class="btn btn-xs btn-link" aria-pressed="true" onclick="duToggleSeries('ul')" style="color:inherit;text-decoration:none;padding:0;line-height:1.3;display:block;margin-left:auto;"><span style="display:inline-block;width:10px;height:2px;background:#16a34a;vertical-align:middle;margin-right:4px;"></span>Up <strong id="tm_upload_rate">0 bps</strong></button>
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

{include file="data_usage/_chart.tpl"}
<script>
var duUserUrls = {
    liveStatus: '{$_url}plugin/data_usage_live_status',
    liveTraffic: '{$_url}plugin/data_usage_live_traffic'
};
var tmPollMs = parseInt('{$trafficPollMs|default:1000}', 10) || 1000;
var duUsageCharts = {$usageChartsJson};
var duHistState = { range: '30d', showDl: true, showUl: true };
{literal}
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

    var labels = data.labels || [], dlArr = data.dl || [], ulArr = data.ul || [], n = dlArr.length;
    var dlSum = 0, dlMax = 0, ulSum = 0, ulMax = 0;
    for (var i = 0; i < n; i++) {
        dlSum += dlArr[i]; if (dlArr[i] > dlMax) dlMax = dlArr[i];
        ulSum += ulArr[i]; if (ulArr[i] > ulMax) ulMax = ulArr[i];
    }
    var dlStats = document.getElementById('du_hist_dl_stats');
    var ulStats = document.getElementById('du_hist_ul_stats');
    if (dlStats) dlStats.textContent = 'Total: ' + duFmtBytes(dlSum) + ' | Avg: ' + duFmtBytes(n ? dlSum / n : 0) + ' | Max: ' + duFmtBytes(dlMax);
    if (ulStats) ulStats.textContent = 'Total: ' + duFmtBytes(ulSum) + ' | Avg: ' + duFmtBytes(n ? ulSum / n : 0) + ' | Max: ' + duFmtBytes(ulMax);

    duRenderAreaChart(container, {
        labels: labels,
        dl: dlArr,
        ul: ulArr,
        showDl: duHistState.showDl,
        showUl: duHistState.showUl,
        fmt: duFmtBytes,
        minTop: 1024,
        gradPrefix: 'du_hgrad',
        height: 190,
        padL: 68,
        startLabel: data.start || '',
        endLabel: data.end || ''
    });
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
        confirmButtonColor: '#dd4b39',
        focusCancel: true,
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

function initChartJs() {
    updateChartData();
}

function updateChartData() {
    duRenderAreaChart(document.getElementById('tm_svg_plot'), {
        labels: tmState.timeLabels,
        dl: tmState.downloadHistory,
        ul: tmState.uploadHistory,
        showDl: tmState.showDl,
        showUl: tmState.showUl,
        fmt: formatBpsJs,
        minTop: 1000,
        gradPrefix: 'du_lgrad',
        height: 190,
        padL: 62,
        rightAnchorSlots: Math.max(2, tmState.maxPoints || 60),
        startLabel: duWindowLabel(Math.max(2, tmState.maxPoints || 60), tmPollMs),
        endLabel: 'now'
    });
}

function formatBpsJs(bps) {
    if (!bps || bps <= 0) return '0 bps';
    if (bps >= 1000000000) return (bps / 1000000000).toFixed(2) + ' Gbps';
    if (bps >= 1000000) return (bps / 1000000).toFixed(2) + ' Mbps';
    if (bps >= 1000) return (bps / 1000).toFixed(2) + ' Kbps';
    return Math.round(bps) + ' bps';
}
{/literal}</script>
