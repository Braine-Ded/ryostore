# Hextech Gate

A qylock lock and sign-in scene for Ryoku: a brass gyroscope of counter-rotating
rings cages a turning hexite crystal over an abyssal hex lattice.

- **Reactive.** Each keystroke lights one of twelve charge segments, kicks the
  rings, throws sparks off the crystal, and sends a ripple through the lattice and
  a pulse along the horizon rails. Hexite dust drifts in toward the core while it
  charges, and the lattice lamps follow the pointer with a light parallax.
- **States.** Verifying runs a chase around the ring; a wrong password flares the
  core and lattice ember and shakes the cage; the right one opens the claws and
  rolls a shockwave out.
- **Safe power keys.** Restart and shut down need a second press within three
  seconds; sleep is one press.

Everything is drawn at runtime in QML and two small GLSL shaders; there is no
video or raster artwork beyond a generated particle sprite. Password entry stays
in the hidden `TextInput` the qylock engine reads, and the theme only calls the
qylock `sddm` API (`login`, `suspend`, `reboot`, `powerOff`). It runs no
processes, reads no files and makes no network requests. It does not touch the
compositor, so it works the same on Hyprland and niri.

## Licence

MIT, see `LICENSE`. Bundled fonts (Cinzel, Spectral) are SIL OFL 1.1, see
`content/font/`. Fan work inspired by the hextech look; not affiliated with or
endorsed by Riot Games, and it ships none of their art, logos or fonts.

## Rebuilding the shaders

The `.frag` sources ship beside the compiled `.qsb`. With Qt 6 shadertools:

    qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 -o hexfield.frag.qsb hexfield.frag

## Maintainer

Braine-Ded (https://github.com/Braine-Ded). Maintenance belongs to the
contributor, not the Ryoku team; open an issue on this repository and mention the
item id `hextech-gate`.
