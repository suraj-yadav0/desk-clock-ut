# Desk Clock for Ubuntu Touch

Always-on StandBy desk clock and widget display built with QML and Clickable for Ubuntu Touch 24.04 (Fairphone 4 and other UBports devices).

## Features

- **Nineteen clock faces**: Editorial, Giant Poster, Retro Flip, Nixie Tube, Classic LCD, 7-Segment LED, Neon Tube, CRT Terminal, Analog Dial, Chronograph, Rotary Drum, Braun Desk, Orbital Rings, Dot Matrix, Wallpaper Glass, Solar Horizon, StandBy Bento, Word Clock, and Binary LED.
- **Seven modular widgets**: Live Weather (Open-Meteo), Pomodoro Focus Timer, Countdown & Stopwatch, World Clocks, Desk Quick Note, Day/Year Progress, and System Power/Sensors.
- **Always-on and night safeguards**: `keep-display-on` wake lock with auto-release timer, swipe night dimmer scrim, tap-to-peek, scheduled night mode, ambient light sensor dimming, touch lock, and software screen rotation (0/90/180/270 deg).
- **Customization**: Twelve one-tap studio presets, twenty-two color themes plus custom color inputs, four card/surface styles, three typography finishes, 12h/24h formats, fourteen fonts including bundled SIL OFL display faces, eleven dynamic backgrounds or custom imported photos, swipe-face pinning, and hourly audio chimes with quiet hours.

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
