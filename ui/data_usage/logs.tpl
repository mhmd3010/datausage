{include file="sections/header.tpl"}

<div class="du-wrap">
    {include file="data_usage/_nav.tpl" duTab="logs" duPageTitle="Activity Logs" duBackUrl="{$_url}plugin/data_usage_admin"}

    <div class="box box-default">
        <div class="box-body">
            <form method="GET" action="{$_url}plugin/data_usage_logs" class="du-filter-bar">
                <input type="hidden" name="_route" value="plugin/data_usage_logs">
                <input type="hidden" name="scope" value="{$logScope|escape}">
                <div class="form-group du-filter-select">
                    <label for="du_log_router">Router</label>
                    <select id="du_log_router" name="router_id" class="form-control">
                        <option value="0">All Routers</option>
                        {foreach $routers as $r}
                            <option value="{$r->id}" {if $filterRouter == $r->id}selected{/if}>{$r->name|escape}</option>
                        {/foreach}
                    </select>
                </div>
                <div class="form-group du-filter-select">
                    <label for="du_log_event">Event</label>
                    <select id="du_log_event" name="event_type" class="form-control">
                        <option value="">All Events</option>
                        {if $logScope == 'sync'}
                            <option value="batch-sync" {if $filterEvent == 'batch-sync'}selected{/if}>Batch Sync</option>
                            <option value="single-sync" {if $filterEvent == 'single-sync'}selected{/if}>Single Sync</option>
                            <option value="cron-sync" {if $filterEvent == 'cron-sync'}selected{/if}>Cron Sync</option>
                        {else}
                            <option value="session-start" {if $filterEvent == 'session-start'}selected{/if}>Connected</option>
                            <option value="session-end" {if $filterEvent == 'session-end'}selected{/if}>Disconnected</option>
                            <option value="disconnect" {if $filterEvent == 'disconnect'}selected{/if}>Admin Disconnect</option>
                            <option value="profile-scripts" {if $filterEvent == 'profile-scripts'}selected{/if}>Profile Scripts</option>
                            <option value="poller-install" {if $filterEvent == 'poller-install'}selected{/if}>Poller Install</option>
                            <option value="poller-remove" {if $filterEvent == 'poller-remove'}selected{/if}>Poller Remove</option>
                            <option value="webhook-error" {if $filterEvent == 'webhook-error'}selected{/if}>Errors</option>
                            <option value="system" {if $filterEvent == 'system'}selected{/if}>System</option>
                        {/if}
                    </select>
                </div>
                <div class="form-group du-filter-select">
                    <label for="du_log_status">Status</label>
                    <select id="du_log_status" name="status" class="form-control">
                        <option value="">All Statuses</option>
                        <option value="success" {if $filterStatus == 'success'}selected{/if}>Success</option>
                        <option value="info" {if $filterStatus == 'info'}selected{/if}>Info</option>
                        <option value="warning" {if $filterStatus == 'warning'}selected{/if}>Warning</option>
                        <option value="error" {if $filterStatus == 'error'}selected{/if}>Error</option>
                    </select>
                </div>
                <div class="form-group du-filter-q">
                    <label for="du_log_search">Search</label>
                    <input type="text" id="du_log_search" name="search" class="form-control" placeholder="User, details, IP" value="{$search|escape}">
                </div>
                <div class="form-group du-filter-action">
                    <button type="submit" class="btn btn-primary">
                        <i class="fa fa-filter" aria-hidden="true"></i> Filter
                    </button>
                    <a href="{$_url}plugin/data_usage_logs&scope={$logScope|escape}" class="btn btn-default">Reset</a>
                </div>
            </form>
        </div>
    </div>

    <div class="box box-primary">
        <div class="box-header with-border">
            <h3 class="box-title">{if $logScope == 'sync'}Sync Logs{else}Activity Logs{/if}</h3>
            <div class="box-tools pull-right">
                <div class="btn-group btn-group-xs" role="group" aria-label="Log category">
                    <a href="{$_url}plugin/data_usage_logs&scope=activity" class="btn {if $logScope != 'sync'}btn-primary{else}btn-default{/if}">Activity</a>
                    <a href="{$_url}plugin/data_usage_logs&scope=sync" class="btn {if $logScope == 'sync'}btn-primary{else}btn-default{/if}">Sync</a>
                </div>
                <button type="button" class="btn btn-xs btn-default" onclick="window.location.reload();">
                    <i class="fa fa-refresh" aria-hidden="true"></i> Refresh
                </button>
                <button type="button" class="btn btn-xs btn-danger" data-toggle="modal" data-target="#deleteLogsModal">
                    <i class="fa fa-trash" aria-hidden="true"></i> Delete Logs
                </button>
            </div>
        </div>
        <div class="box-body">
            <div class="table-responsive">
                <table class="table table-bordered table-striped table-hover du-table">
                    <thead>
                        <tr>
                            <th>Timestamp</th>
                            <th>Router</th>
                            <th>User</th>
                            <th class="text-center">Status</th>
                            <th>Details</th>
                            <th>Source IP</th>
                        </tr>
                    </thead>
                    <tbody>
                        {foreach $logs as $l}
                            <tr>
                                <td class="du-num text-nowrap">{$l.log_time|escape}</td>
                                <td>
                                    {if $l.router_name}
                                        {$l.router_name|escape}
                                    {elseif $l.router_id > 0}
                                        Router #{$l.router_id}
                                    {else}
                                        <span class="text-muted">-</span>
                                    {/if}
                                </td>
                                <td>
                                    {if $l.username}
                                        <a href="{$_url}plugin/data_usage_user&username={$l.username|urlencode}{if $l.router_id > 0}&router_id={$l.router_id}{/if}"><strong>{$l.username|escape}</strong></a>
                                    {else}
                                        <span class="text-muted">-</span>
                                    {/if}
                                </td>
                                <td class="text-center">
                                    {if $l.status == 'success'}
                                        <span class="label label-success"><i class="fa fa-check" aria-hidden="true"></i> Success</span>
                                    {elseif $l.status == 'warning'}
                                        <span class="label label-warning"><i class="fa fa-exclamation-triangle" aria-hidden="true"></i> Warning</span>
                                    {elseif $l.status == 'error'}
                                        <span class="label label-danger"><i class="fa fa-times" aria-hidden="true"></i> Error</span>
                                    {else}
                                        <span class="label label-info"><i class="fa fa-info" aria-hidden="true"></i> Info</span>
                                    {/if}
                                </td>
                                <td>{$l.details|escape}</td>
                                <td class="du-mono">{if $l.ip_address}{$l.ip_address|escape}{else}<span class="text-muted">-</span>{/if}</td>
                            </tr>
                        {foreachelse}
                            <tr>
                                <td colspan="6" class="text-center text-muted">No log records found.</td>
                            </tr>
                        {/foreach}
                    </tbody>
                </table>
            </div>
            {include file="pagination.tpl"}
        </div>
    </div>

    <div class="modal fade" id="deleteLogsModal" tabindex="-1" role="dialog" aria-labelledby="deleteLogsModalLabel">
        <div class="modal-dialog" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
                    <h4 class="modal-title" id="deleteLogsModalLabel">Delete {if $logScope == 'sync'}Sync{else}Activity{/if} Logs</h4>
                </div>
                <form method="POST" action="{$_url}plugin/data_usage_clear_logs" id="deleteLogsForm">
                    <input type="hidden" name="csrf_token" value="{$csrf_token}">
                    <input type="hidden" name="scope" value="{$logScope|escape}">
                    <div class="modal-body">
                        <div class="radio">
                            <label for="delete_older">
                                <input type="radio" name="delete_action" id="delete_older" value="older" checked onchange="toggleDeleteDays()">
                                Keep recent logs
                            </label>
                        </div>
                        <div id="keepDaysGroup" class="form-group">
                            <label for="keep_days_input">Keep days</label>
                            <input type="number" id="keep_days_input" name="keep_days" class="form-control input-sm" value="7" min="1" max="365">
                        </div>
                        <hr>
                        <div class="radio">
                            <label for="delete_all" class="text-danger">
                                <input type="radio" name="delete_action" id="delete_all" value="all" onchange="toggleDeleteDays()">
                                Delete all logs permanently
                            </label>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-default" data-dismiss="modal">Cancel</button>
                        <button type="button" class="btn btn-danger" onclick="submitDeleteLogs()">Delete Logs</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

{include file="sections/footer.tpl"}

<script>{literal}
function toggleDeleteDays() {
    var isOlder = document.getElementById('delete_older').checked;
    document.getElementById('keep_days_input').disabled = !isOlder;
}

function submitDeleteLogs() {
    var isOlder = document.getElementById('delete_older').checked;
    var keepInput = document.getElementById('keep_days_input');
    var form = document.getElementById('deleteLogsForm');

    if (isOlder) {
        var days = parseInt(keepInput.value, 10);
        if (isNaN(days) || days < 1) {
            alert('Please enter a valid number of days.');
            return;
        }
        form.submit();
        return;
    }

    var doDeleteAll = function() {
        keepInput.disabled = false;
        keepInput.value = '0';
        form.submit();
    };
    if (typeof Swal !== 'undefined') {
        Swal.fire({
            title: 'Delete All Logs?',
            text: 'This permanently deletes all logs in the current view.',
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#dd4b39',
            focusCancel: true,
            confirmButtonText: 'Delete All'
        }).then(function(result) {
            if (result.isConfirmed) doDeleteAll();
        });
    } else if (confirm('Permanently delete ALL activity logs?')) {
        doDeleteAll();
    }
}
{/literal}</script>
