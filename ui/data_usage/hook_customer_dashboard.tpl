<div class="row" id="du-customer-dash-row" style="display:none;">
    <div class="col-md-6 col-xs-12" id="du-dash-monthly-wrap">
        <div class="box box-primary box-solid">
            <div class="box-header with-border">
                <h3 class="box-title">Monthly Usage</h3>
                <div class="box-tools pull-right">
                    <a href="{$duDash.usageUrl|escape}" class="btn btn-primary btn-xs">Details</a>
                </div>
            </div>
            <div class="box-body no-padding">
                <table class="table table-bordered table-striped table-hover" style="margin-bottom:0;">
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
<script>{literal}
(function() {
    function duMountDash() {
        var row = document.getElementById('du-customer-dash-row');
        var wrap = document.getElementById('du-dash-monthly-wrap');
        if (!row || !wrap || !wrap.firstElementChild) return;
        var content = document.querySelector('section.content, .content');
        if (!content) return;

        var mBox = wrap.firstElementChild;
        var target = null;
        var boxes = content.querySelectorAll('.box, .panel');
        for (var i = 0; i < boxes.length; i++) {
            var b = boxes[i];
            if (b === mBox || row.contains(b)) continue;
            var h = b.querySelector('.box-title, .panel-title, h3, h4');
            var txt = h ? (h.textContent || '').toLowerCase() : '';
            if (txt.indexOf('account information') !== -1) {
                target = b;
                break;
            }
        }

        if (target && target.parentNode) {
            target.parentNode.insertBefore(mBox, target.nextSibling);
            row.remove();
            return;
        }

        content.appendChild(row);
        row.style.display = '';
    }
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', duMountDash);
    } else {
        duMountDash();
    }
})();
{/literal}</script>
