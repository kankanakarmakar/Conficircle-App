# Screen 001 (Welcome / Splash) — Frame-Accurate Motion & Visual Spec

Reference video: `ConfiCircle_onboarding_ (1).mp4`  
Format: `720 x 1280`, `24 fps`, `96 frames` (`f_001`–`f_096`), duration `4.00 s` (`4000 ms`).  
Presentation phone frame inside video: `523 x 1091` (`left=104, top=93, right=627, bottom=1184`, aspect `0.479`).  
Per spec, the external cream/teal presentation backdrop, phone bezel, and OS home-indicator bar are **excluded**; the real iOS device screen is the canvas and respects `SafeArea`.

---

## 1. Audio Inspection

- **Stream**: `AAC`, `48000 Hz`, `stereo` (`2 channels`), duration `3.989 s`.
- **Amplitude Envelope (0.25 s windows)**:
  - `0.00–0.25 s`: near silent (`peak=0.00012`)
  - `0.25–1.00 s`: rising whoosh/swell (`peak=0.489`, `rms=0.145` at `0.75–1.00 s` as smoke ribbons enter)
  - `1.00–1.50 s`: subtle sustain (`rms=0.026–0.031`)
  - `1.50–2.50 s`: chime/impact accent (`peak=0.346` at `1.75–2.00 s`, `peak=0.515` at `2.25–2.50 s` as compass locks and needle settles)
  - `2.50–3.99 s`: gentle decay tail (`rms=0.043` -> `0.0035`)
- **Asset**: Extracted to `assets/audio/intro_cue.m4a`. Wired as an optional audio player **muted by default** (`isMuted = true`), toggleable via state.

---

## 2. Sampled Colour Palette

Sampled directly from `docs/reference_frames/f_018.png`, `f_024.png`, `f_053.png`, and `f_096.png`:

| Token | Hex | Source / Usage |
|---|---|---|
| `navyDeep` | `#15213F` | Brand navy deep, headline ink, dark accents |
| `brandBlue` | `#173883` | Brand royal blue |
| `accentBlue` | `#4475D7` | Accent blue |
| `coralRed` | `#F2432C` | Brand coral red |
| `grey` | `#555555` | Body copy base grey |
| `lightSurface` | `#F9F9F9` | White bottom sheet (`#F8FBFB`–`#F9FBF6` in frames) |
| `lightBorder` | `#E4E4E4` | Neutral light divider/border |
| `white` | `#FFFFFF` | Pure white |
| `heroNavyTop` | `#17416F` | Hero top gradient (`f_096` `(360,118)`) |
| `heroNavyMid` | `#1C406D` | Hero upper-mid gradient (`f_096` `(144,233)`) |
| `heroNavyBottom` | `#132B4C` | Hero bottom gradient (`f_096` `(360,661)` `#183758`–`#132B4C`) |
| `neumorphicBase` | `#183B66` | Centre neumorphic circle fill (`f_018`) |
| `neumorphicShadow` | `#091729` | Centre neumorphic circle drop shadow |
| `smokeWarmLight` | `#F27A63` | Coral/orange smoke ribbon peak (`f_024`) |
| `smokeWarmMid` | `#DC6555` | Coral/orange smoke ribbon mid |
| `smokeWarmDeep` | `#BC685E` | Coral/orange smoke ribbon tail |
| `smokeCoolLight` | `#63AFD1` | Cyan/teal smoke ribbon peak (`f_024`) |
| `smokeCoolMid` | `#549BBF` | Cyan/teal smoke ribbon mid |
| `smokeCoolDeep` | `#478EB2` | Cyan/teal smoke ribbon tail |
| `ringOrangeLight` | `#F5A45C` | Compass left arc top highlight |
| `ringOrangeMid` | `#EE8346` | Compass left arc middle (`f_096` `x=240..250`) |
| `ringOrangeDeep` | `#DF5B25` | Compass left arc bottom shadow |
| `ringBlueLight` | `#3E75BF` | Compass right arc top highlight |
| `ringBlueMid` | `#2C5899` | Compass right arc middle (`f_096` `x=480..495`) |
| `ringBlueDeep` | `#1B4180` | Compass right arc bottom shadow |
| `compassFaceTop` | `#C7D3D9` | Compass inner face top-left (`f_096`) |
| `compassFaceBottom` | `#B2CEE0` | Compass inner face bottom-right (`f_096`) |
| `compassCenterPin` | `#C9E2F5` | Needle centre pin |
| `needleOrangeLight` | `#F79651` | NE needle upper-left bevel |
| `needleOrangeDark` | `#CE582A` | NE needle lower-right bevel |
| `needleBlueLight` | `#5A9BCC` | SW needle upper-left bevel |
| `needleBlueDark` | `#1B4F89` | SW needle lower-right bevel |
| `eyebrowSteel` | `#62717F` | `"WELCOME"` eyebrow text (`f_096`) |
| `bodyText` | `#4A4F54` | Body paragraph dark grey (`#30322F`–`#555555`) |
| `avatarBg` | `#D8E2EA` | Circular avatar backdrop |
| `avatarRing` | `#CBD8E4` | Thin avatar outer border |
| `buttonFill` | `#15304E` | `"Get Started"` pill fill (`f_096`) |
| `buttonBorderCoral` | `#F17E70` | `"Get Started"` left gradient border & glow |
| `buttonBorderCyan` | `#8ED6E5` | `"Get Started"` right gradient border & glow |

---

## 3. Final Layout Proportions (`f_096`, `t = 1.0`)

Measured inside the `523 x 1091` phone viewport:

- **Top Hero Panel**: height `593 / 1091 = 54.35%` of screen height, bottom corners rounded `~44 dp`.
- **Compass Logo**: outer ring diameter `~57%` of screen width (`~56%` spec), centred horizontally (`x = 50%`) and positioned at `y ≈ 27.0%` of screen height (`~50%` of final hero height), with `2` thin concentric low-opacity rings (`~0.16` and `~0.10` alpha) plus a faint coral arc highlight on the upper-right of the inner concentric ring.
  - Left arc (orange): rounded convex cap at top gap, concave notched cap at bottom gap.
  - Right arc (blue): concave notched cap at top gap, rounded convex cap at bottom gap.
  - Diamond needle: pointing NE (`~41°` above horizontal), 4-facet bevelled shading, soft drop shadow, light-blue centre pin.
- **Avatars**: `2` circular frames (`~31%` of screen width in diameter), vertically centred on the compass (`y ≈ 27%` of screen height), female on the left (`avatar_female.png`), male on the right (`avatar_male.png`), partially clipped at the left/right screen edges (`~14%` clipped) and tucked behind the compass ring (`z-order` below compass ring).
- **Bottom Sheet** (`45.65%` of screen height):
  - Eyebrow: `"WELCOME"` — Poppins Medium, `13 sp`, `letterSpacing: 2.6` (`0.2 em`), uppercase, `#62717F`.
  - Headline: `"Welcome to\nConfiCircle."` — Playfair Display Bold, `38 sp`, `height: 1.1`, `#15213F`.
  - Body: `"A place to take practical steps\ntoward improving your career\nand life."` — Poppins Regular, `15 sp`, `height: 1.45`, `#555555`.
  - CTA Pill Button: `"Get Started"` — Poppins Medium, `17 sp`, `#FFFFFF`, pill height `~56 dp`, dark navy fill `#15304E`, coral-to-cyan gradient border + outer glow, translucent circle on the right containing white `>` chevron.

---

## 4. Frame-Accurate Motion Timeline (`0.00 s` – `4.00 s`, `24 fps`)

Master timeline `t ∈ [0.0, 1.0]` over `4000 ms` (`frame i` corresponds to `t = (i - 1) / 95`):

| Phase | Frames | Video Time | Normalized `t` | Visual Events Observed in Reference Frames |
|---|---|---|---|---|
| **A — Screen & Neumorphic Circle Enter** | `f_001`–`f_015` | `0.00–0.58 s` | `0.000–0.145` | Screen content scales `0.92 -> 1.00` and fades `0 -> 1` over dark navy vertical gradient. At `f_003` (`0.08 s`), soft neumorphic dark circle fades & scales in at screen centre (`y = 50%`). |
| **B — Four Smoky Ribbons Enter & Swirl** | `f_005`–`f_036` | `0.17–1.46 s` | `0.042–0.365` | `f_005` (`0.17 s`): top-left coral ribbon enters from top; `f_006` (`0.21 s`): left horizontal coral ribbon enters from left; `f_009` (`0.33 s`): right horizontal cyan ribbon enters from right; `f_013` (`0.50 s`): bottom-right cyan ribbon enters from below. Ribbons wave organically and swirl around the circle into a loose glowing ring by `f_025`–`f_030` (`1.00–1.21 s`). |
| **C — Needle & Solid Two-Arc Ring Morph** | `f_028`–`f_044` | `1.12–1.79 s` | `0.280–0.448` | `f_028`–`f_031` (`1.12–1.25 s`): faint needle silhouette appears inside circle; thin ripple rings expand outward (`f_031`+). `f_033`–`f_040` (`1.33–1.62 s`): smoke condenses into solid orange/blue arcs, inner pale-blue face fills in, needle acquires full faceted colours. |
| **D — Logo Settles & Compass Lifts** | `f_043`–`f_061` | `1.75–2.50 s` | `0.438–0.625` | `f_043`–`f_060`: needle swings with damped spring settle + brief specular sheen (`f_050`–`f_056`) to `41°` NE. Residual smoke dissolves into soft warm/cool glows and dotted top/bottom particle arcs (`f_043`+). From `f_047` (`1.92 s`) to `f_061` (`2.50 s`), compass smoothly lifts from `y=50%` toward upper half (`y≈30%`). |
| **E — Sheet Rises, Hero Shrinks, Copy Enters** | `f_061`–`f_080` | `2.50–3.29 s` | `0.625–0.823` | `f_061`–`f_080`: hero bottom edge rises with rounded `44 dp` corners from `100%` to `54.35%` of screen height while compass smoothly glides to final `y ≈ 27%` and scales slightly (`~1.05 -> 1.0`). Text staggers in upward with fade: `"WELCOME"` at `f_065` (`2.67 s`), `"Welcome to\nConfiCircle."` at `f_066` (`2.71 s`), body copy at `f_070` (`2.88 s`). |
| **F — Avatars Slide In** | `f_071`–`f_085` | `2.92–3.50 s` | `0.730–0.875` | `f_071`–`f_085`: female avatar slides in from left edge, male avatar slides in from right edge with ease-out and subtle overshoot (`~1.03 -> 1.00`), tucking behind the compass ring. |
| **G — CTA Rises & Ambient Loops** | `f_075`–`f_096`+ | `3.08–4.00 s`+ | `0.770–1.000`+ | `f_075`–`f_084` (`3.08–3.46 s`): `"Get Started"` pill rises and fades in. Post-intro low-cost infinite loops: (1) coral-to-cyan border glow sweep, (2) chevron-in-circle pulse (`f_094`–`f_096`), (3) slow ambient ripple/particle/coral-arc drift. |
