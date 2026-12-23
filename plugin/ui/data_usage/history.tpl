{include file="sections/header.tpl"}

<div class="du-wrap">
    {include file="data_usage/_nav.tpl" duTab="history" duPageTitle="Daily Usage History" duBackUrl="{$_url}plugin/data_usage_admin"}

    <div class="row">
        <div class="col-md-4 col-sm-6 col-xs-12">
            <div class="small-box bg-aqua">
                <div class="inner">
                    <h4 class="text-bold du-num">{$rangeInFmt}</h4>
                    <p>Total Upload</p>
                </div>
                <div class="icon"><i class="ion ion-arrow-up-a" aria-hidden="true"></i></div>
                <span class="small-box-footer">{$startDate} &ndash; {$endDate}</span>
            </div>
        </div>
        <div class="col-md-4 col-sm-6 col-xs-12">
            <div class="small-box bg-green">
                <div class="inner">
                    <h4 class="text-bold du-num">{$rangeOutFmt}</h4>
                    <p>Total Download</p>
                </div>
                <div class="icon"><i class="ion ion-arrow-down-a" aria-hidden="true"></i></div>
                <span class="small-box-footer">{$startDate} &ndash; {$endDate}</span>
            </div>
        </div>
        <div class="col-md-4 col-sm-12 col-xs-12">
            <div class="small-box bg-yellow">
                <div class="inner">
                    <h4 class="text-bold du-num">{$rangeTotalFmt}</h4>
                    <p>Total Usage</p>
                </div>
                <div class="icon"><i class="ion ion-pie-graph" aria-hidden="true"></i></div>
                <span class="small-box-footer">{$startDate} &ndash; {$endDate}</span>
            </div>
        </div>
    </div>

    <div class="box box-primary">
        <div class="box-header with-border">
            <h3 class="box-title">Daily Breakdown</h3>
            <div class="box-tools pull-right">
                <a class="btn btn-success btn-xs" href="{$_url}plugin/data_usage_export&start_date={$startDate|escape:'url'}&end_date={$endDate|escape:'url'}&router={$filterRouter}">
                    <i class="fa fa-download" aria-hidden="true"></i> Export CSV
                </a>
            </div>
        </div>
        <div class="box-body">
            <div class="well well-sm">
                <form method="GET" action="{$_url}plugin/data_usage_history" class="form-inline du-filter-bar">
                    <input type="hidden" name="_route" value="plugin/data_usage_history">
                    <div class="du-filter-group">
                        <label for="du_start_date">From</label>
                        <input type="date" id="du_start_date" name="start_date" class="form-control input-sm" value="{$startDate|escape}">
                    </div>
                    <div class="du-filter-group">
                        <label for="du_end_date">To</label>
                        <input type="date" id="du_end_date" name="end_date" class="form-control input-sm" value="{$endDate|escape}">
                    </div>
                    <div class="du-filter-group">
                        <label for="du_hist_router">Router</label>
                        <select id="du_hist_router" name="router" class="form-control input-sm">
                            <option value="0">All Routers ({count($routers)})</option>
                            {foreach $routers as $r}
                                <option value="{$r->id}" {if $filterRouter == $r->id}selected{/if}>{$r->name|escape}</option>
                            {/foreach}
                        </select>
                    </div>
                    <button type="submit" class="btn btn-sm btn-primary">
                        <i class="fa fa-filter" aria-hidden="true"></i> Filter
                    </button>
                    {if $filterRouter > 0 || $startDate != date('Y-m-01') || $endDate != date('Y-m-d')}
                        <a href="{$_url}plugin/data_usage_history" class="btn btn-sm btn-default">Reset</a>
                    {/if}
                </form>
            </div>

            <div class="table-responsive">
                <table id="datatable" class="table table-bordered table-striped table-hover du-table" width="100%">
                    <thead>
                        <tr>
                            <th>Date</th>
                            <th>Username</th>
                            <th>Service</th>
                            <th>Router</th>
                            <th>MAC Address</th>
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
</div>

{include file="sections/footer.tpl"}

<script>
var duHistoryAjaxUrl = '{$_url}plugin/data_usage_history&ajax=1&start_date={$startDate|escape:"url"}&end_date={$endDate|escape:"url"}&router={$filterRouter}&service={$filterService|escape:"url"}&search={$search|escape:"url"}';
{literal}
$(document).ready(function() {
    $('#datatable').DataTable({
        processing: true,
        serverSide: true,
        ajax: { url: duHistoryAjaxUrl, type: 'GET' },
        columnDefs: [{ orderable: false, targets: [8] }],
        pagingType: 'full_numbers',
        order: [[0, 'desc']]
    });
});
{/literal}</script>
