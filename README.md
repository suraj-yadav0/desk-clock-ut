# Desk Clock for Ubuntu Touch

Always-on StandBy desk clock and widget display built with QML and Clickable for Ubuntu Touch 24.04 (Fairphone 4 and other UBports devices).

## Features

- **Nine clock faces**: Editorial, Retro Flip, 7-Segment LED, Neon Tube, Analog Desk, Dot Matrix, Wallpaper Glass, Word Clock, and Binary LED.
- **Seven modular widgets**: Live Weather (Open-Meteo), Pomodoro Focus Timer, Countdown & Stopwatch, World Clocks, Desk Quick Note, Day/Year Progress, and System Power/Sensors.
- **Always-on and night safeguards**: `keep-display-on` wake lock with auto-release timer, swipe night dimmer scrim, tap-to-peek, scheduled night mode, ambient light sensor dimming, touch lock, and software screen rotation (0/90/180/270 deg).
- **Customization**: Twelve color themes plus custom color inputs, 12h/24h formats, font picker, animated backgrounds or custom imported photos, and hourly audio chimes with quiet hours.

## Build and Run

```bash
# Run on desktop
clickable desktop

# Build .click package and install on device over USB
clickable build
clickable install

# Run automated QML unit tests
clickable test
```
