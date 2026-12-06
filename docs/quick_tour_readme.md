# ConfiCircle Quick Tour (Screens 002–006)

## Screen Map
- `/onboarding/screen-001` — Screen 001 (Welcome / Splash) -> `"Get Started"` navigates to `/onboarding/screen-002`.
- `/onboarding/screen-002` — Quick Tour 1 of 4 (`"Find help with a problem"`). Tap sheet / swipe left / `Enter` / `→` advances to `003`; top-right `"Skip"` chip / `Esc` skips to `006`.
- `/onboarding/screen-003` — Quick Tour 2 of 4 (`"Take a small step with Quick Actions"`).
- `/onboarding/screen-004` — Quick Tour 3 of 4 (`"Work through a decision with interactive tools."`), featuring the `3.2 s` animated Decision Helper frosted-glass hero.
- `/onboarding/screen-005` — Quick Tour 4 of 4 (`"Discover where to focus with My Confi"`).
- `/onboarding/screen-006` — Destination (`"YOU ARE ALL SET"`, `"Start exploring."`). `"Start Exploring"` navigates to `/home` (`HomePlaceholderScreen`).

## Animation & Audio Spec
- **Next Transition**: `280 ms` (`Cubic(0.22, 1.0, 0.36, 1.0)`), outgoing screen translates `-24%` (`1.0 -> 0.6` opacity), incoming screen translates `+100% -> 0` with text opacity ramping from `~120 ms`. Triggered on `onPointerDown` for zero-latency feel.
- **Skip Transition**: `220 ms` crossfade directly to Screen 006.
- **Reduced Motion**: Respects `MediaQuery.disableAnimations` (`120 ms` fades, idle loops disabled).
- **Decision Helper (`004`) Timeline (`3.2 s`)**:
  - `0.0–0.3 s`: frosted-glass card scales `0.98 -> 1.0` and fades in.
  - `0.2–1.2 s`: 4 glossy weight bubbles drop with `80 ms` stagger + landing squash; soft `140 Hz` pop at `~0.6 s`.
  - `1.2–2.0 s`: beam tilts and settles with damped spring; `520 + 780 Hz` wood-tick at `~1.4 s`.
  - `2.2–2.8 s`: `"Decision"` card scales `1.03` with green pulse, radial sparkle burst, and diagonal light sweep; `880 -> 1320 Hz` sparkle ping at `~2.4 s`.
  - `2.6–3.2 s`: bottom wavy progress node glides to the right end.
- **Audio Guardrails**: In-memory PCM16 WAV synthesis (`TourAudioService`), `20 ms` fade/stop on rapid taps, arrival chime plays once per arrival at `006` (never preceded by forward tone on final Next or Skip), corner bell icon toggles mute.

## Customizing Copy or Timings
- Copy & step numbers: edit `_tourPages` in `lib/features/onboarding/quick_tour/widgets/tour_shell.dart`.
- Colours & typography: edit `lib/core/theme/tour_tokens.dart`.
- Transition & hero durations: edit `_transitionController` and `_heroDurationFor` in `tour_shell.dart`.
