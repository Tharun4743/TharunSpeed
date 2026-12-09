# TharunSpeed — Node.js Network Speed & Wi-Fi Diagnostics

[![Node.js](https://img.shields.io/badge/Runtime-Node.js-339933?style=flat-square&logo=node.js&logoColor=white)](https://nodejs.org/)
[![Express](https://img.shields.io/badge/Backend-Express_4.19_%2B_ws-000000?style=flat-square&logo=express&logoColor=white)](https://expressjs.com/)

A **Node.js + Express (`^4.19.2`) + WebSocket (`ws ^8.17.1`)** network speed and Wi-Fi diagnostics application (`server.js`, `public/`, `get_wifi_info.ps1`).

---

## ⚙️ Technical Approach & System Architecture

```mermaid
flowchart LR
    Browser["public/ Frontend"] --> Express["Express 4.19 + ws 8.17 Server (server.js)"]
    Express --> PS["get_wifi_info.ps1 (Windows Wi-Fi Telemetry)"]
```

---

## 🔒 License

Governed by [LICENSE.md](LICENSE.md). • [Technical Report](REPORT.pdf)
