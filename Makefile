# Shortcuts for the xcodebuild commands in the README. Run `make` for the list.

PROJECT := OldSkool.xcodeproj
SCHEME  := OldSkool Watch App
# Override with: make test SIMULATOR="Apple Watch Series 10 (46mm)"
SIMULATOR ?= Apple Watch Series 11 (46mm)
# Empty: install picks the first paired watch. Override with: make install WATCH=<udid>
WATCH ?=
DERIVED := build
ICON := OldSkool Watch App/Assets.xcassets/AppIcon.appiconset/AppIcon.png

XCODEBUILD = xcodebuild -project $(PROJECT) -scheme "$(SCHEME)" -derivedDataPath $(DERIVED)
SIM_DEST   = -destination "platform=watchOS Simulator,name=$(SIMULATOR)"

.DEFAULT_GOAL := help
.PHONY: help build release install test ui-test check gif icon clean

help: ## List the targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  make %-9s %s\n", $$1, $$2}'

build: ## Build for the simulator (Debug)
	$(XCODEBUILD) $(SIM_DEST) -quiet build

release: ## Build the Release configuration for watchOS devices, as the App Store gets it
	$(XCODEBUILD) -configuration Release -destination generic/platform=watchOS -allowProvisioningUpdates -quiet build

install: ## Build the personal build and install it on your watch (WATCH=<udid> to choose)
	DERIVED_DATA=$(DERIVED) Tools/install_on_watch.sh $(WATCH)

test: ## Run the unit tests in the simulator
	$(XCODEBUILD) $(SIM_DEST) -only-testing:"OldSkool Watch AppTests" -quiet test

ui-test: ## Run the UI tests in the simulator (not the walkthrough recording)
	$(XCODEBUILD) $(SIM_DEST) -only-testing:"OldSkool Watch AppUITests" \
	  -skip-testing:"OldSkool Watch AppUITests/WalkthroughUITests" -parallel-testing-enabled NO -quiet test

check: build test ## Build and run the unit tests

gif: ## Record walkthrough.gif in the simulator (needs ffmpeg)
	Tools/record_walkthrough.sh

icon: ## Redraw the app icon and the README's icon.png (needs Pillow)
	mkdir -p $(DERIVED)
	python3 Tools/make_app_icon.py "$(ICON)" $(DERIVED)/icon-preview.png
	python3 Tools/make_icon_card.py "$(ICON)" icon.png

clean: ## Remove build output (the build folder)
	rm -rf $(DERIVED)
