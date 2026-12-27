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

{include file="data_usage/_chart.tpl"}
<script>
var duCustCharts = {$usageChartsJson};
{literal}
(function() {
    var st = { range: '30d', showDl: true, showUl: true };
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
        if (dEl) dEl.textContent = 'Total: ' + duFmtBytes(dlSum) + ' | Avg: ' + duFmtBytes(n ? dlSum / n : 0) + ' | Max: ' + duFmtBytes(dlMax);
        if (uEl) uEl.textContent = 'Total: ' + duFmtBytes(ulSum) + ' | Avg: ' + duFmtBytes(n ? ulSum / n : 0) + ' | Max: ' + duFmtBytes(ulMax);

        duRenderAreaChart(container, {
            labels: labels,
            dl: dlArr,
            ul: ulArr,
            showDl: st.showDl,
            showUl: st.showUl,
            fmt: duFmtBytes,
            minTop: 1024,
            gradPrefix: 'du_cgrad',
            height: 190,
            padL: 68,
            startLabel: data.start || '',
            endLabel: data.end || ''
        });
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
