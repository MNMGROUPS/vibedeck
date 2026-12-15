# Security Policy

## Supported versions

Security fixes land on the latest release line only. Older versions do not
receive backported patches.

| Version | Supported |
| ------- | --------- |
| 3.3.x   | ✅ |
| < 3.3.0 | ❌ |

Always update to the newest release before reporting a security issue.

## Reporting a vulnerability

**Do not report security vulnerabilities through public GitHub issues.**

Report privately through
[GitHub Security Advisories](https://github.com/MNMGROUPS/vibedeck/security/advisories/new)
(do not submit VIbedeck-specific fork reports to upstream OpenTube).

Please include:

- Type of issue (for example: credential exposure, path traversal, injection).
- Full paths of the source files involved.
- The affected tag, branch, or commit.
- Any configuration required to reproduce the issue.
- Step-by-step reproduction instructions.
- Proof-of-concept or exploit code, if available.
- Impact, including how an attacker might exploit it.

You will receive an acknowledgement within 48 hours and a timeline for a fix.
Please do not disclose the issue publicly until a fix has shipped.

## Verifying release APKs

Signed VIbedeck release builds (`com.vibedeck.app`) can be verified with the Android SDK build tools:

```bash
apksigner verify --print-certs vibedeck-github-release.apk
```

Official distribution channels are published on
[GitHub Releases](https://github.com/MNMGROUPS/vibedeck/releases). Avoid installing
unverified third-party APKs.
