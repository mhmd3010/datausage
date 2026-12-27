{include file="sections/header.tpl"}

<div class="du-wrap">
    {if $filterRouter > 0}
        {include file="data_usage/_nav.tpl" duTab="dashboard" duPageTitle="Dashboard - {$currentRouter->name}" duBackUrl="{$_url}plugin/data_usage_admin"}
    {else}
        {include file="data_usage/_nav.tpl" duTab="dashboard" duPageTitle="Data Usage"}
    {/if}

    {if $filterRouter == 0}
        <div class="row" id="routerCardsContainer">
            {if count($routerCards) == 0}
                <div class="col-sm-12">
                    <div class="box box-default">
                        <div class="box-body text-center">
                            <p class="text-muted"><i class="fa fa-server fa-2x" aria-hidden="true"></i></p>
                            <h4>No active routers found</h4>
                        </div>
                    </div>
                </div>
            {else}
                {foreach $routerCards as $rc}
                    <div class="col-lg-3 col-md-4 col-sm-6 col-xs-12">
                        <a href="{$_url}plugin/data_usage_admin&router={$rc['id']}" id="router_card_{$rc['id']}" class="du-router-card is-loading" data-router-id="{$rc['id']}">
                            <div class="box box-primary" id="rc_box_{$rc['id']}">
                                <div class="box-header with-border text-center">
                                    <h3 class="box-title" id="rc_name_{$rc['id']}">{$rc['name']|escape}</h3>
                                </div>
                                <div class="box-body text-center">
                                    <div id="rc_count_{$rc['id']}" class="du-num">
                                        <i class="fa fa-spinner fa-spin fa-2x text-muted" id="rc_spin_{$rc['id']}" aria-hidden="true"></i>
                                    </div>
                                    <div id="rc_label_{$rc['id']}" class="text-muted">Checking...</div>
                                </div>
                                <div class="box-footer text-center">
                                    <small class="text-muted du-num" id="rc_sync_{$rc['id']}">Last sync: {$rc['last_sync']|escape}</small>
                                </div>
                            </div>
                        </a>
                    </div>
                {/foreach}
            {/if}
        </div>
    {else}
        {if !$routerIsOnline}
            <div class="alert alert-warning">
                <i class="fa fa-exclamation-triangle" aria-hidden="true"></i> <strong>Router offline.</strong> Showing saved history.
            </div>
        {/if}

        <div class="box box-primary">
            <div class="box-header with-border">
                <h3 class="box-title">Users &amp; Sessions</h3>
                <div class="box-tools pull-right">
                    <form id="syncAllForm" method="POST" action="{$_url}plugin/data_usage_sync" class="du-inline-form">
                        <input type="hidden" name="csrf_token" value="{$csrf_token}">
                        <input type="hidden" name="router_id" value="{$currentRouter->id}">
                        <button type="submit" class="btn btn-xs btn-success">
                            <i class="fa fa-refresh" aria-hidden="true"></i> Sync
                        </button>
                    </form>
                    <button type="button" class="btn btn-xs btn-default" onclick="location.reload();">
                        <i class="fa fa-repeat" aria-hidden="true"></i> Reload
                    </button>
                </div>
            </div>
            <div class="box-body">
                <form method="GET" action="{$_url}plugin/data_usage_admin" class="du-filter-bar" style="margin-bottom:14px;">
                    <input type="hidden" name="_route" value="plugin/data_usage_admin">
                    <input type="hidden" name="router" value="{$currentRouter->id}">
                    <div class="form-group du-filter-q">
                        <label for="du_dash_q">Search</label>
                        <input type="text" id="du_dash_q" name="q" class="form-control" placeholder="Username, IP, MAC" value="{$searchVal|escape}">
                    </div>
                    <div class="form-group du-filter-select">
                        <label for="du_dash_service">Service</label>
                        <select id="du_dash_service" name="service" class="form-control">
                            <option value="" {if $filterService == ''}selected{/if}>All</option>
                            <option value="PPPoE" {if $filterService == 'PPPoE'}selected{/if}>PPPoE</option>
                            <option value="Hotspot" {if $filterService == 'Hotspot'}selected{/if}>Hotspot</option>
                        </select>
                    </div>
                    <div class="form-group du-filter-select">
                        <label for="du_dash_status">Status</label>
                        <select id="du_dash_status" name="status" class="form-control">
                            <option value="Online" {if $filterStatus == 'Online'}selected{/if}>Online ({$onlineCount})</option>
                            <option value="Offline" {if $filterStatus == 'Offline'}selected{/if}>Offline ({$offlineCount})</option>
                            <option value="" {if $filterStatus == ''}selected{/if}>All ({$totalUsersCount})</option>
                        </select>
                    </div>
                    <div class="form-group du-filter-action">
                        <button type="submit" class="btn btn-primary">
                            <i class="fa fa-search" aria-hidden="true"></i> Search
                        </button>
                    </div>
                </form>

                <div class="table-responsive">
                    <table class="table table-bordered table-striped table-hover du-table">
                        <thead>
                            <tr>
                                <th>Username</th>
                                <th>Service</th>
                                <th>IP / MAC</th>
                                <th>Status</th>
                                <th>Uptime</th>
                                <th>Last Seen</th>
                                <th>Upload</th>
                                <th>Download</th>
                                <th>Total</th>
                                <th class="text-center">Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            {foreach $sessions as $s}
                                <tr>
                                    <td>
                                        <a href="{$_url}plugin/data_usage_user&username={$s.username|urlencode}&router_id={$s.router_id}"><strong>{$s.username|escape}</strong></a>
                                        {if !empty($s.fullname)}<br><small class="text-muted">{$s.fullname|escape}</small>{/if}
                                    </td>
                                    <td>
                                        {if $s.service == 'PPPoE'}
                                            <span class="label label-primary">PPPoE</span>
                                        {else}
                                            <span class="label label-warning">{$s.service|escape}</span>
                                        {/if}
                                    </td>
                                    <td>
                                        {if $s.status == 'Online'}
                                            <span class="du-mono">{$s.ip_address|escape}</span>
                                            {if !empty($s.mac_address) && $s.mac_address != '-'}<br><small class="text-muted du-mono">{$s.mac_address|escape}</small>{/if}
                                        {elseif !empty($s.mac_address) && $s.mac_address != '-'}
                                            <small class="text-muted du-mono">{$s.mac_address|escape}</small>
                                        {else}
                                            <span class="text-muted">-</span>
                                        {/if}
                                    </td>
                                    <td>
                                        {if $s.status == 'Online'}
                                            <span class="label label-success">Online</span>
                                        {else}
                                            <span class="label label-default">Offline</span>
                                        {/if}
                                    </td>
                                    <td class="du-num">{if $s.status == 'Online'}{$s.uptime_fmt|escape}{else}<span class="text-muted">-</span>{/if}</td>
                                    <td class="du-num">{if $s.status == 'Online'}<span class="label label-success">Now</span>{else}<small class="text-muted">{$s.last_seen|escape}</small>{/if}</td>
                                    <td class="du-num">{$s.bytes_in_fmt|escape}</td>
                                    <td class="du-num">{$s.bytes_out_fmt|escape}</td>
                                    <td class="du-num"><strong>{$s.total_bytes_fmt|escape}</strong></td>
                                    <td class="text-center text-nowrap">
                                        <button type="button" class="btn btn-xs btn-default" onclick="refreshRow('{$s.username|escape:'javascript'}', {$s.router_id}, '{$s.service|escape:'javascript'}', this)">Refresh</button>
                                        {if $s.status == 'Online'}
                                            <button type="button" class="btn btn-xs btn-danger" onclick="disconnectUser('{$s.session_id|escape:'javascript'}', {$s.router_id}, '{$s.username|escape:'javascript'}')">Disconnect</button>
                                        {/if}
                                        <a href="{$_url}plugin/data_usage_user&username={$s.username|urlencode}&router_id={$s.router_id}" class="btn btn-xs btn-primary">Details</a>
                                    </td>
                                </tr>
                            {foreachelse}
                                <tr>
                                    <td colspan="10" class="text-center text-muted">No users found.</td>
                                </tr>
                            {/foreach}
                        </tbody>
                    </table>
                </div>
                {include file="pagination.tpl"}
            </div>
        </div>
    {/if}

    <form id="disconnectForm" method="POST" action="{$_url}plugin/data_usage_disconnect" style="display:none;">
        <input type="hidden" name="csrf_token" value="{$csrf_token}">
        <input type="hidden" name="session_id" id="dc_session_id">
        <input type="hidden" name="router_id" id="dc_router_id">
        <input type="hidden" name="username" id="dc_username">
        <input type="hidden" name="redirect_to" value="router">
    </form>
</div>

<script>
var duUrls = {
    asyncRouters: '{$_url}plugin/data_usage_async_routers_status',
    liveStatus: '{$_url}plugin/data_usage_live_status',
    adminAjax: '{$_url}plugin/data_usage_admin&router={if $currentRouter}{$currentRouter->id}{else}0{/if}&ajax=1'
};
{literal}
function confirmSyncAll() {
    if (typeof Swal === 'undefined') {
        if (confirm('Sync all enabled routers now?')) {
            document.getElementById('syncAllForm').submit();
        }
        return;
    }
    Swal.fire({
        title: 'Sync All Routers?',
        text: 'Sync user registries and active sessions across all enabled routers.',
        icon: 'question',
        showCancelButton: true,
        confirmButtonText: 'Sync Now'
    }).then(function(result) {
        if (result.isConfirmed) {
            document.getElementById('syncAllForm').submit();
        }
    });
}

function disconnectUser(sessionId, routerId, username) {
    var submit = function() {
        document.getElementById('dc_session_id').value = sessionId;
        document.getElementById('dc_router_id').value = routerId;
        document.getElementById('dc_username').value = username;
        document.getElementById('disconnectForm').submit();
    };
    if (typeof Swal === 'undefined') {
        if (confirm('Disconnect "' + username + '"?')) submit();
        return;
    }
    Swal.fire({
        title: 'Disconnect User?',
        text: 'Disconnect "' + username + '" from the router?',
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#dd4b39',
        focusCancel: true,
        confirmButtonText: 'Disconnect'
    }).then(function(result) {
        if (result.isConfirmed) submit();
    });
}

function refreshRow(username, routerId, service, btn) {
    var $btn = $(btn);
    var $tr = $btn.closest('tr');
    var origHtml = $btn.html();
    $btn.html('<i class="fa fa-spinner fa-spin" aria-hidden="true"></i>').prop('disabled', true);

    $.ajax({
        url: duUrls.liveStatus,
        type: 'POST',
        data: { username: username, router_id: routerId, service: service },
        dataType: 'json',
        success: function(res) {
            $btn.html(origHtml).prop('disabled', false);
            var $tds = $tr.find('td');
            if (res.status === 'success' && res.online) {
                var ipMacHtml = '<span class="du-mono">' + (res.ip || '-') + '</span>';
                if (res.mac) {
                    ipMacHtml += '<br><small class="text-muted du-mono">' + res.mac + '</small>';
                }
                $tds.eq(2).html(ipMacHtml);
                $tds.eq(3).html('<span class="label label-success">Online</span>');
                $tds.eq(4).html('<span class="text-primary du-num"><strong>' + (res.uptime || '-') + '</strong></span>');
                $tds.eq(5).html('<span class="label label-success">Now</span>');
                $tds.eq(6).html('<span class="text-info du-num">' + res.upload + '</span>');
                $tds.eq(7).html('<span class="text-success du-num">' + res.download + '</span>');
                $tds.eq(8).html('<strong class="du-num">' + res.total + '</strong>');
                $tr.addClass('success');
                setTimeout(function() { $tr.removeClass('success'); }, 1200);
            } else if (res.status === 'success' && !res.online) {
                var offMac = (res.mac && res.mac !== '-') ? '<small class="text-muted du-mono">' + res.mac + '</small>' : '<span class="text-muted">-</span>';
                $tds.eq(2).html(offMac);
                $tds.eq(3).html('<span class="label label-default">Offline</span>');
                $tds.eq(4).html('<span class="text-muted">-</span>');
                $tds.eq(5).html('<small class="text-muted du-num">' + (res.last_logged_out || 'Offline') + '</small>');
                $tr.addClass('warning');
                setTimeout(function() { $tr.removeClass('warning'); }, 1200);
            } else if (typeof Swal !== 'undefined') {
                Swal.fire({ icon: 'error', title: 'Status Check', text: res.message || 'Failed to refresh row' });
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
{/literal}
</script>

{include file="sections/footer.tpl"}

<script>{literal}
$(document).ready(function() {
    if ($('#routerCardsContainer').length) {
        $('.du-router-card[data-router-id]').each(function() {
            var rId = $(this).data('router-id');
            var $card = $('#router_card_' + rId);
            var $box = $('#rc_box_' + rId);
            var $count = $('#rc_count_' + rId);
            var $label = $('#rc_label_' + rId);
            var $sync = $('#rc_sync_' + rId);
            var $spin = $('#rc_spin_' + rId);

            $.ajax({
                url: duUrls.asyncRouters + '&router_id=' + rId,
                type: 'GET',
                dataType: 'json',
                success: function(res) {
                    $card.removeClass('is-loading');
                    $spin.remove();
                    if (res.status === 'success' && res.routers && res.routers[rId]) {
                        var data = res.routers[rId];
                        if (data.online) {
                            $box.removeClass('box-danger').addClass('box-success');
                            $count.html('<strong style="font-size:28px;">' + data.online_count + '</strong>');
                            $label.html('<span class="label label-success">Online</span>');
                        } else {
                            $box.removeClass('box-success box-primary').addClass('box-danger');
                            $count.html('<strong class="text-danger" style="font-size:22px;">Offline</strong>');
                            $label.html('<span class="label label-danger"><i class="fa fa-exclamation-circle" aria-hidden="true"></i> Unreachable</span>');
                        }
                        $sync.text('Last sync: ' + data.last_sync);
                    }
                },
                error: function() {
                    $card.removeClass('is-loading');
                    $spin.remove();
                    $box.removeClass('box-success box-primary').addClass('box-danger');
                    $label.html('<span class="label label-danger">Error</span>');
                }
            });
        });
    }
});
{/literal}</script>
