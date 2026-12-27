# Changelog

## 1.7.7 — 2026-12-27

### Changed
- Extracted the duplicated pure-SVG chart renderer across `user_details.tpl`, `customer_usage.tpl`, and `hook_customer_view.tpl` into a single shared `ui/data_usage/_chart.tpl` helper (`duRenderAreaChart`), cutting ~300 lines of repeated JS and escaping chart labels inside SVG/tooltips.

## 1.7.6 — 2026-12-27

### Changed
- Added request-scoped caching for `data_usage_init_db()` and `data_usage_*` config values to reduce repeated queries per request.
- Switched CLI `--cron` concurrency lock from `/tmp` `flock()` to MySQL `GET_LOCK()` / `RELEASE_LOCK()`.
- Moved log table capping (`LIMIT 3000`) out of `data_usage_log()` into `data_usage_auto_prune_logs()` so writes stay fast.
- Added composite index `idx_logs_event_id (event_type, id)` on `tbl_data_usage_logs` (DB schema `1.0.8`) for faster Activity/Sync log pagination.
- Selected only `id, name` on filter dropdown router queries where full router rows aren't needed.
- Clamped displayed latest version in **Plugin Updates** to at least the installed version when ahead of remote.
- Escaped update card values and webhook URLs in `scripts.tpl`.

## 1.7.5 — 2026-12-27

### Changed
- Aligned `#trafficModal` header controls to Bootstrap 3 grid classes (`row` / `col-xs-5` / `col-xs-7`) and `#deleteLogsModal` to standard `modal-dialog` and footer button sizing.
- Applied danger confirm styling and `focusCancel: true` on destructive confirmation dialogs (`Disconnect`, `Delete All Logs`, `Remove` profile scripts).

## 1.7.4 — 2026-12-27

### Changed
- Separated **Activity Logs** (default) and **Sync Logs** (`batch-sync`, `single-sync`, `cron-sync`) on the **Logs** page with scope-aware Event filters, pagination, and **Delete Logs**.

## 1.7.3 — 2026-12-27

### Added
- Added a **Plugin Updates** card on **Settings** with automatic 6-hour caching, manual **Check for Updates**, and **View Changelog** link (reads `raw.githubusercontent.com` directly, treats `HTTP 404` as up to date).
- Added a global processing overlay spinner in `_nav.tpl` for links and form submissions.

### Changed
- Highlighted the active navigation tab, dimmed inactive tabs, added mobile auto-scroll to the active tab, and enabled history-aware **Back** navigation.
- Simplified `README.md` layout and installation instructions.

### Fixed
- Fixed CLI `--cron` crashing with function redeclaration errors on PHPNuxBill Legacy by loading `config.php`, `system/orm.php`, `PEAR2/Autoload.php`, `tbl_appconfig`, and timezone directly instead of `init.php`.

## 1.7.2 — 2026-12-24

### Fixed
- Fixed incoming MikroTik webhooks (`data_usage_webhook`, `data_usage_collector`, `data_usage_api`, `dataUsage_webhook`) redirecting to `/login` (`HTTP 302`) on installs that enforce route auth by registering them with `register_route(..., 'public')` instead of customer `register_menu()`.

## 1.7.1 — 2026-12-24

### Changed
- Polished all live traffic and usage history SVG charts with smooth cubic curves, soft vertical gradient fills, and halo hover dots (behavior, crosshair, tooltip, and legend toggles unchanged).

## 1.7.0 — 2026-12-24

### Changed
- Removed DataTables from Dashboard, User Details, and Logs and switched to plain Bootstrap 3 tables with server-side pagination (`15` per page) using PHPNuxBill's native `pagination.tpl`.
- Added a clean `Search / Service / Status` GET filter bar on the Dashboard router view.
- Colored Dashboard row action buttons semantically (`Refresh` default, `Disconnect` danger, `Details` primary).
- Fixed `All-Time Usage` on User Details to sum all sessions across pages instead of only the first page.

## 1.6.2 — 2026-12-24

### Fixed
- Fixed DataTables info & pagination appearing above the table on flex-based themes (such as Horizon) by adding `.du-dt-footer` with `order: 4` on Dashboard, User Details, Logs, and History.

## 1.6.1 — 2026-12-24

### Changed
- Aligned footer brand placement to the right edge of the footer across themes.
- Updated table headers to compact uppercase (`0.78em`, `6px 10px` padding) and removed the external DataTables Bootstrap CDN stylesheet so custom themes render tables cleanly.
- Removed the nested `.well` border around the Dashboard Service/Status filter bar.
- Toned down Dashboard row action buttons (`Refresh`, `Disconnect`, `History`) to neutral `btn-default`.

## 1.6.0 — 2026-12-23

### Added
- **24h / 7d / 30d / 1y Usage History chart** on both admin **User Details** and customer **Usage History** pages (pure-SVG crosshair chart, blue Download / green Upload, clickable legend toggles, `Total / Avg / Max` summary).
- Added `tbl_data_usage_hourly` table (DB schema `1.0.7`) to store hourly deltas with automatic 30-day pruning.

### Changed
- Extracted shared `data_usage_build_usage_charts()` helper reused by both admin and customer views, and removed the last Chart.js dependency from the plugin.
- Renamed the customer dashboard card to **Monthly Usage**, matched its font size to adjacent cards, and anchored it immediately below **Account Information** regardless of theme column layout.
- Cleaned up the customer **Daily Usage** box header (`Daily Usage` + `<Month>: <Total>` badge) and restored square table corners matching the core system.

## 1.5.3 — 2026-12-23

### Changed
- Tightened the Live Traffic modal layout on mobile: compact single-row `Window` select (hidden label, `sr-only`), right-aligned stacked **Down / Up** legend with 2-decimal precision, stacked **Min / Avg / Max** rows (no vertical jumping), **Live** badge moved to the right of the header (removed `×`), and **Pause** removed so **Clear**, **Restart**, and **Close** share equal width on mobile.

### Fixed
- Fixed DataTables controls (`Show`, `Search`, `Showing`, and pagination) scrolling horizontally off-screen on mobile across Dashboard, User Details, Logs, and History by moving `.table-responsive` inside DataTables' `dom` option.

## 1.5.2 — 2026-12-23

### Changed
- Renamed the customer portal sidebar menu from **Data Usage** to **Usage History** and moved the **Monthly Data Usage** widget right below Account Information.
- Customer View card buttons now sit in 1 row on desktop/tablet and a 2×2 grid on mobile (`col-xs-6 col-sm-3`).
- Moved **Check Live Status**, **Monitor Traffic**, and **Disconnect** to the top-right flex header row on User Details.

### Fixed
- Moved `dataUsage.php` and `ui/data_usage/*.tpl` back to the repository root so PHPNuxBill Legacy's official Plugin Manager installer (`install/plugin/<id>`) extracts them directly into `system/plugin/` instead of a nested `system/plugin/plugin/` folder.

## 1.5.1 — 2026-12-23

### Changed
- Matched the core system's compact scrollable nav bar and moved **Sync All** into the nav bar (removed the separate button below the router cards).
- Matched the core system's stacked full-width filter layout on **Top Users** and **Logs** (no nested `.well` box).
- Removed the duplicate page heading inside `_nav.tpl` so only PHPNuxBill's main heading shows.
- Renamed **System Events** / **Data Usage - Event Logs** to **Logs**.
- Removed the redundant **Online** badge next to **Users & Sessions**.
- Switched the `customers/view` footer actions to a clean Bootstrap 3 `col-xs-6` 2×2 grid.

### Fixed
- Fixed overlapping `.box-tools` buttons and titles on mobile (`360px`) across Dashboard, User Details, Logs, and Settings.
- Fixed colliding x-axis date labels on the **Last 30 Days Usage** bar chart on mobile (`4` ticks under `576px`).
- Converted live traffic legend toggles to native `<button type="button" aria-pressed="...">` for keyboard accessibility.

## 1.5.0 — 2026-12-23

### Added
- **Top Users page:** Added a ranked Top 50 leaderboard with Period (`Today`, `Last 7 Days`, `This Month`, `Last 30 Days`), Router, and Service filters.
- **30-Day Usage Bar Chart:** Added a stacked Download/Upload chart on the User Details page and removed the old Daily Usage modal.
- **Disconnect button on Customer View:** Added a CSRF-protected **Disconnect** button on the admin `customers/view` card and renamed **Full Usage** to **Details**.

### Changed
- Rebuilt all plugin templates using native PHPNuxBill AdminLTE/Bootstrap 3 classes and a shared `_nav.tpl` bar (no custom theme color overrides) so custom themes won't break.
- Switched live traffic graphs to a lightweight pure-SVG chart with a fixed right-anchored time window, blue/green colors, clickable Download/Upload legend toggles, and a side-flipping crosshair tooltip for both desktop and mobile.
- Hidden the **History** tab from the toolbar for now (route kept intact).
- Made developer attribution theme-safe (footer link + clickable page title modal, no auto-popup).
- Reused PHPNuxBill core `Mikrotik::removePpoeActive()` / `Mikrotik::removeHotspotActiveUser()` helpers and centralized session upsert logic in one helper.

### Fixed
- Fixed DataTables Invalid JSON error on the History page caused by `trim($_GET['search'])` receiving an array.
- Fixed live traffic modal continuing to poll RouterOS when the user is offline, and disabled **Monitor Traffic** when offline.
- Fixed Manual Scripts accordion not opening on the Settings page.
- Fixed undefined `$sessionId` in `single-sync`, undefined `$totalPages`/`$totalRecords` in History, `Admin::_info()->username` array access in Clear Logs, swapped log arguments on poller remove, and extra cron sync argument.
- Enforced POST-only CSRF on Clear Logs and poller install/remove, and added missing audit logs for router write actions.
- Reused open RouterOS API clients during dashboard checks to avoid duplicate connections.
- Removed white dot icons from Online/Offline badges across the plugin.

## 1.4.0 — 2026-12-21

### Changed
- Aligned plugin layout with PHPNuxBill Legacy's native `plugin/` installer format (same as EPONManager): `plugin/dataUsage.php` + `plugin/ui/data_usage/*.tpl`.
- Moved CLI cron sync inline into `dataUsage.php --cron` (with a per-install non-blocking lock file) and removed `includes/data_usage_cron.php`.
- Removed `plugin.json` and always register menus/routes via `register_menu()`.
- Standardized the PHP file header comment.
- Replaced `'w'` redirect toast statuses with `'e'` so partial/validation errors show honestly in PHPNuxBill (which renders any non-`'s'` status as a red error toast).

## 1.3.0 — 2026-12-21

### Changed
- Kept `dataUsage.php` and `plugin.json` at the repo root so both **Legacy** (`glob('system/plugin/*.php')`) and **Ultimate** (`PluginLoader` folder plugin) work out of the box from one repo.
- Moved `cron_sync.php` to `includes/data_usage_cron.php` (now the only root PHP file is `dataUsage.php`), and auto-detects `init.php` for both Legacy and Ultimate installs.
- Removed unused empty folders (`assets/`, `controllers/`, `lan/`).
- Added full `routes` and `menus` declarations to `plugin.json`.
- On Ultimate, menus and routes are registered only from `plugin.json` to avoid duplicate sidebar entries; PHP `register_menu()` runs only on Legacy.
- Replaced core `Csrf::` calls with a dedicated session CSRF token helper so forms work reliably even on Legacy installs where `csrf_enabled` is off.
- Cleaned up admin templates to use core Bootstrap/AdminLTE classes instead of hardcoded inline colors.

## 1.2.1 — 2026-12-20

### Fixed
- Added a duplicate-load guard (`if (defined('DATA_USAGE_PLUGIN_VERSION')) return;`) at the top of `dataUsage.php` to prevent `Cannot redeclare` HTTP 500 crashes when duplicate plugin folders exist on case-sensitive Linux servers.
- Aligned `plugin.json` `"slug"` to `"datausage"` to match the GitHub repository name (`mhmd3010/datausage`) for clean Marketplace installs/uninstalls.
- Linked author credit (`mahmud`) to `https://t.me/mhmd_3010` without underline in `hook_customer_view.tpl`.

## 1.2.0 — 2026-12-20

### Added
- **Customer Dashboard:** Added **Monthly Data Usage** card matching native AdminLTE `box` styling (tucked into multi-column desktop grids) with a **Details** link.
- **Customer Portal `Data Usage` Page:** Added under `AFTER_ORDER` sidebar menu showing **Connection Details** (with live Online/Offline & Uptime check) and **Daily Usage (Last 60 Days)**.
- **Admin `customers/view`:** Added **Connection Details** card with inline **Refresh** and **Live Traffic** graph, extracted into Smarty templates (`hook_customer_view.tpl`, `hook_customer_dashboard.tpl`, `customer_usage.tpl`).
- **Live Traffic Poll Setting:** Added configurable polling interval (`200 ms` – `5000 ms`) in Data Usage Settings.
- Added `preview.png` screenshot to `README.md`.

### Fixed
- **Legacy PHPNuxBill (`2025.10.25` / `master`) compatibility:**
  - Auto-register plugin `ui/` directory via `data_usage_ensure_template_dir()` to prevent `Unable to load template 'file:data_usage/dashboard.tpl'`.
  - Fixed `cron_sync.php` returning `CLI only` on every page load when included by legacy `init.php`.
  - Added AdminLTE fallback layout and placement for `customers/view` when `.cv-tabs` is absent.
  - Updated Chart.js options (`grid.drawBorder: false`) for Chart.js v3.5.1 & v4 compatibility and added a notice when Chart.js is not loaded.
- **Live Traffic Graph:** Styled to match PHPNuxBill's `Uplink traffic` chart, locked axis dimensions (`afterFit`) to prevent resizing/clipping, and disabled/stopped Live Traffic when the user is offline.
- **Dashboard Refresh:** Fixed `refreshRow()` to update table cells by column index so server-side DataTable rows refresh properly.

## 1.1.5 — 2026-12-15
- Fixed uptime display in `customers/view`, simplified Connection Details card, and added inline Refresh & Live Traffic controls.
- Fixed plugin route registration (`register_route`) and delegated MikroTik connections to `Mikrotik::getClient()`.
- Added Pause/Resume, Clear, window selector, and offline/error states to the Live Traffic modal.
