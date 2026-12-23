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
    justify-content: space-between;
    gap: 10px;
    margin-block-end: 16px;
}
.du-wrap .du-nav-left {
    display: flex;
    align-items: center;
    gap: 10px;
    min-width: 0;
}
.du-wrap .du-nav-title {
    margin: 0;
    font-size: 20px;
    font-weight: 600;
    line-height: 1.25;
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
.du-wrap .du-table th {
    white-space: nowrap;
    text-transform: none;
}
.du-wrap .du-filter-bar {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 10px;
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
    .du-wrap .form-control,
    .du-wrap select,
    .du-wrap input[type="text"],
    .du-wrap input[type="number"],
    .du-wrap input[type="date"] {
        font-size: 16px;
    }
}
{/literal}</style>

<div class="du-nav">
    <div class="du-nav-left">
        {if !empty($duBackUrl)}
            <a href="{$duBackUrl}" class="btn btn-sm btn-default">
                <i class="fa fa-arrow-left" aria-hidden="true"></i> Back
            </a>
        {/if}
        <h3 class="du-nav-title du-page-title">
            <i class="fa fa-area-chart text-primary" aria-hidden="true"></i> {$duPageTitle|default:'Data Usage'}
        </h3>
    </div>
    <nav class="du-nav-tabs" aria-label="Data Usage navigation">
        <a class="btn btn-sm {if $duTab == 'dashboard'}btn-primary{else}btn-default{/if}" href="{$_url}plugin/data_usage_admin">
            <i class="fa fa-dashboard" aria-hidden="true"></i> Dashboard
        </a>
        {* History tab temporarily hidden
        <a class="btn btn-sm {if $duTab == 'history'}btn-primary{else}btn-default{/if}" href="{$_url}plugin/data_usage_history">
            <i class="fa fa-calendar" aria-hidden="true"></i> History
        </a>
        *}
        <a class="btn btn-sm {if $duTab == 'top_users'}btn-primary{else}btn-default{/if}" href="{$_url}plugin/data_usage_top_users">
            <i class="fa fa-trophy" aria-hidden="true"></i> Top Users
        </a>
        <a class="btn btn-sm {if $duTab == 'logs'}btn-primary{else}btn-default{/if}" href="{$_url}plugin/data_usage_logs">
            <i class="fa fa-list-alt" aria-hidden="true"></i> Logs
        </a>
        <a class="btn btn-sm {if $duTab == 'scripts'}btn-primary{else}btn-default{/if}" href="{$_url}plugin/data_usage_scripts">
            <i class="fa fa-cogs" aria-hidden="true"></i> Settings
        </a>
    </nav>
</div>
