# LuckyTool autobuild

Unofficial automatic builds of [luckyzyx/LuckyTool](https://github.com/luckyzyx/LuckyTool) `main`, published as
[prereleases](../../releases). Not made or supported by luckyzyx. For official releases, see
[Xposed-Modules-Repo/com.luckyzyx.luckytool](https://github.com/Xposed-Modules-Repo/com.luckyzyx.luckytool).

## How it works
- Every 6 hours, [the workflow](.github/workflows/build.yml) checks upstream `main`. If it changed since the last build
  (beyond docs and repo meta files), it builds the release APK from that exact commit, unmodified apart from a
  `-ci.<commit>` suffix on the version name.
- Each prerelease names the upstream commit it was built from, lists the upstream changes since the previous build,
  and has the APK's SHA-256. Only the newest 3 prereleases are kept.
- Builds are signed with this repo's own key, so they install over each other. Switching from or to an official
  release needs an uninstall; export your LuckyTool settings first.

These are untested builds of a module that hooks system processes. Keep a known-good APK at hand.

## Setup (for a copy of this repo)
1. Run `scripts/setup-signing.sh OWNER/REPO BACKUP_DIR` once. It makes the signing key, keeps a backup in
   `BACKUP_DIR`, and sets the `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS` and `KEY_PASSWORD` secrets.
2. Run the workflow by hand (Actions → Build upstream → Run workflow) for the first build.

## License
LuckyTool is GPL-3.0. Its source for every build is the upstream commit linked in the release.
