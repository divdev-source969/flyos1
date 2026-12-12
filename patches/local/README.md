# Local patches

Drop `git format-patch` / `git diff` files here as `NAME.patch`.
Optional `NAME.target` (one line) says which source dir to apply in,
e.g. `frameworks/base` (default) or `frameworks/base/packages/SystemUI`.

Slots for what you asked for (YOU supply/port these - nothing here is bundled):
  0010-fake-blur.patch
  0020-big-clock-coloros.patch
  0030-qs-m3-ios.patch
  (or use config/cherry-picks.txt to pull commits from other ROM repos instead)
Patches apply in filename order. A failing patch stops the build.
