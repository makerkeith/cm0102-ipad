# CM 01/02 for iPad

Unofficial, source-only iPad port of [CM 01/02 Bosman Edition](https://github.com/maxevans60/cm0102-bosman-edition). Build a landscape iPad app on your Mac with touch controls and season selection from 2001/02 through 2025/26.

**Bring your own game files.** This repository contains patches, an app property list, checksums and setup tools. It includes no game executable, databases, artwork, saves, signing credentials or installable app. The resulting build contains private game data. Keep that build local.

## Before you start

- Use a Mac with full Xcode installed. Open Xcode once, complete setup and install iOS platform support. You need Git, Python 3.9 or later with venv, internet access and several GB of free space. The development build used Apple silicon, Python 3.9 and Xcode 27.2.
- Use a physical iPad running iPadOS 17 or later, a cable and an Apple account for development signing. The deployment target is 17.0. Older devices and OS versions have not all been tested.
- Obtain your own authorised copy of the [Bosman Edition 0.6.0 Mac release](https://github.com/maxevans60/cm0102-bosman-edition/releases/tag/v0.6.0). Use the Mac disk image, not the GitHub source archive for Bosman. Other releases may have different databases.
- Back up any existing career before updating. For a separate test installation, choose a new bundle ID. Do not delete an existing app to fix a signing issue.

## 1. Prepare the Xcode project

Download this port using **Code → Download ZIP** and extract it, or clone this repository. Double-click the Bosman disk image in Finder. Leave it mounted. You do not need to launch the Mac game.

In Terminal, type `cd `, drag the extracted port folder into Terminal and press Return. Run the following command after replacing the app path and identifier.

```bash
bash setup.sh "/path/to/CM 01-02 Bosman Edition.app" com.yourname.cm0102ipad
```

To avoid typing the path, type `bash setup.sh ` with a trailing space, drag the **.app** from the mounted image into Terminal, add a space and your unique bundle ID, then press Return. Choose your own identifier in reverse-domain form. Record it and your signing team for future updates.

Setup fetches two pinned source revisions, applies the included patches and copies only the verified game files and 24 season ZIPs. It installs CMake 3.31.10 and Capstone 5.0.9 in an isolated Python environment. The first Xcode project configuration took about 13 minutes on the test Mac. Individual checks for unavailable platform features may report “Failed” while setup continues. The script prints the project path and opens Xcode. When setup finishes you can eject the disk image.

## 2. Sign and install

See Apple's [device setup guide](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices) for pairing and signing.

1. Connect and unlock the iPad. Trust the Mac and enable Developer Mode on the iPad if prompted.
2. In Xcode, add your Apple account under **Settings → Accounts** if needed.
3. Select the **cm0102-mac** project, then the **cm0102_recomp** target. Under **Signing & Capabilities**, enable automatic signing and choose your team. Confirm that the bundle ID matches the one you supplied.
4. Select the **cm0102_recomp** scheme and your connected iPad as the destination. Press **Command-R**. The first build generates C code from your local game executable and may take several minutes.
5. If prompted, follow the iPad's developer trust instructions. Keep the Mac build folder for future runs and re-signing.

## 3. Check the game

Start a new game and tap the season at the top of **Setup Game**. Try 2001/02 first, then 2025/26. The first use of an additional season extracts its database into local storage. Existing careers keep their own data.

Tap for a left click. Hold still for about half a second, then drag to simulate a right-button drag for tactics arrows. Try Classic display with Sharp picture for larger text. Check manager name entry, a match and a save and reload in a new slot.

Saves live inside the iPad app container. The default user directory is `Library/Application Support/cm0102` inside that container. The desktop folder picker is disabled. Do not assume a copy of the Mac project or a folder visible in Files includes your saves. For a development install, use Xcode's Devices and Simulators window to download the app container when available and verify the backup contains the save before replacing the app.

## Build folders and troubleshooting

- Each setup creates a fresh folder under `~/Developer/CM0102-iPad/`. Reopen the existing `bosman/build/ios/xcode/cm0102-mac.xcodeproj` for routine rebuilds. Moving the folder breaks absolute paths.
- To change the parent folder, set `IPAD_BUILD_ROOT` to a location outside this repository. Set `NO_OPEN=1` to generate without opening Xcode. If Xcode is installed elsewhere set `DEVELOPER_DIR` to its `Contents/Developer` directory.
- **Missing or unexpected files** — select the unmodified 0.6.0 app inside the disk image. Setup checks the original 760 files against the upstream manifest and the 24 extra season archives against `seasons.sha256`. It stops on a mismatch.
- **Signing failed** — check your team, device, unique identifier and provisioning status. A development build may need to be re-signed. Use the same team and identifier to update your own install.
- **Fetch or package install failed** — check internet access and Python availability. Retry setup. A failed attempt may leave an incomplete private build folder.
- **Reporting a bug** — include your iPad model, OS version, Xcode version, chosen season and reproduction steps. Redact account names, paths and signing details. Keep game data and saves out of issues.

## Source and attribution

This is an independent community port, unaffiliated with the original game developers, publishers, Bosman maintainers or database teams.

- [Bosman Edition source](https://github.com/maxevans60/cm0102-bosman-edition/tree/c9b98e416d43f620a8bdaa1dcd6d84020bcdb53a) by Max Evans and contributors. The modified version dated 2026-12-21 adds iPad packaging, touch and display handling, sandbox file lookups and season resources through `ipad.patch` and `Info.plist.in`. The Bosman modifications and setup tools are distributed under [GNU GPL v3](LICENSE).
- [SDL 2.32.10](https://github.com/libsdl-org/SDL/tree/5d249570393f7a37e037abf22cd6012a4cc56a71) by Sam Lantinga and contributors. The separately licensed [SDL notice](SDL-LICENSE.txt) applies to SDL. The unofficial `sdl-uikit.patch` dated 2026-12-21 modifies UIKit scene startup and window handling.
- Credit to the CM 01/02 Update Team and Bosman database contributors. Game content, names, logos and third-party databases remain subject to their owners' rights. The source licence grants no rights to redistribute them.

For maintainers, publish only this source directory. Never upload the generated build folder, Xcode project, signed app, original disk image or a private development checkout.
