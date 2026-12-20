-- Main monitor
hl.monitor({
    output   = "DP-1",
    mode     = "1920x1080@100",
    position = "0x0",
    scale    = "1",
})

-- Sunshine monitor: disabled by default,
-- enabled only while a Sunshine session is running (see hdmi-toggle.sh)
hl.monitor({
    output   = "HDMI-A-1",
    disabled = true,
})
