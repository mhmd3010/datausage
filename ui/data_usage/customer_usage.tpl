{include file="customer/header.tpl"}

<div class="row">
    <div class="col-md-12">
        <div class="box box-primary box-solid">
            <div class="box-header">
                <h3 class="box-title">Daily Usage ({$monthName})</h3>
                <div class="box-tools pull-right">
                    <span class="label {if $summary['online']}label-success{else}label-default{/if}">
                        {if $summary['online']}Online{else}Offline{/if}
                    </span>
                </div>
            </div>
            <div class="box-body table-responsive no-padding">
                <table class="table table-bordered table-striped table-hover" style="margin-bottom:0px;">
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
                        {if count($dailyRows) == 0}
                            <tr>
                                <td colspan="5" class="text-center text-muted">No daily usage records yet.</td>
                            </tr>
                        {else}
                            {foreach $dailyRows as $row}
                                <tr>
                                    <td><strong>{$row['usage_date']|escape}</strong></td>
                                    <td>{$row['service']|escape}</td>
                                    <td>{$row['upload_fmt']|escape}</td>
                                    <td>{$row['download_fmt']|escape}</td>
                                    <td><strong>{$row['total_fmt']|escape}</strong></td>
                                </tr>
                            {/foreach}
                        {/if}
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

{include file="customer/footer.tpl"}
