# Panel Volume for KDE Plasma 6

A small widget that lets you change the volume by scrolling the mouse wheel **anywhere on the panel** it sits on.

- Uses the same step size, maximum and on-screen pop-up as your keyboard's volume keys. Hold **Shift** for 1% steps.
- **The icon can be hidden.** The widget then takes no space, and scrolling still works.
- Click the icon for a volume slider, or middle-click it to mute.
- Clicks, tooltips and drags on your other widgets work as before.

Needs Plasma 6.2 or newer. Made on CachyOS.

## Install

```sh
curl -LO https://github.com/flesheatingbug/panel-volume/raw/main/releases/panel-volume.plasmoid
kpackagetool6 -t Plasma/Applet -i panel-volume.plasmoid
```

Then right-click your panel, choose **Add Widgets…**, search for **Panel Volume** and drag it onto the panel.

You can also get the file from the [Releases page](https://github.com/flesheatingbug/panel-volume/releases), or install from source with `./install.sh`.

## Update

Download the file again as above, then:

```sh
kpackagetool6 -t Plasma/Applet -u panel-volume.plasmoid
systemctl --user restart plasma-plasmashell
```

## Hiding the icon

Untick **Show icon in panel** in the widget's popup or settings. To get it back, enter the panel's Edit Mode, where the icon always shows, and open the widget's settings.

## Settings

| Setting | Default | What it does |
| --- | --- | --- |
| Scroll anywhere on the panel to change the volume | On | When off, only scrolling on the icon changes the volume |
| Also over widgets that use the wheel themselves | On | When off, widgets with their own scrolling, such as a task manager that switches windows, keep it |
| Reverse the scroll direction | Off | Scroll down for louder |
| Change by 1% at a time | Off | Fine steps without holding Shift |
| Show icon in panel | On | Shows or hides the widget's icon |

## Uninstall

Remove it from the panel in Edit Mode, then:

```sh
kpackagetool6 -t Plasma/Applet -r org.flesheatingbug.panelvolume
```

## Development

`./build.sh` builds `releases/panel-volume.plasmoid`. To release a new version, change `Version` in `package/metadata.json`, run `./build.sh` and push to `main`. A workflow then publishes the GitHub release.

## Licence

GPL-2.0-or-later, see [LICENSE](LICENSE).
