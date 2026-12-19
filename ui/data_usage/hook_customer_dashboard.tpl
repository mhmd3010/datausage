<div class="row" id="du-customer-dash-row" style="display:none;">
    <div class="col-md-4" id="du-dash-monthly-wrap">
        <div class="box box-primary box-solid">
            <div class="box-header">
                <h3 class="box-title">Monthly Data Usage</h3>
                <div class="btn-group pull-right">
                    <a href="{$duDash.usageUrl|escape}" class="btn btn-primary btn-xs">Details</a>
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
</div>
<script>
(function() {
    function mount() {
        var row = document.getElementById('du-customer-dash-row');
        if (!row) return;
        var content = document.querySelector('section.content, .content');
        if (!content) return;
        var col = content.querySelector('.row > div[class*="col-md-4"]');
        if (col) {
            var mBox = document.getElementById('du-dash-monthly-wrap').firstElementChild;
            col.appendChild(mBox);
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
