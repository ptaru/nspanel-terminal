# NSPanel terminal

Custom firmware for the Nextion display inside the Sonoff NSPanel that lets the ESP32 draw arbitrary pixels and receive touch input over UART, along with an ESPHome component that lets you use it with LVGL.

| Panel | Geometry | Display firmware |
| --- | --- | --- |
| EU landscape | 454×320 | [`terminal-eu.tft`](firmware/terminal-eu.tft) |
| US portrait | 320×480 | [`terminal-us.tft`](firmware/terminal-us.tft) |

I personally only own an EU NSPanel so the US firmware is untested (but should work), [there's more info here](firmware/README.md).

## Install

1. Choose the [EU](examples/panel.yaml) or [US](examples/panel-us.yaml) ESPHome example. Copy `examples/secrets.yaml.example` to `examples/secrets.yaml` and set your credentials.
2. Serve the matching TFT over HTTP with content length and byte-range support, set `tft_url`.
3. Flash the ESP32 configuration, then call its `upload_tft` API action. Keep power stable until the transfer finishes, then check rendering and touch.

Use the component and TFT from the same release. The examples pin `v0.8.0` (TFT v94); the `main` branch uses v95, so build or pin the component from the same revision when using them. For local builds, see [component configuration](examples/README.md#working-on-the-component). The component owns the display UART; do not share it with another Nextion component.

## Rendering

Use `lvgl:` widgets and `lvgl.page.show`. Standard ESPHome display `lambda:` and `pages:` rendering are unsupported. See [component configuration](components/nspanel_terminal/README.md) for settings, API calls and optional LVGL IRAM placement.

For non-LVGL display drawing, pin the component to `github://ptaru/nspanel-terminal@v0.6.0` and use that tag's [configuration documentation](https://github.com/ptaru/nspanel-terminal/tree/v0.6.0) and matching TFT. That version supports display lambdas and pages and requires PSRAM. Its TFT is incompatible with the current component as it uses an older revision of the protocol that is a bit slower.

## Documentation

- [Building](docs/BUILDING.md): compile and verify both TFTs offline.
- [Firmware internals](docs/FIRMWARE.md) and [protocol](docs/PROTOCOL.md): display implementation and UART format.
- [Examples](examples/README.md) and [optional keyboard](components/button_keyboard/README.md): ESPHome configuration.
- [Contributing](CONTRIBUTING.md) and [changelog](CHANGELOG.md).

Code is MIT licensed; see [LICENSE](LICENSE). The TFTs contain the Nextion runtime; see [NOTICE](NOTICE).
