clean:
	go clean
	rm -rf build/

build:
	CGO_ENABLED=1 GOOS=darwin GOARCH=arm64 go build -o build/timeow-mac_arm64
	CGO_ENABLED=1 GOOS=darwin GOARCH=amd64 go build -o build/timeow-mac_amd64
	lipo -create -output build/timeow-mac build/timeow-mac_amd64 build/timeow-mac_arm64

build-mac-app:
	mkdir -p build/app
	cd Timeow/ && xcodebuild
	cp -r Timeow/build/Release/Timeow.app build/app/

copy-binary-to-mac:
	cp build/timeow-mac build/app/Timeow.app/Contents/MacOS/Timeow

create-dmg:
	create-dmg \
	  --volname "Timeow Installer" \
	  --window-pos 200 120 \
	  --window-size 800 400 \
	  --icon-size 100 \
	  --icon "Timeow.app" 200 190 \
	  --hide-extension "Timeow.app" \
	  --app-drop-link 600 185 \
	  "build/Timeow.dmg" \
	  "build/app/"

dist-mac-app: clean build build-mac-app copy-binary-to-mac

dist-mac-dmg: dist-mac-app create-dmg

SIGN_IDENTITY ?= Developer ID Application
NOTARY_PROFILE ?= timeow-notary

# The app runs unsandboxed: its launch-at-login agent is written to ~/Library/LaunchAgents.
sign-mac-app:
	codesign --force --options runtime --timestamp \
	  --sign "$(SIGN_IDENTITY)" build/app/Timeow.app
	codesign --verify --strict --verbose=2 build/app/Timeow.app

notarize-mac-dmg:
	codesign --force --timestamp --sign "$(SIGN_IDENTITY)" build/Timeow.dmg
	xcrun notarytool submit build/Timeow.dmg \
	  --keychain-profile "$(NOTARY_PROFILE)" --wait
	xcrun stapler staple build/Timeow.dmg
	spctl --assess --type open --context context:primary-signature \
	  --verbose=2 build/Timeow.dmg
	shasum -a 256 build/Timeow.dmg

release-mac-dmg: dist-mac-app sign-mac-app create-dmg notarize-mac-dmg

.PHONY: build
