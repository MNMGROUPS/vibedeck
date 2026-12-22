<div align="center">
  <img src="Assets/logo.png" alt="VIbedeck" width="108" height="108">
  <h1>VIbedeck</h1>
  <h3>Your Entertainment. Your World.</h3>

  <p>
    <a href="https://github.com/MNMGROUPS/vibedeck"><b>GitHub Repository</b></a> ·
    <a href="https://github.com/MNMGROUPS/vibedeck/releases"><b>Releases</b></a> ·
    <a href="https://github.com/MNMGROUPS/vibedeck/issues"><b>Issues</b></a> ·
    <a href="website/index.html"><b>Web Portal</b></a> ·
    <a href="SECURITY.md"><b>Security</b></a> ·
    <a href="privacy.md"><b>Privacy</b></a> ·
    <a href="License"><b>License (GPL-3.0)</b></a>
  </p>

  <p>
    <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Android%20TV%20%7C%20Web-D6B15C?style=flat-square&labelColor=0B0B0B" alt="Platforms">
    <img src="https://img.shields.io/badge/Application%20ID-com.vibedeck.app-B9A77C?style=flat-square&labelColor=151515" alt="Application ID">
    <img src="https://img.shields.io/badge/Android-7.0%2B%20(API%2024)-D6B15C?style=flat-square&labelColor=0B0B0B" alt="Android MinSdk">
    <img src="https://img.shields.io/badge/License-GPL--3.0-F5F2EA?style=flat-square&labelColor=151515" alt="License">
  </p>
</div>

---

<p align="center">
  <b>VIbedeck</b> is a privacy-first video and music streaming ecosystem styled in a signature luxury black-and-gold Material 3 aesthetic.<br>
  Built for ad-free video and music playback, on-device recommendations, synchronized lyrics, offline downloads, and local device sync — with zero accounts and zero telemetry.
</p>

---

## Visual Identity

| Role | Hex | Usage |
| :--- | :--- | :--- |
| **Background** | `#0B0B0B` | Primary canvas across Android dark theme and web portal |
| **Surface** | `#151515` | Elevated containers, navigation chrome, cards |
| **Primary Gold** | `#D6B15C` | Brand mark, primary actions, active states |
| **Secondary Gold** | `#B9A77C` | Subtle hairlines, secondary accents, tonal borders |
| **Primary Text** | `#F5F2EA` | Warm ivory high-contrast typography |
| **Secondary Text** | `#A9A9A9` | Supporting labels and metadata |

---

## Platforms

| Platform | Directory | Status | Technology Stack |
| :--- | :--- | :--- | :--- |
| **Mobile & TV (Android)** | `/app` | Active | Kotlin, Jetpack Compose, Material 3, Media3/ExoPlayer, Room, Hilt |
| **Web Portal** | `/website` | Active | Self-contained static HTML5, CSS3, vanilla JavaScript (`vercel.json` / `netlify.toml`) |
| **Desktop** | `/Flow-desktop` | Not in snapshot | Excluded from this workspace snapshot; no desktop installer is built here |

---

## Key Features (Preserved & Rebranded)

- **Video & Music Playback**: High-resolution streaming (up to 4K/8K, VP9/AV1 codec selection), background audio playback, Picture-in-Picture, sleep timer fade, and built-in equalizer.
- **On-Device Recommendation Engine**: Local-first feed & music personalization with Deep VIbedeck Mode pause, Taste profile inspection, and JSON import/export — zero server uploads.
- **Synchronized Lyrics & Audio Tools**: Multi-provider lyrics with 8 dynamic lyric visualizers, audio recognition, playlists, and library backup/restore.
- **Offline Downloads & Recovery**: Multi-threaded video and audio downloads to private app storage or SAF folders, plus local download recovery across installs.
- **Community Filtering**: SponsorBlock segment skipping, DeArrow title/thumbnail cleanup, Return YouTube Dislike, and optional local AI channel/artist filtering.
- **Share Together & Local Sync**: LAN/WebSocket and end-to-end encrypted relay watch/listen rooms, plus QR-paired device sync (`FLOW-SYNC` wire compatibility preserved).
- **Material 3 Black & Gold Default + 26 Palettes**: New black-and-gold dark theme (`ThemeMode.DARK`) paired with a champagne-gold light mode (`System` follows device dark/light intentionally), while preserving all 25 existing palettes, custom theme builder, and launcher icon styles.
- **Android TV Support**: Full D-pad navigation, TV browse shell, remote guide, and branded TV launcher banner.

### Repository Changes for VIbedeck

- Updated Android `applicationId` to `com.vibedeck.app` (`namespace = io.github.aedev.flow` preserved so existing components and Room database schemas stay untouched).
- Created VIbedeck vector and raster brand assets (`Assets/logo.png`, `website/assets/logo.svg`, launcher icons, adaptive foregrounds, splash logos, notification logo, TV banner, and Compose reveal/header vector).
- Set VIbedeck Black & Gold as default `ThemeMode.DARK` theme (keeping all 25 other palettes and custom themes intact) and synced navigation bar light/dark contrast in `FlowStatusBarStyle`.
- Replaced user-facing Android strings (`app/src/main/res/values/strings.xml`), About screen, Changelogs/Support guards, Crash screen, and Fastlane English metadata with VIbedeck branding while retaining upstream attribution.
- Configured updater (`MNMGROUPS/vibedeck` in `UpdateRepository`), crash reporting (`CrashSummary`), changelog releases link (`ChangelogSheet`), and About GitHub link (`AboutScreen`) to target [MNMGROUPS/vibedeck](https://github.com/MNMGROUPS/vibedeck), retaining upstream Flow attribution.
- Redesigned `/website` as a responsive static VIbedeck landing page with real screenshots copied into `website/assets/screenshots/`.

### Interface Gallery

<div align="center">
  <table>
    <tr>
      <td align="center"><b>Home Feed</b><br><img src="Assets/Home.jpeg" width="220"></td>
      <td align="center"><b>Video Player</b><br><img src="Assets/VideoPlayer.jpeg" width="220"></td>
      <td align="center"><b>Shorts</b><br><img src="Assets/Shorts.jpeg" width="220"></td>
    </tr>
    <tr>
      <td align="center"><b>Music Hub</b><br><img src="Assets/Music.jpeg" width="220"></td>
      <td align="center"><b>Music Player</b><br><img src="Assets/MusicPlayer.jpeg" width="220"></td>
      <td align="center"><b>Synced Lyrics</b><br><img src="Assets/Lyrics.jpeg" width="220"></td>
    </tr>
    <tr>
      <td align="center"><b>Subscriptions</b><br><img src="Assets/Subscriptions.jpeg" width="220"></td>
      <td align="center"><b>Channel View</b><br><img src="Assets/Channel.jpeg" width="220"></td>
      <td align="center"><b>Your Taste</b><br><img src="Assets/YourTaste.jpeg" width="220"></td>
    </tr>
  </table>
</div>

*(Screenshots depict the core UI preserved from upstream OpenTube.)*

---

## Building From Source

### Prerequisites

- **JDK 21** (or JDK 17+) & **Android SDK** (`ANDROID_HOME` configured) for Android builds.
- Any static file server (optional) to preview `/website`.

### 1. Android (`/app`)

```bash
# Clone the repository
git clone https://github.com/MNMGROUPS/vibedeck.git
cd vibedeck

# Check formatting (Spotless + ktlint)
./gradlew ktlintCheck

# Run Android unit tests (github flavor)
./gradlew :app:testGithubDebugUnitTest

# Build Android debug APK (github flavor, com.vibedeck.app)
./gradlew :app:assembleGithubDebug

# Optional release flavors (requires signing config for distribution)
./gradlew :app:assembleGithubRelease
./gradlew :app:assembleFossRelease
```

Built debug APKs are written under `app/build/outputs/apk/github/debug/`.

### 2. Static Website (`/website`)

The website in `/website` is plain static HTML, CSS, and vanilla JavaScript with zero external build dependencies:

```bash
cd website
python -m http.server 8080
```

Deploy `/website` directly to Vercel (using the root `vercel.json` when connecting this repository, or `website/vercel.json` when deploying `/website`) or Netlify (using the root `netlify.toml` when connecting this repository, or `website/netlify.toml` when deploying `/website`).

---

## Repository Structure

```text
VIbedeck/
├── app/                      # Android Mobile & TV Application (Kotlin, Compose, Hilt, Room)
│   ├── src/main/             # Core source, Material 3 themes, adaptive icons, strings
│   ├── src/nightly/          # Nightly flavor icon variants and branding
│   └── src/test/             # JVM unit tests
├── website/                  # Static VIbedeck landing page (HTML/CSS/JS + copied screenshots)
├── Assets/                   # App screenshots & shared PNG brand emblem
├── fastlane/                 # Store metadata & icon (en-US)
├── README.md                 # Project overview & build guide
├── SECURITY.md               # Vulnerability disclosure & APK verification guide
├── privacy.md                # Permissions, endpoints, and local-only data policy
└── License                   # GNU General Public License v3.0 (GPL-3.0)
```

---

## Security & Privacy Philosophy

1. **Zero Telemetry**: No analytics SDKs, ad identifiers, or user tracking.
2. **Local Storage & Encryption**: Recommendations, history, and subscriptions stay on device in Room/DataStore; sync recovery keys stay local.
3. **End-to-End Encrypted Relay**: Share Together rooms encrypt Nostr payloads locally before transport.

See [SECURITY.md](SECURITY.md) and [privacy.md](privacy.md) for complete permission and network endpoint documentation.

---

## License & Attribution

VIbedeck is Free and Open Source Software licensed under the **GNU General Public License v3.0 (GPL-3.0)**. See [License](License).

Developed by **Momin Nasir**.

### Upstream Credits

VIbedeck proudly preserves attribution to all original authors, upstream projects, and open-source contributors:

- **Flow** by **A-EDev** and all original contributors
- **[NewPipe](https://github.com/TeamNewPipe/NewPipe)** & **[NewPipeExtractor](https://github.com/TeamNewPipe/NewPipeExtractor)**: YouTube data extraction foundations
- **[PipePipe](https://codeberg.org/NullPointerException/PipePipe)**: Streaming, SABR, and InnerTube references
- **[MetroList](https://github.com/MetrolistGroup/Metrolist)**: Music extraction and synced lyrics concepts
- **[LibreTube](https://github.com/LibreTube/LibreTube)**: SponsorBlock & DeArrow integration concepts
- **[ExoPlayer / Media3](https://github.com/androidx/media)**: Android media playback engine
- Additional word-list and third-party notices in [`app/src/main/assets/licenses/notices.txt`](app/src/main/assets/licenses/notices.txt).

> **GPL-3.0 Notice:** All redistributed builds and modified source files remain licensed under GPL-3.0.
