<style>{literal}
/* Data Usage — minimal theme-safe polish scoped strictly under .du-wrap.
 * Uses native PHPNuxBill AdminLTE / Bootstrap 3 classes for all colors, surfaces & layout.
 */
.du-wrap .du-num {
    font-variant-numeric: tabular-nums;
}
.du-wrap .du-mono {
    font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    font-variant-numeric: tabular-nums;
    overflow-wrap: break-word;
}
.du-wrap .du-nav {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 8px;
    margin-block-end: 16px;
}
.du-wrap .du-nav-tabs {
    display: flex;
    flex-wrap: nowrap;
    align-items: center;
    gap: 6px;
    min-width: 0;
    max-width: 100%;
    overflow-x: auto;
    -webkit-overflow-scrolling: touch;
    scrollbar-width: none;
    padding-block: 2px;
}
.du-wrap .du-nav-tabs::-webkit-scrollbar {
    display: none;
}
.du-wrap .du-nav-tabs > .btn,
.du-wrap .du-nav-tabs > form > .btn {
    flex: 0 0 auto;
    white-space: nowrap;
    padding: 4px 8px;
    font-size: 11px;
    line-height: 1.3;
}
.du-wrap .du-nav-tabs > form {
    flex: 0 0 auto;
    margin: 0;
}
.du-wrap .du-inline-form {
    display: inline-block;
    margin: 0;
}
.du-wrap .du-router-card {
    display: block;
    text-decoration: none;
    color: inherit;
    margin-block-end: 16px;
}
.du-wrap .du-router-card .box {
    margin-block-end: 0;
}
@media (hover: hover) {
    .du-wrap .du-router-card:hover .box {
        opacity: 0.92;
    }
}
.du-wrap .du-router-card.is-loading {
    pointer-events: none;
    opacity: 0.7;
}
.du-wrap .du-table > thead > tr > th {
    padding: 6px 10px;
    font-size: 0.78em;
    letter-spacing: 0.03em;
    text-transform: uppercase;
    white-space: nowrap;
    border-bottom-width: 1px;
}
.du-wrap .du-table > tbody > tr > td {
    padding: 6px 10px;
    vertical-align: middle;
}
.du-wrap .dataTables_wrapper > .du-dt-footer {
    order: 4;
}
.du-wrap .dataTables_wrapper .dataTables_info {
    padding-top: 8px;
}
.du-wrap .dataTables_wrapper .dataTables_paginate {
    text-align: end;
}
.du-wrap .dataTables_wrapper .dataTables_paginate ul.pagination {
    margin: 4px 0 0;
}
.du-wrap .du-filter-bar {
    display: flex;
    flex-wrap: wrap;
    align-items: flex-end;
    gap: 8px;
}
.du-wrap .du-filter-bar .form-group {
    margin-block-end: 0;
}
.du-wrap .du-filter-bar .du-filter-q {
    flex: 1 1 180px;
    min-width: 140px;
}
.du-wrap .du-filter-bar .du-filter-select {
    flex: 0 1 150px;
    min-width: 120px;
}
.du-wrap .du-filter-bar .du-filter-action {
    flex: 0 0 auto;
}
.du-wrap .du-filter-group {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    margin: 0;
}
.du-wrap .du-filter-group label {
    margin: 0;
    white-space: nowrap;
}
.du-wrap .du-chart-box {
    position: relative;
    height: 190px;
    width: 100%;
}
@media (max-width: 767px) {
    .du-wrap .du-tm-footer {
        display: flex;
        gap: 6px;
    }
    .du-wrap .du-tm-footer > .btn {
        flex: 1 1 0;
        margin: 0;
    }
    #du_footer_brand {
        position: static !important;
        transform: none !important;
        display: block;
        margin-top: 4px;
        text-align: center;
    }
    .du-wrap .box-header::before,
    .du-wrap .box-header::after {
        display: none;
        content: none;
    }
    .du-wrap .box-header {
        display: flex;
        flex-wrap: wrap;
        align-items: center;
        justify-content: space-between;
        gap: 6px 10px;
    }
    .du-wrap .box-header > .box-title {
        flex: 1 1 auto;
        min-width: 0;
    }
    .du-wrap .box-header > .box-tools {
        position: static;
        float: none !important;
        display: flex;
        flex-wrap: wrap;
        align-items: center;
        justify-content: flex-end;
        gap: 6px;
        margin-top: 0;
        margin-inline-start: auto;
    }
    .du-wrap .du-filter-bar .du-filter-q,
    .du-wrap .du-filter-bar .du-filter-select,
    .du-wrap .du-filter-bar .du-filter-action {
        flex: 1 1 100%;
    }
    .du-wrap .form-control:not(.input-sm),
    .du-wrap select:not(.input-sm),
    .du-wrap input[type="text"]:not(.input-sm),
    .du-wrap input[type="number"]:not(.input-sm),
    .du-wrap input[type="date"]:not(.input-sm) {
        font-size: 16px;
        min-height: 44px;
    }
}
{/literal}</style>

<nav class="du-nav" aria-label="Data Usage navigation">
    <div class="du-nav-tabs">
        {if !empty($duBackUrl)}
            <a href="{$duBackUrl}" class="btn btn-sm btn-default">
                <i class="fa fa-arrow-left" aria-hidden="true"></i> Back
            </a>
        {/if}
        <a class="btn btn-sm btn-primary{if $duTab == 'dashboard'} active{/if}" href="{$_url}plugin/data_usage_admin">
            <i class="fa fa-dashboard" aria-hidden="true"></i> Dashboard
        </a>
        {* History tab temporarily hidden
        <a class="btn btn-sm btn-info{if $duTab == 'history'} active{/if}" href="{$_url}plugin/data_usage_history">
            <i class="fa fa-calendar" aria-hidden="true"></i> History
        </a>
        *}
        <a class="btn btn-sm btn-info{if $duTab == 'top_users'} active{/if}" href="{$_url}plugin/data_usage_top_users">
            <i class="fa fa-trophy" aria-hidden="true"></i> Top Users
        </a>
        <a class="btn btn-sm btn-info{if $duTab == 'logs'} active{/if}" href="{$_url}plugin/data_usage_logs">
            <i class="fa fa-list-alt" aria-hidden="true"></i> Logs
        </a>
        <a class="btn btn-sm btn-warning{if $duTab == 'scripts'} active{/if}" href="{$_url}plugin/data_usage_scripts">
            <i class="fa fa-cogs" aria-hidden="true"></i> Settings
        </a>
        {if $duTab == 'dashboard' && (!isset($filterRouter) || $filterRouter == 0) && !empty($csrf_token)}
            <form id="syncAllForm" method="POST" action="{$_url}plugin/data_usage_sync" class="du-inline-form">
                <input type="hidden" name="csrf_token" value="{$csrf_token}">
                <input type="hidden" name="router_id" value="0">
                <button type="button" class="btn btn-sm btn-success" onclick="confirmSyncAll()">
                    <i class="fa fa-refresh" aria-hidden="true"></i> Sync All
                </button>
            </form>
        {/if}
    </div>
</nav>
