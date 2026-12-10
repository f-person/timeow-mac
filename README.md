# Timeow

Timeow is an open-source macOS menu bar app that displays how long you've been
actively using your computer. It is configurable, and keeps track of active
sessions and breaks.

![](docs/media/breaks.png)

![](docs/media/active-periods.png)

![](docs/media/preferences.png)

![](docs/media/reset-after-inactivity-for.png)

![](docs/media/keep-time-logs-for.png)

# Installation
### Homebrew
```sh
brew tap f-person/timeow-mac https://github.com/f-person/timeow-mac
brew trust f-person/timeow-mac
brew install --cask timeow
```

The released app is not notarized by Apple, so the cask removes the macOS
quarantine flag from `Timeow.app` after installing it. This skips the
Gatekeeper check that would otherwise block the first launch.

Maintainers: after uploading `Timeow.dmg` to a new GitHub release, point the
cask at it with `tool/update-cask.sh <version>` and commit `Casks/timeow.rb`.

### Binary releases
You can find binary versions of Timeow on the [Releases](https://github.com/f-person/timeow-mac/releases)
page on GitHub.

Please not that the binaries from Releases page are not signed so you will need
to the first time you'll need to open them by right clicking in Finder:
Finder -> Applications -> Timeow -> Right click -> Open.

### Building from source

In order to build a regular binary, you need to have a macOS machine with Go installed.
The following command will generate 3 versions of Timeow – `amd64`, `arm64`, and
a universal binary. They will be located in the `build` directory.
```sh
make build
```

If you want to build `Timeow.app`, you need a macOS machine with Go and Xcode.
```sh
make dist-mac-app
```

If you want to build a dmg, you need a macOS machine with Go, Xcode and
[create-dmg](https://github.com/create-dmg/create-dmg/).
```sh
make dist-mac-dmg
```

### Releasing a signed, notarized dmg

This needs an Apple Developer account with a `Developer ID Application`
certificate in the login keychain (Xcode -> Settings -> Accounts -> Manage
Certificates -> + -> Developer ID Application).

Store the notarization credentials once, using an
[app-specific password](https://support.apple.com/102654):
```sh
xcrun notarytool store-credentials timeow-notary \
  --apple-id <apple id email> --team-id <team id>
```

Then build, sign, notarize and staple `build/Timeow.dmg`:
```sh
make release-mac-dmg
```

If the keychain holds more than one Developer ID certificate, name the one to
use: `make release-mac-dmg SIGN_IDENTITY="Developer ID Application: Name (TEAMID)"`.

--- 

Kudos to
[systray](https://github.com/getlantern/systray),
[menuet](https://github.com/caseymrm/menuet),
[mac-sleep-notifier](https://github.com/prashantgupta24/mac-sleep-notifier),
[idle](https://github.com/lextoumbourou/idle)
and
[durafmt](https://github.com/hako/durafmt)
package authors and contributors for making this possible.
