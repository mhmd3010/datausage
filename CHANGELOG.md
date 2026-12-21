# Changelog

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
