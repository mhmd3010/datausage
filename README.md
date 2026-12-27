<div align="center">
  <a href="https://github.com/Safouene1/support-palestine-banner/blob/master/Markdown-pages/Support.md">
    <img src="https://raw.githubusercontent.com/Safouene1/support-palestine-banner/master/StandWithPalestine.svg" alt="StandWithPalestine">
  </a>
</div>

<h1 align="center">Data Usage</h1>

<p align="center">
  <strong>Real-time Session Tracking &amp; Bandwidth Monitoring for PHPNuxBill</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/PHP-8.2%2B-777BB4?style=flat-square&logo=php&logoColor=white" alt="PHP Version">
  <img src="https://img.shields.io/badge/PHPNuxBill-Legacy-3B82F6?style=flat-square" alt="PHPNuxBill">
  <img src="https://img.shields.io/badge/MikroTik-RouterOS-293239?style=flat-square" alt="MikroTik RouterOS">
  <img src="https://img.shields.io/badge/License-MIT-FF6655?style=flat-square" alt="License">
</p>

<p align="center">
  <img src="preview.png" alt="Data Usage Preview">
  <br>
  <em>Shown with Theme Horizon.</em>
</p>

## Features

- **Dashboard:** Multi-router overview with live online counts, search/service/status filters, and server-side pagination (`15/page`).
- **Live Traffic & Usage History:** Pure-SVG smooth area charts with crosshair tooltips, legend toggles, live traffic monitoring, and `24h / 7d / 30d / 1y` usage history.
- **Top Users:** Ranked Top 50 leaderboard with Period (`Today`, `Last 7 Days`, `This Month`, `Last 30 Days`), Router, and Service filters.
- **Customer Integration:** **Connection Details** card on admin `customers/view` (Refresh, Traffic, Disconnect, Details), **Monthly Usage** widget on customer dashboard, and customer **Usage History** page.
- **Hybrid Sync Engine:** Combines PPPoE/Hotspot profile scripts (`on-up`/`on-down`), on-router scheduler poller, and manual/cron sync with counter-reset-safe delta accounting.
- **Admin Controls & Logs:** One-click disconnect, configurable log retention, activity logs viewer, dedicated session CSRF protection, and optional webhook token security.

---

## Compatibility

Built for **MikroTik RouterOS** (**PPPoE &amp; Hotspot**) on **PHPNuxBill Legacy** using native AdminLTE / Bootstrap 3 classes for clean compatibility with custom themes.

---

## Install

Install from the **official Plugin Manager** in PHPNuxBill, or download the release **ZIP** and upload it in **Plugin Manager**.

Tables are created automatically when you open the plugin. Copy the cron command and deploy router scripts from **Data Usage → Settings**.

*(Optional)* Set `data_usage_webhook_token` in `tbl_appconfig` to require a token on incoming webhook requests.

---

## Support

[![Telegram](https://img.shields.io/badge/Telegram-26A5E4?style=for-the-badge&logo=telegram&logoColor=white)](https://t.me/mhmd_3010)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/mhmd3010)
