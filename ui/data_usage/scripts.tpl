{include file="sections/header.tpl"}

<div class="du-wrap">
    {include file="data_usage/_nav.tpl" duTab="scripts" duPageTitle="Settings" duBackUrl="{$_url}plugin/data_usage_admin"}

    <div class="row">
        <div class="col-md-5">
            <div class="box box-primary">
                <div class="box-header with-border">
                    <h3 class="box-title">Plugin Updates</h3>
                </div>
                <div class="box-body">
                    <dl class="du-dl">
                        <dt>Installed</dt>
                        <dd class="du-num"><strong>v{$pluginVersion}</strong> <small class="text-muted">(DB v{$dbVersion})</small></dd>
                        <dt>Latest</dt>
                        <dd class="du-num">
                            v{$updateInfo.latest|escape}
                            {if $updateInfo.available}
                                <span class="label label-info"><i class="fa fa-arrow-circle-up" aria-hidden="true"></i> Update Available</span>
                            {else}
                                <span class="label label-success"><i class="fa fa-check" aria-hidden="true"></i> Up to date</span>
                            {/if}
                        </dd>
                        <dt>Last Checked</dt>
                        <dd class="du-num">{$updateInfo.checked_at|escape}</dd>
                    </dl>
                </div>
                <div class="box-footer du-actions">
                    <a href="{$_url}plugin/data_usage_update_check" class="btn btn-primary btn-sm">
                        <i class="fa fa-refresh" aria-hidden="true"></i> Check for Updates
                    </a>
                    {if $updateInfo.available}
                        <a href="{$updateInfo.url|escape}" target="_blank" rel="noopener noreferrer" class="btn btn-default btn-sm">
                            <i class="fa fa-external-link" aria-hidden="true"></i> View Changelog
                        </a>
                    {/if}
                </div>
            </div>
        </div>
        <div class="col-md-7">
            <div class="box box-primary">
                <div class="box-header with-border">
                    <h3 class="box-title">Cron &amp; Retention</h3>
                    <div class="box-tools pull-right">
                        {if !empty($cronInfo['last_run'])}
                            <span class="label {if $cronInfo['status'] == 'active'}label-success{else}label-warning{/if} du-num">
                                Last run: {$cronInfo['last_run']} {if $cronInfo['ago']}({$cronInfo['ago']}){/if}
                            </span>
                        {else}
                            <span class="label label-danger">Cron needed</span>
                        {/if}
                    </div>
                </div>
                <div class="box-body">
                    <div class="form-group">
                        <label for="txtCronCmd">Crontab Command</label>
                        <div class="input-group">
                            <input type="text" id="txtCronCmd" class="form-control input-sm du-mono" value="{$cronCommand|escape}" readonly>
                            <span class="input-group-btn">
                                <button class="btn btn-default btn-sm" type="button" onclick="copyText('txtCronCmd')">Copy</button>
                            </span>
                        </div>
                    </div>

                    <form method="POST" action="{$_url}plugin/data_usage_scripts" class="form-inline du-filter-bar">
                        <input type="hidden" name="csrf_token" value="{$csrf_token}">
                        <input type="hidden" name="save_traffic_settings" value="1">
                        <div class="du-filter-group">
                            <label for="du_log_retention">Keep Logs</label>
                            <div class="input-group input-group-sm">
                                <input type="number" id="du_log_retention" name="log_retention_days" class="form-control du-num" value="{$logRetentionDays|default:30}" min="0" max="365" required>
                                <span class="input-group-addon">days</span>
                            </div>
                        </div>
                        <div class="du-filter-group">
                            <label for="du_poll_ms">Live Traffic Poll</label>
                            <select id="du_poll_ms" name="traffic_poll_ms" class="form-control input-sm">
                                <option value="200" {if $trafficPollMs == 200}selected{/if}>200 ms</option>
                                <option value="500" {if $trafficPollMs == 500}selected{/if}>500 ms</option>
                                <option value="1000" {if $trafficPollMs == 1000}selected{/if}>1000 ms (1s)</option>
                                <option value="2000" {if $trafficPollMs == 2000}selected{/if}>2000 ms (2s)</option>
                                <option value="3000" {if $trafficPollMs == 3000}selected{/if}>3000 ms (3s)</option>
                                <option value="5000" {if $trafficPollMs == 5000}selected{/if}>5000 ms (5s)</option>
                            </select>
                        </div>
                        <button type="submit" class="btn btn-primary btn-sm">Save</button>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <div class="box box-primary">
        <div class="box-header with-border">
            <h3 class="box-title">Router Setup</h3>
            <div class="box-tools pull-right">
                <span class="label {if $routerOnline}label-success{else}label-danger{/if}">
                    {if $routerOnline}Connected{else}Offline{/if}
                </span>
            </div>
        </div>
        <div class="box-body">
            <div class="row">
                <div class="col-md-4 col-sm-6">
                    <div class="form-group">
                        <label for="routerSelect">Target Router</label>
                        <select id="routerSelect" class="form-control input-sm" onchange="window.location.href='{$_url}plugin/data_usage_scripts&router_id=' + this.value;">
                            {foreach $routers as $r}
                                <option value="{$r->id}" {if $selectedRouterId == $r->id}selected{/if}>{$r->name|escape} ({$r->ip_address|escape})</option>
                            {/foreach}
                        </select>
                    </div>
                </div>
            </div>
            <div class="du-filter-bar">
                <form method="POST" action="{$_url}plugin/data_usage_install_poller" class="du-inline-form">
                    <input type="hidden" name="csrf_token" value="{$csrf_token}">
                    <input type="hidden" name="router_id" value="{$selectedRouterId}">
                    <button type="submit" class="btn btn-sm btn-success">Install Poller</button>
                </form>
                <form method="POST" action="{$_url}plugin/data_usage_remove_poller" class="du-inline-form">
                    <input type="hidden" name="csrf_token" value="{$csrf_token}">
                    <input type="hidden" name="router_id" value="{$selectedRouterId}">
                    <button type="submit" class="btn btn-sm btn-danger" onclick="return confirm('Remove poller script from target router?');">Remove Poller</button>
                </form>
            </div>
        </div>
    </div>

    <div class="box box-primary">
        <div class="box-header with-border">
            <h3 class="box-title">Profile Scripts</h3>
        </div>
        <div class="box-body">
            {if !$routerOnline}
                <div class="alert alert-warning">Router offline. Connect router to manage profiles.</div>
            {else}
                <form method="POST" action="{$_url}plugin/data_usage_manage_profile_scripts" id="profileScriptsForm">
                    <input type="hidden" name="csrf_token" value="{$csrf_token}">
                    <input type="hidden" name="router_id" value="{$selectedRouterId}">
                    <input type="hidden" name="action" id="profileActionInput" value="install">

                    <div class="row">
                        <div class="col-md-6">
                            <h4>PPPoE Profiles ({count($pppProfiles)})</h4>
                            <div class="table-responsive">
                                <table class="table table-bordered table-striped table-hover du-table">
                                    <thead>
                                        <tr>
                                            <th class="text-center"><input type="checkbox" id="checkAllPpp" aria-label="Select all PPPoE profiles" onchange="toggleCheckboxes('chk_ppp_', this.checked, 'checkAllPpp')"></th>
                                            <th>Profile</th>
                                            <th class="text-center">Status</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        {foreach $pppProfiles as $idx => $p}
                                            <tr>
                                                <td class="text-center"><input type="checkbox" name="ppp_profiles[]" value="{$p['name']|escape}" class="chk_ppp_" id="ppp_p_{$idx}" onchange="syncMasterCheckbox('chk_ppp_', 'checkAllPpp')"></td>
                                                <td><label for="ppp_p_{$idx}">{$p['name']|escape}</label></td>
                                                <td class="text-center">
                                                    {if $p['installed']}<span class="label label-success">Installed</span>{else}<span class="label label-default">Not Installed</span>{/if}
                                                </td>
                                            </tr>
                                        {foreachelse}
                                            <tr><td colspan="3" class="text-center text-muted">No PPPoE profiles found.</td></tr>
                                        {/foreach}
                                    </tbody>
                                </table>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <h4>Hotspot Profiles ({count($hsProfiles)})</h4>
                            <div class="table-responsive">
                                <table class="table table-bordered table-striped table-hover du-table">
                                    <thead>
                                        <tr>
                                            <th class="text-center"><input type="checkbox" id="checkAllHs" aria-label="Select all Hotspot profiles" onchange="toggleCheckboxes('chk_hs_', this.checked, 'checkAllHs')"></th>
                                            <th>Profile</th>
                                            <th class="text-center">Status</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        {foreach $hsProfiles as $idx => $h}
                                            <tr>
                                                <td class="text-center"><input type="checkbox" name="hs_profiles[]" value="{$h['name']|escape}" class="chk_hs_" id="hs_p_{$idx}" onchange="syncMasterCheckbox('chk_hs_', 'checkAllHs')"></td>
                                                <td><label for="hs_p_{$idx}">{$h['name']|escape}</label></td>
                                                <td class="text-center">
                                                    {if $h['installed']}<span class="label label-success">Installed</span>{else}<span class="label label-default">Not Installed</span>{/if}
                                                </td>
                                            </tr>
                                        {foreachelse}
                                            <tr><td colspan="3" class="text-center text-muted">No Hotspot profiles found.</td></tr>
                                        {/foreach}
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <div class="du-filter-bar">
                        <button type="button" class="btn btn-sm btn-success" onclick="submitProfiles('install')">Install Selected</button>
                        <button type="button" class="btn btn-sm btn-danger" onclick="submitProfiles('remove')">Remove Selected</button>
                    </div>
                </form>
            {/if}
        </div>
    </div>

    <div class="box box-default">
        <div class="box-header with-border" data-toggle="collapse" data-target="#manualScriptsCollapse" style="cursor:pointer;">
            <h3 class="box-title">Manual Scripts (Optional)</h3>
            <div class="box-tools pull-right">
                <button type="button" class="btn btn-box-tool" aria-label="Toggle manual scripts">
                    <i class="fa fa-plus" aria-hidden="true"></i>
                </button>
            </div>
        </div>
        <div id="manualScriptsCollapse" class="panel-collapse collapse">
            <div class="box-body">
                <div class="row">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label for="du_ppp_onup">PPPoE On-Up</label>
                            <textarea id="du_ppp_onup" class="form-control du-mono" rows="5" readonly>:delay 1s;
:local routerId "{$selectedRouterId}";
:local serverUrl "{$webhookUrl|escape}";
:local sid "";
{literal}:foreach s in=[/ppp active find where name=$user] do={ :set sid [/ppp active get $s session-id]; }{/literal}
{literal}:if ($sid = "") do={ :set sid $user; }{/literal}
:local callerId $"caller-id";
:local remoteIp $"remote-address";
/tool fetch url=$serverUrl http-method=post http-data="action=session-start&router=$routerId&service=PPPoE&username=$user&session_id=$sid&mac=$callerId&ip=$remoteIp" keep-result=no;</textarea>
                        </div>
                        <div class="form-group">
                            <label for="du_ppp_ondown">PPPoE On-Down</label>
                            <textarea id="du_ppp_ondown" class="form-control du-mono" rows="5" readonly>:local routerId "{$selectedRouterId}";
:local serverUrl "{$webhookUrl|escape}";
:local secret [/ppp secret find where name=$user];
:local loggedOut [/ppp secret get $secret last-logged-out];
:local discReason [/ppp secret get $secret last-disconnect-reason];
/tool fetch url=$serverUrl http-method=post http-data="action=session-end&router=$routerId&service=PPPoE&username=$user&closed_time=$loggedOut&close_reason=$discReason" keep-result=no;</textarea>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label for="du_hs_onlogin">Hotspot On-Login</label>
                            <textarea id="du_hs_onlogin" class="form-control du-mono" rows="5" readonly>:local routerId "{$selectedRouterId}";
:local serverUrl "{$webhookUrl|escape}";
/tool fetch url=$serverUrl http-method=post http-data="action=session-start&router=$routerId&service=Hotspot&username=$user&mac=$"mac-address"&ip=$address" keep-result=no;</textarea>
                        </div>
                        <div class="form-group">
                            <label for="du_hs_onlogout">Hotspot On-Logout</label>
                            <textarea id="du_hs_onlogout" class="form-control du-mono" rows="5" readonly>:local routerId "{$selectedRouterId}";
:local serverUrl "{$webhookUrl|escape}";
/tool fetch url=$serverUrl http-method=post http-data="action=session-end&router=$routerId&service=Hotspot&username=$user&mac=$"mac-address"&ip=$address&uptime_secs=$"uptime-secs"&bytes_in=$"bytes-in"&bytes_out=$"bytes-out"&close_reason=$cause" keep-result=no;</textarea>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>{literal}
function toggleCheckboxes(className, state, masterId) {
    document.querySelectorAll('.' + className).forEach(function(b) { b.checked = state; });
    var master = document.getElementById(masterId);
    if (master) master.indeterminate = false;
}

function syncMasterCheckbox(className, masterId) {
    var boxes = document.querySelectorAll('.' + className);
    var checked = document.querySelectorAll('.' + className + ':checked');
    var master = document.getElementById(masterId);
    if (master && boxes.length > 0) {
        master.checked = (boxes.length === checked.length);
        master.indeterminate = (checked.length > 0 && checked.length < boxes.length);
    }
}

function submitProfiles(action) {
    var checked = document.querySelectorAll('.chk_ppp_:checked, .chk_hs_:checked');
    if (checked.length === 0) {
        if (typeof Swal !== 'undefined') {
            Swal.fire({ icon: 'warning', title: 'No Profiles Selected', text: 'Select at least one profile.' });
        } else {
            alert('Select at least one profile.');
        }
        return;
    }

    var apply = function() {
        document.getElementById('profileActionInput').value = action;
        document.getElementById('profileScriptsForm').submit();
    };
    var titleText = (action === 'install' ? 'Install' : 'Remove') + ' scripts on ' + checked.length + ' profile(s)?';
    if (typeof Swal !== 'undefined') {
        Swal.fire({
            title: titleText,
            icon: action === 'install' ? 'question' : 'warning',
            showCancelButton: true,
            confirmButtonColor: action === 'install' ? undefined : '#dd4b39',
            focusCancel: action !== 'install',
            confirmButtonText: action === 'install' ? 'Install' : 'Remove'
        }).then(function(result) {
            if (result.isConfirmed) apply();
        });
    } else if (confirm(titleText)) {
        apply();
    }
}

function copyText(elementId) {
    var el = document.getElementById(elementId);
    if (!el) return;
    el.select();
    el.setSelectionRange(0, 99999);
    if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(el.value).catch(function() { document.execCommand('copy'); });
    } else {
        document.execCommand('copy');
    }
    if (typeof Swal !== 'undefined') {
        Swal.fire({ position: 'top-end', icon: 'success', title: 'Copied', showConfirmButton: false, timer: 1200 });
    }
}
{/literal}</script>

{include file="sections/footer.tpl"}
