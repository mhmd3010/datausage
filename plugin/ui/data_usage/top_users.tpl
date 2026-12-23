{include file="sections/header.tpl"}

<div class="du-wrap">
    {include file="data_usage/_nav.tpl" duTab="top_users" duPageTitle="Top Users" duBackUrl="{$_url}plugin/data_usage_admin"}

    <div class="row">
        <div class="col-md-4 col-sm-12 col-xs-12">
            <div class="small-box bg-purple">
                <div class="inner">
                    <h4 class="text-bold du-num">{if $topLeader}{$topLeader.total_fmt|escape}{else}0 B{/if}</h4>
                    <p>{if $topLeader}{$topLeader.username|escape}{else}No Data{/if}</p>
                </div>
                <div class="icon"><i class="fa fa-trophy" aria-hidden="true"></i></div>
                <span class="small-box-footer">Top User &ndash; {$periodLabel|escape}</span>
            </div>
        </div>
        <div class="col-md-4 col-sm-6 col-xs-12">
            <div class="small-box bg-green">
                <div class="inner">
                    <h4 class="text-bold du-num">{$sumInFmt|escape}</h4>
                    <p>Total Upload (Top 50)</p>
                </div>
                <div class="icon"><i class="ion ion-arrow-up-a" aria-hidden="true"></i></div>
                <span class="small-box-footer">{$periodLabel|escape}</span>
            </div>
        </div>
        <div class="col-md-4 col-sm-6 col-xs-12">
            <div class="small-box bg-aqua">
                <div class="inner">
                    <h4 class="text-bold du-num">{$sumOutFmt|escape}</h4>
                    <p>Total Download (Top 50)</p>
                </div>
                <div class="icon"><i class="ion ion-arrow-down-a" aria-hidden="true"></i></div>
                <span class="small-box-footer">{$periodLabel|escape}</span>
            </div>
        </div>
    </div>

    <div class="box box-primary">
        <div class="box-header with-border">
            <h3 class="box-title">Top 50 Users</h3>
        </div>
        <div class="box-body">
            <div class="well well-sm">
                <form method="GET" action="{$_url}plugin/data_usage_top_users" class="form-inline du-filter-bar">
                    <input type="hidden" name="_route" value="plugin/data_usage_top_users">
                    <div class="du-filter-group">
                        <label for="du_top_period">Period</label>
                        <select id="du_top_period" name="period" class="form-control input-sm">
                            <option value="today" {if $period == 'today'}selected{/if}>Today</option>
                            <option value="7d" {if $period == '7d'}selected{/if}>Last 7 Days</option>
                            <option value="month" {if $period == 'month'}selected{/if}>This Month</option>
                            <option value="30d" {if $period == '30d'}selected{/if}>Last 30 Days</option>
                        </select>
                    </div>
                    <div class="du-filter-group">
                        <label for="du_top_router">Router</label>
                        <select id="du_top_router" name="router" class="form-control input-sm">
                            <option value="0">All Routers</option>
                            {foreach $routers as $r}
                                <option value="{$r->id}" {if $filterRouter == $r->id}selected{/if}>{$r->name|escape}</option>
                            {/foreach}
                        </select>
                    </div>
                    <div class="du-filter-group">
                        <label for="du_top_service">Service</label>
                        <select id="du_top_service" name="service" class="form-control input-sm">
                            <option value="" {if $filterService == ''}selected{/if}>All</option>
                            <option value="PPPoE" {if $filterService == 'PPPoE'}selected{/if}>PPPoE</option>
                            <option value="Hotspot" {if $filterService == 'Hotspot'}selected{/if}>Hotspot</option>
                        </select>
                    </div>
                    <button type="submit" class="btn btn-sm btn-primary">
                        <i class="fa fa-filter" aria-hidden="true"></i> Filter
                    </button>
                </form>
            </div>

            <div class="table-responsive">
                <table class="table table-bordered table-striped table-hover du-table">
                    <thead>
                        <tr>
                            <th class="text-center">#</th>
                            <th>Username</th>
                            <th>Service</th>
                            <th>Router</th>
                            <th>Upload</th>
                            <th>Download</th>
                            <th>Total</th>
                            <th class="text-center">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        {foreach $topUsers as $u}
                            <tr>
                                <td class="text-center du-num"><strong>{$u.rank}</strong></td>
                                <td>
                                    <a href="{$_url}plugin/data_usage_user&username={$u.username|urlencode}&router_id={$u.router_id}"><strong>{$u.username|escape}</strong></a>
                                    {if $u.fullname}
                                        <br><small class="text-muted">{$u.fullname|escape}</small>
                                    {/if}
                                </td>
                                <td>
                                    {if $u.service == 'PPPoE'}
                                        <span class="label label-primary">PPPoE</span>
                                    {else}
                                        <span class="label label-warning">{$u.service|escape}</span>
                                    {/if}
                                </td>
                                <td>{$u.router_name|escape}</td>
                                <td class="text-success du-num">{$u.upload_fmt|escape}</td>
                                <td class="text-info du-num">{$u.download_fmt|escape}</td>
                                <td class="du-num"><strong>{$u.total_fmt|escape}</strong></td>
                                <td class="text-center">
                                    <a href="{$_url}plugin/data_usage_user&username={$u.username|urlencode}&router_id={$u.router_id}" class="btn btn-xs btn-info">Details</a>
                                </td>
                            </tr>
                        {foreachelse}
                            <tr>
                                <td colspan="8" class="text-center text-muted">No usage records for this period.</td>
                            </tr>
                        {/foreach}
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

{include file="sections/footer.tpl"}
