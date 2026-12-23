return {
    profiles = {
        default = {
            center = {
                "workspaces",
                "system-stats",
                "omniwm",
            },
            hiddenBar = {
                enabled = false,
            },
            leading = {},
            monitorBarOverrides = {
                {
                    hideEmptyWorkspaces = true,
                    id = "95D95287-115D-416F-8DA9-871D0F547B0E",
                    monitorDisplayUUID = "37D8832A-2D66-02CA-B9F7-8F30A301B230",
                    monitorName = "Built-in Retina Display",
                    notchMode = "splitActiveLeft",
                },
            },
            scheme = "tonalSpot",
            theme = "catppuccin",
            trailing = {},
            widgets = {
                ["battery-details"] = {
                    percent = "inside",
                },
                clock = {
                    icon = true,
                },
                omniwm = {
                    iconColor = "#cba6f7ff",
                },
                workspaces = {
                    compact = true,
                    indicator = "underline",
                    occupiedBackground = false,
                },
            },
            workspaceBar = {
                autoHide = false,
                backgroundOpacity = 0.0,
                fullWidth = false,
                fullWidthNotchMode = "splitAroundNotch",
                height = 28.0,
                hideEmptyWorkspaces = false,
                hoverPreviewsEnabled = false,
                inactiveIconOpacity = 0.5,
                notchActiveZoneWidth = 100.0,
                notchMode = "off",
                notificationBadges = "dot",
                position = "overlappingMenuBar",
                reserveLayoutSpace = false,
                revealHoldMilliseconds = 0.0,
                revealModifier = "off",
                showAccentHighlights = true,
                showItemBackgrounds = false,
                showLabels = true,
                solidBlackBackground = false,
                systemStatsButton = true,
                transparentBackground = false,
                windowLevel = "status",
                yOffset = 3.0,
            },
        },
    },
    weather = {
        city = "Bogotá",
        refresh = 15.0,
        units = "celsius",
    },
}
