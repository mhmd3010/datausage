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

        <div class="row">
            <div class="col-sm-12 text-right">
                <form id="syncAllForm" method="POST" action="{$_url}plugin/data_usage_sync" class="du-inline-form">
                    <input type="hidden" name="csrf_token" value="{$csrf_token}">
                    <input type="hidden" name="router_id" value="0">
                    <button type="button" class="btn btn-success btn-sm" onclick="confirmSyncAll()">
                        <i class="fa fa-refresh" aria-hidden="true"></i> Sync All Routers
                    </button>
                </form>
            </div>
        </div>
    {else}
        {if !$routerIsOnline}
            <div class="alert alert-warning">
                <i class="fa fa-exclamation-triangle" aria-hidden="true"></i> <strong>Router offline.</strong> Showing saved history.
            </div>
        {/if}

        <div class="box box-primary">
            <div class="box-header with-border">
                <h3 class="box-title">
                    Users &amp; Sessions
                    <span class="label {if $routerIsOnline}label-success{else}label-danger{/if}">
                        {if $routerIsOnline}Online{else}Offline{/if}
                    </span>
                </h3>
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
                <div class="well well-sm du-filter-bar">
                    <div class="du-filter-group">
                        <span class="text-muted"><strong>Service:</strong></span>
                        <div class="btn-group btn-group-xs" id="serviceFilterGroup">
                            <button type="button" class="btn btn-primary active" data-service="">All (<span class="du-num">{$totalUsersCount}</span>)</button>
                            <button type="button" class="btn btn-default" data-service="PPPoE">PPPoE</button>
                            <button type="button" class="btn btn-default" data-service="Hotspot">Hotspot</button>
                        </div>
                    </div>
                    <div class="du-filter-group">
                        <span class="text-muted"><strong>Status:</strong></span>
                        <div class="btn-group btn-group-xs" id="statusFilterGroup">
                            <button type="button" class="btn btn-default" data-status="">All (<span class="du-num">{$totalUsersCount}</span>)</button>
                            <button type="button" class="btn btn-primary active" data-status="Online">Online (<span class="du-num">{$onlineCount}</span>)</button>
                            <button type="button" class="btn btn-default" data-status="Offline">Offline (<span class="du-num">{$offlineCount}</span>)</button>
                        </div>
                    </div>
                </div>

                <div class="table-responsive">
                    <table id="datatable" class="table table-bordered table-striped table-hover du-table" width="100%">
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
                        <tbody></tbody>
                    </table>
                </div>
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

    if ($('#datatable').length) {
        var dt = $('#datatable').DataTable({
            processing: true,
            serverSide: true,
            ajax: { url: duUrls.adminAjax, type: 'GET' },
            searchCols: [null, null, null, { search: 'Online' }],
            columnDefs: [{ orderable: false, targets: [2, 5, 9] }],
            pagingType: 'full_numbers',
            order: [[0, 'asc']]
        });

        $('#serviceFilterGroup button').on('click', function() {
            $('#serviceFilterGroup button').removeClass('active btn-primary').addClass('btn-default');
            $(this).addClass('active btn-primary').removeClass('btn-default');
            dt.column(1).search($(this).data('service') || '').draw();
        });

        $('#statusFilterGroup button').on('click', function() {
            $('#statusFilterGroup button').removeClass('active btn-primary').addClass('btn-default');
            $(this).addClass('active btn-primary').removeClass('btn-default');
            dt.column(3).search($(this).data('status') || '').draw();
        });
    }
});
{/literal}</script>
