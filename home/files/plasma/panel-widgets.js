// Plasma desktop script, run at login by home/plasma.nix.
// Adds missing widgets to the bottom panel and sets the keys below, leaving
// everything else on the panel alone.
const widgets = [
  {
    type: "org.kde.plasma.systemmonitor.cpu",
    config: {
      Appearance: {
        chartFace: "org.kde.ksysguard.linechart",
        showTitle: false,
        title: "Total CPU Use",
      },
      SensorColors: { "cpu/all/usage": "61,174,233" },
      Sensors: {
        highPrioritySensorIds: '["cpu/all/usage"]',
        lowPrioritySensorIds: '["cpu/all/cpuCount","cpu/all/coreCount"]',
        totalSensors: '["cpu/all/usage"]',
      },
    },
  },
  {
    type: "io.github.platforges.aiusage",
    config: {
      Appearance: {
        claudeColor: "#D97757",
        compactMode: true,
        showBothProviders: true,
      },
    },
  },
];

const panel = panels().find((p) => p.location === "bottom");
if (panel) {
  for (const { type, config } of widgets) {
    if (!knownWidgetTypes.includes(type)) continue;

    let widget = panel.widgets(type)[0];
    if (!widget) {
      widget = panel.addWidget(type);
      const separator = panel.widgets("org.kde.plasma.marginsseparator")[0];
      if (separator) widget.index = separator.index;
    }

    for (const group in config) {
      widget.currentConfigGroup = [group];
      for (const key in config[group]) widget.writeConfig(key, config[group][key]);
    }
    widget.reloadConfig();
  }
  print("panel-widgets: ok");
}
