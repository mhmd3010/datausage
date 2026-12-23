{include file="customer/header.tpl"}

<div class="row">
    <div class="col-md-12">
        <div class="box box-primary box-solid">
            <div class="box-header with-border">
                <h3 class="box-title">Connection Details</h3>
                <div class="box-tools pull-right">
                    <span class="label {if $summary['online']}label-success{else}label-default{/if}">
                        {if $summary['online']}Online{else}Offline{/if}
                    </span>
                </div>
            </div>
            <div class="box-body no-padding">
                <table class="table table-bordered table-striped table-hover">
                    <tr>
                        <td class="text-primary text-uppercase">Connection</td>
                        <td>{$connMeta|escape}</td>
                    </tr>
                    <tr>
                        <td class="text-primary text-uppercase">{if $summary['online']}Uptime{else}Last Session{/if}</td>
                        <td>{$summary['uptime']|escape}</td>
                    </tr>
                    <tr>
                        <td class="text-primary text-uppercase">IP Address</td>
                        <td>{$summary['ip']|escape}</td>
                    </tr>
                    <tr>
                        <td class="text-primary text-uppercase">MAC Address</td>
                        <td>{$summary['mac']|escape}</td>
                    </tr>
                    <tr>
                        <td class="text-primary text-uppercase">Session Usage</td>
                        <td><strong>{$sessTotalFmt|escape}</strong></td>
                    </tr>
                </table>
            </div>
        </div>
    </div>
</div>

<div class="row">
    <div class="col-md-12">
        <div class="box box-primary box-solid">
            <div class="box-header with-border">
                <h3 class="box-title">Daily Usage ({$monthName})</h3>
                <div class="box-tools pull-right">
                    <span class="label label-info">Month Total: {$monthCurFmt|escape}</span>
                </div>
            </div>
            <div class="box-body table-responsive no-padding">
                <table class="table table-bordered table-striped table-hover">
                    <thead>
                        <tr>
                            <th>Date</th>
                            <th>Service</th>
                            <th>Upload</th>
                            <th>Download</th>
                            <th>Total</th>
                        </tr>
                    </thead>
                    <tbody>
                        {foreach $dailyRows as $row}
                            <tr>
                                <td><strong>{$row['usage_date']|escape}</strong></td>
                                <td>{$row['service']|escape}</td>
                                <td>{$row['upload_fmt']|escape}</td>
                                <td>{$row['download_fmt']|escape}</td>
                                <td><strong>{$row['total_fmt']|escape}</strong></td>
                            </tr>
                        {foreachelse}
                            <tr>
                                <td colspan="5" class="text-center text-muted">No daily usage records yet.</td>
                            </tr>
                        {/foreach}
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

{include file="customer/footer.tpl"}
