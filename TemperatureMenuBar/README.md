# Temperature Menu Bar

A minimal native macOS menu-bar app that reads the Arduino temperature stream
from the first `/dev/cu.usbmodem*` device at 9600 baud.

Build the double-clickable application with:

```bash
./build-app.sh
```

Then open `TemperatureMenuBar.app`. The app has no Dock icon; use its menu-bar
item to reconnect or quit.
