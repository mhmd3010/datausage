<?php

// Data Usage CLI Cron Sync
// Crontab example (Ultimate): */5 * * * * php /path/to/system/plugin/datausage/includes/data_usage_cron.php
// Crontab example (Legacy):   */5 * * * * php /path/to/system/plugin/includes/data_usage_cron.php
if (php_sapi_name() !== 'cli') {
    if (realpath($_SERVER['SCRIPT_FILENAME'] ?? '') === __FILE__) {
        http_response_code(403);
        exit('CLI only');
    }
    return;
}

$lockFp = @fopen(sys_get_temp_dir() . '/data_usage_cron.lock', 'c');
if ($lockFp && !flock($lockFp, LOCK_EX | LOCK_NB)) {
    exit(0); // previous sync still running
}

// Auto-detect PHPNuxBill root:
//   Legacy flat install:     system/plugin/includes/data_usage_cron.php           (3 levels up)
//   Ultimate folder install: system/plugin/datausage/includes/data_usage_cron.php (4 levels up)
$rootPath = null;
foreach ([dirname(__DIR__, 3), dirname(__DIR__, 4)] as $candidate) {
    if (is_file($candidate . '/init.php')) {
        $rootPath = $candidate;
        break;
    }
}
if (!$rootPath) {
    fwrite(STDERR, "Data Usage cron: could not locate PHPNuxBill init.php\n");
    exit(1);
}

require_once $rootPath . '/init.php';

if (!function_exists('data_usage_sync')) {
    $pluginMain = is_file(dirname(__DIR__) . '/dataUsage.php')
        ? dirname(__DIR__) . '/dataUsage.php'
        : $rootPath . '/system/plugin/dataUsage.php';
    if (is_file($pluginMain)) {
        require_once $pluginMain;
    }
}

if (function_exists('data_usage_sync')) {
    data_usage_sync(true);
}
