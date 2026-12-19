<div class="row" id="du-customer-dash-row" style="display:none;">
    <div class="col-md-6" id="du-dash-monthly-wrap">
        <div class="box box-primary box-solid">
            <div class="box-header">
                <h3 class="box-title">Monthly Data Usage</h3>
                <div class="btn-group pull-right">
                    <a href="{$duDash.usageUrl|escape}" class="btn btn-primary btn-xs">Daily Usage</a>
                </div>
            </div>
            <div style="margin-left:5px;margin-right:5px;">
                <table class="table table-bordered table-striped table-hover" style="margin-bottom:0px;">
                    <tr>
                        <td class="small text-primary text-uppercase text-normal">Month</td>
                        <td class="small mb15">{$duDash.monthName|escape}</td>
                    </tr>
                    <tr>
                        <td class="small text-primary text-uppercase text-normal">Total Usage</td>
                        <td class="small mb15"><strong>{$duDash.monthCurFmt|escape}</strong></td>
                    </tr>
                </table>
            </div>
        </div>
    </div>
    <div class="col-md-6" id="du-dash-conn-wrap">
        <div class="box box-primary box-solid">
            <div class="box-header">
                <h3 class="box-title">Connection Details</h3>
                <div class="btn-group pull-right">
                    <span class="label {if $duDash.online}label-success{else}label-default{/if}">
                        {if $duDash.online}Online{else}Offline{/if}
                    </span>
                </div>
            </div>
            <div style="margin-left:5px;margin-right:5px;">
                <table class="table table-bordered table-striped table-hover" style="margin-bottom:0px;">
                    <tr>
                        <td class="small text-primary text-uppercase text-normal">Connection</td>
                        <td class="small mb15">{$duDash.connMeta|escape}</td>
                    </tr>
                    <tr>
                        <td class="small text-primary text-uppercase text-normal">{if $duDash.online}Uptime{else}Last Session{/if}</td>
                        <td class="small mb15">{$duDash.uptime|escape}</td>
                    </tr>
                    <tr>
                        <td class="small text-primary text-uppercase text-normal">IP Address</td>
                        <td class="small mb15">{$duDash.ip|escape}</td>
                    </tr>
                    <tr>
                        <td class="small text-primary text-uppercase text-normal">MAC Address</td>
                        <td class="small mb15">{$duDash.mac|escape}</td>
                    </tr>
                    <tr>
                        <td class="small text-primary text-uppercase text-normal">Session Usage</td>
                        <td class="small mb15"><strong>{$duDash.sessTotalFmt|escape}</strong></td>
                    </tr>
                </table>
            </div>
        </div>
    </div>
</div>
<script>
(function() {
    function mount() {
        var row = document.getElementById('du-customer-dash-row');
        if (!row) return;
        var content = document.querySelector('section.content, .content');
        if (!content) return;
        var cols = content.querySelectorAll('.row > div[class*="col-md-4"]');
        if (cols.length >= 2) {
            var mBox = document.getElementById('du-dash-monthly-wrap').firstElementChild;
            var cBox = document.getElementById('du-dash-conn-wrap').firstElementChild;
            cols[0].appendChild(mBox);
            cols[1].appendChild(cBox);
            row.remove();
        } else {
            content.appendChild(row);
            row.style.display = '';
        }
    }
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', mount);
    } else {
        mount();
    }
})();
</script>
