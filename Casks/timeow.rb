cask "timeow" do
  version "1.0.1"
  sha256 "89b98d4b8fb7bd3183df67fb51f29bad9d0c96f0f8f4b8768826837dfe7c9018"

  url "https://github.com/f-person/timeow-mac/releases/download/v#{version}/Timeow.dmg"
  name "Timeow"
  desc "Menu bar app showing how long you've been actively using your computer"
  homepage "https://github.com/f-person/timeow-mac"

  depends_on macos: ">= :high_sierra"

  app "Timeow.app"

  # The released app is not notarized, so Gatekeeper would refuse a quarantined copy.
  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/Timeow.app"]
  end

  uninstall quit: "com.timeow.Timeow"

  zap trash: [
    "~/Library/LaunchAgents/com.timeow.timeow-mac.plist",
    "~/Library/Preferences/com.timeow.Timeow.plist",
  ]
end
