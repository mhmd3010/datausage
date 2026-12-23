<div class="row" id="du-customer-dash-row" style="display:none;">
    <div class="col-md-4" id="du-dash-monthly-wrap">
        <div class="box box-primary box-solid">
            <div class="box-header with-border">
                <h3 class="box-title">Monthly Data Usage</h3>
                <div class="box-tools pull-right">
                    <a href="{$duDash.usageUrl|escape}" class="btn btn-primary btn-xs">Details</a>
                </div>
            </div>
            <div class="box-body no-padding">
                <table class="table table-bordered table-striped table-hover">
                    <tr>
                        <td class="text-primary text-uppercase">Month</td>
                        <td>{$duDash.monthName|escape}</td>
                    </tr>
                    <tr>
                        <td class="text-primary text-uppercase">Total Usage</td>
                        <td><strong>{$duDash.monthCurFmt|escape}</strong></td>
                    </tr>
                </table>
            </div>
        </div>
    </div>
</div>
<script>{literal}
(function() {
    function mount() {
        var row = document.getElementById('du-customer-dash-row');
        if (!row) return;
        var content = document.querySelector('section.content, .content');
        if (!content) return;
        var col = content.querySelector('.row > div[class*="col-md-4"]');
        if (col) {
            var mBox = document.getElementById('du-dash-monthly-wrap').firstElementChild;
            var firstBox = col.firstElementChild;
            if (firstBox && firstBox.nextSibling) {
                col.insertBefore(mBox, firstBox.nextSibling);
            } else {
                col.appendChild(mBox);
            }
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
{/literal}</script>
