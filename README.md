# farmalink-uptime

Every 15 min a GitHub-hosted runner checks `https://www.farmalink.com.tr/` and
`https://api.farmalink.com.tr/health` (two probes 60 s apart). If either is down it sends one Telegram
alert, then a 🟢 when it recovers. It does not depend on the office Mac or the VPS.
Only public URLs live here, with no other data.
