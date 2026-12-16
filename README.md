# ⚡ TharunSpeed

Real-time network speed, latency, jitter, and hardware interface diagnostic engine built with Node.js, Express, WebSockets, and multi-stream browser telemetry.

[![Live Demo](https://img.shields.io/badge/Live_Demo-10B981?style=flat-square&logo=netlify&logoColor=white)](https://tkspeed.netlify.app/)
[![Node.js](https://img.shields.io/badge/Node.js-339933?style=flat-square&logo=node.js&logoColor=white)](https://nodejs.org/)
[![Express](https://img.shields.io/badge/Express_4.19-000000?style=flat-square&logo=express&logoColor=white)](https://expressjs.com/)
[![WebSocket](https://img.shields.io/badge/WebSocket_ws_8.17-010101?style=flat-square&logo=socketdotio&logoColor=white)](https://github.com/websockets/ws)
[![PowerShell](https://img.shields.io/badge/Telemetry-PowerShell-5391FE?style=flat-square&logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)
[![License](https://img.shields.io/badge/License-Proprietary-DC2626?style=flat-square)](LICENSE.md)
[![Technical Report](https://img.shields.io/badge/Report-PDF-2563EB?style=flat-square)](REPORT.pdf)

---

## 🖼️ Visual Preview

> Static frontend assets are served from `public/` (with Netlify static deployment configuration in `netlify.toml`), while the full diagnostic backend runs via `server.js` and `get_wifi_info.ps1`.

---

## Existing Solutions & Critical Gaps

- **Single-Stream & Coarse Sampling**: Basic browser speed tests often rely on single-connection downloads or infrequent polling, failing to saturate high-bandwidth links or surface short-lived throughput drops.
- **Blind to Local Hardware & Route State**: Standard web speed testers report only public IP and raw Mbps, without visibility into whether traffic is traversing 2.4 GHz vs. 5 GHz Wi-Fi, wired Ethernet, USB tethering (RNDIS/Apple/Samsung/CDC NDIS), or a mobile hotspot.
- **No Dual-Mode Fallback**: Many diagnostic tools either require a dedicated local backend to function at all or offer no local server mode for low-latency WebSocket and OS-level adapter telemetry.

---

## Proposed Solution

TharunSpeed combines a multi-stream browser telemetry engine (`public/speed-engine.js`) with an optional Node.js/Express + WebSocket backend (`server.js`) and Windows PowerShell adapter inspector (`get_wifi_info.ps1`):
- **Saturated Multi-Stream Benchmarking**: Runs 6 concurrent `fetch` download streams with 45 ms weighted moving-average sampling and 4 concurrent `XMLHttpRequest` upload workers (256 KB payloads), plus 6 high-resolution `performance.now()` latency/jitter samples.
- **OS-Level Interface Classification**: Queries active IPv4 default routes via `Get-NetRoute` in `get_wifi_info.ps1` (with a 2-second TTL cache in `server.js`) to identify Wi-Fi bands, wired Ethernet, USB tethering, and mobile hotspots.
- **Seamless Static Fallback**: Automatically falls back to Cloudflare edge endpoints, `navigator.connection`, and public IP/ISP APIs when deployed statically on Netlify.

---

## Technical Approach & System Architecture

```mermaid
flowchart LR
    UI["Browser UI (public/index.html + app.js)"] --> Engine["SpeedEngine (public/speed-engine.js)"]
    Engine -->|"Multi-stream Download / Upload / Ping"| Edge["Cloudflare Edge or Express API (/api/*)"]
    UI -->|"/api/wifi-diagnostics"| Server["Express 4.19 + ws 8.17 (server.js)"]
    Server -->|"2s TTL Cache"| PS["get_wifi_info.ps1 (Windows NetRoute & Adapter Telemetry)"]
    Server -->|"/api/ipinfo & /api/dns-benchmark"| Net["Public IP/ISP Lookup & DNS Benchmark"]
```

- **Frontend Telemetry (`public/speed-engine.js`, `public/app.js`)**: Orchestrates concurrent download/upload streams, computes weighted moving-average throughput every 45 ms, and sanitizes carrier/ISP metadata with 5G/4G/Broadband classification.
- **Backend & WebSocket Server (`server.js`)**: Exposes `/api/download`, `/api/upload`, `/api/ping`, `/api/dns-benchmark`, `/api/ipinfo` (redundant `ip-api.com` and `ipwho.is` lookups), `/api/wifi-diagnostics`, and a `/ws` WebSocket `ping`/`pong` handler.
- **Hardware Telemetry (`get_wifi_info.ps1`)**: Inspects Windows `Get-NetRoute` metrics and network adapter properties to classify the active interface.

---

## Impact

- **Actionable Root-Cause Diagnostics**: Correlates throughput, latency, and jitter directly with the active physical or tethered interface (e.g., 2.4 GHz congestion vs. 5 GHz or USB tethering) instead of showing isolated speed numbers.
- **Zero-Friction Deployment**: Works both as a static web app on Netlify (`tkspeed.netlify.app`) and as a full local diagnostic suite with OS-level hardware telemetry.

---

## ✨ Key Features

- **Multi-Stream Throughput Benchmarking**: Measures download (6 concurrent `fetch` streams, 45 ms weighted moving-average sampling) and upload (4 concurrent `XMLHttpRequest` workers using 256 KB payloads) against Cloudflare edge endpoints or local `/api/download` and `/api/upload` routes.
- **Latency & Jitter Analysis**: Captures 6 high-resolution HTTP timing samples via `performance.now()` to compute average, minimum, maximum latency, and consecutive-sample jitter, alongside a `/ws` WebSocket `ping`/`pong` handler.
- **Windows Hardware & Interface Telemetry**: Executes `get_wifi_info.ps1` (cached with a 2-second TTL in `server.js`) to inspect active IPv4 default routes (`Get-NetRoute`), classify Wi-Fi 2.4 GHz vs. 5 GHz bands, detect USB tethering (RNDIS/Apple/Samsung/CDC NDIS), identify mobile hotspots, and inspect wired Ethernet adapters.
- **Live Carrier, IP & DNS Diagnostics**: Resolves public IP, ASN, ISP, and location via `/api/ipinfo` (with redundant `ip-api.com` and `ipwho.is` lookups plus client-side fallback), dynamically sanitizes telecom names with 5G/4G/Broadband classification, and provides a `/api/dns-benchmark` endpoint.
- **Dual Runtime & Static Fallback**: Operates with full local Express + PowerShell diagnostics or seamlessly falls back to browser `navigator.connection` and public BGP APIs when hosted statically on Netlify.

---

## 🛠️ Tech Stack

| Layer | Technology | Role in Repository |
| :--- | :--- | :--- |
| **Runtime & Server** | Node.js, Express `^4.19.2`, CORS `^2.8.5` | HTTP streaming (`/api/download`, `/api/upload`), `/api/ping`, `/api/dns-benchmark`, `/api/ipinfo`, and static serving (`server.js`) |
| **Real-Time Messaging** | WebSocket (`ws ^8.17.1`) | `/ws` WebSocket endpoint for low-overhead `ping`/`pong` telemetry (`server.js`) |
| **Frontend Engine** | Vanilla JavaScript (`ES6+`), HTML5, CSS3 | Multi-stream `SpeedEngine`, 45 ms live UI updates, carrier sanitizer, and responsive UI (`public/`) |
| **Hardware Telemetry** | Windows PowerShell | Active route metric sorting, Wi-Fi band, USB tethering, and hotspot detection (`get_wifi_info.ps1`) |
| **Deployment** | Netlify (`netlify.toml`) | Static frontend publishing (`public/`) with cache-control headers |

---

## 👨‍💻 Author & Links

<table border="0" itemscope itemtype="https://schema.org/Person">
  <tr>
    <td width="130" align="center" valign="middle">
      <img src="https://github.com/Tharun4743.png" width="105" style="border-radius: 6px;" alt="Tharunkumar K — Full Stack Developer & AI Systems Engineer at V.S.B. Engineering College" title="Tharunkumar K — V.S.B. Engineering College (VSBEC)" itemprop="image" />
    </td>
    <td>
      <h3 itemprop="name">Tharunkumar K</h3>
      <p>
        <b itemprop="jobTitle">Full-Stack Systems Engineer &amp; AI/ML Developer</b> | <b>V.S.B. Engineering College (VSBEC)</b><br/>
        🎓 <b>B.Tech in Information Technology</b> — <b>V.S.B. Engineering College, Karur</b> (Batch 2024–2028)<br/>
        💼 <b>Full-Stack Engineering Intern</b> — <b>Neura Global</b> (Certificate ID: <code>NG/SIP/2026/015</code>) · <b>Software Intern</b> — <b>Infosys Springboard</b><br/>
        🏆 <b>1st Place Winner</b> — <b>Code Thugs 2K26</b> | 🥉 <b>3rd Prize</b> — <b>Neural Minds AI/ML Hackathon</b><br/>
        🇮🇳 <b>National Finalist</b> — <b>Odoo × NMIT 2026 &amp; India Innovates 2026</b> | 🚀 <b>SIH 2025 &amp; 2026 Top 50 Nominee</b>
      </p>
      <p>
        🚀 <b>Flagship Engineering Systems:</b><br/>
        • ⚡ <b>GOAT Code Editor (GOAT-CE)</b> — Real-Time Collaborative Web IDE, WebRTC Voice Mesh &amp; AI &nbsp;<a href="https://github.com/Tharun4743/GOAT-CE"><img src="https://img.shields.io/badge/Code-181717?style=flat-square&logo=github&logoColor=white" alt="Code" /></a>&nbsp;<a href="https://goatcode-editor.onrender.com"><img src="https://img.shields.io/badge/Live_Demo-10B981?style=flat-square&logo=vercel&logoColor=white" alt="Live Demo" /></a><br/>
        • 🏛️ <b>VSBEC IT Vault (TaskManager)</b> — Institutional Task Governance, Coding Sandbox &amp; LeetCode/GitHub Sync &nbsp;<a href="https://github.com/Tharun4743/taskmanager"><img src="https://img.shields.io/badge/Code-181717?style=flat-square&logo=github&logoColor=white" alt="Code" /></a>&nbsp;<a href="https://taskmanagervsbec.vercel.app/"><img src="https://img.shields.io/badge/Live_Demo-10B981?style=flat-square&logo=vercel&logoColor=white" alt="Live Demo" /></a><br/>
        <a href="https://tharunkumark4743.netlify.app/"><img src="https://img.shields.io/badge/Portfolio-0284c7?style=flat-square&logo=googlechrome&logoColor=white" alt="Portfolio" /></a>&nbsp;
        <a href="https://github.com/Tharun4743"><img src="https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" /></a>&nbsp;
        <a href="https://www.linkedin.com/in/tharunkumark4743"><img src="https://img.shields.io/badge/LinkedIn-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>&nbsp;
        <a href="https://leetcode.com/u/Tharunkumar__K/"><img src="https://img.shields.io/badge/LeetCode-FFA116?style=flat-square&logo=leetcode&logoColor=white" alt="LeetCode" /></a>&nbsp;
        <a href="mailto:tharunkumark42007@gmail.com"><img src="https://img.shields.io/badge/Email-EA4335?style=flat-square&logo=gmail&logoColor=white" alt="Email" /></a>
      </p>
    </td>
  </tr>
</table>

---

## 🔒 License

This repository is proprietary and strictly restricted software. See [LICENSE.md](LICENSE.md) for full terms and [REPORT.pdf](REPORT.pdf) for the accompanying technical report.

<!--
SEO & Recruiter Metadata:
Project: TharunSpeed
Author: Tharunkumar K (Tharun4743)
Institution: V.S.B. Engineering College (VSBEC), Karur — B.Tech Information Technology (2024–2028)
Category: Network Diagnostics, Real-Time Web Telemetry, Full-Stack Systems Engineering
Keywords: TharunSpeed, Tharunkumar K, Tharun4743, Node.js, Express, WebSocket, Network Speed Tester, Latency, Jitter, Wi-Fi 5 GHz 2.4 GHz Diagnostics, USB Tethering Detection, PowerShell NetRoute Telemetry, Cloudflare Speed Test, VSBEC
-->