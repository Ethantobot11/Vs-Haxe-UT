# -----------------------------------------------------------------------------
# Vs-Haxe-UT - Wii build (G2X-Wii directly)
#
#   make dol      -> export/Main.dol
#   make wad      -> Vs-Haxe-UT.wad (installable channel, needs trucha template)
#   make hbc      -> Vs-Haxe-UT-wii.zip (Homebrew Channel app)
#   make all      -> dol + wad + hbc
#   make clean
#
# Needs haxe, hxcpp (hxcpp-wiiu), g2x (G2X-Wii), devkitPro, libogc on
# the PATH.
# -----------------------------------------------------------------------------

HAXE       ?= haxe
HXML       ?= build.hxml
BUILD      ?= export
TARGET     ?= Main
OUTPUT_NAME ?= Vs-Haxe-UT

-include resources/meta.mk

APP_NAME   ?= Vs-Haxe-UT
APP_SHORT  ?= VHUT
APP_AUTHOR ?= ArkoseLabs

ICON       ?= resources/icon.png
AUDIO      ?= resources/audio.wav
META       ?= resources/meta.xml

DOL        := $(BUILD)/$(TARGET).dol
ELF        := $(BUILD)/$(TARGET).elf
ROMFS      ?= assets
CONTENT    := $(BUILD)/content

WAD_NAME   := $(OUTPUT_NAME)
WAD        := $(WAD_NAME).wad
HBC_ZIP    := $(WAD_NAME)-wii.zip
HBC_DIR    := $(BUILD)/hbc/$(APP_NAME)
TEMPLATE_WAD ?= template.wad

.PHONY: all dol wad hbc content clean

all: dol wad hbc

dol:
	$(HAXE) $(HXML)

content:
	rm -rf $(CONTENT)
	mkdir -p $(CONTENT)
	[ ! -d "$(ROMFS)" ] || cp -r $(ROMFS)/* $(CONTENT)/

wad: dol content
	@echo "Building WAD (needs trucha template + make_wad.py)"
	@if [ -f "$(TEMPLATE_WAD)" ]; then \
		python3 tools/make_wad.py $(TEMPLATE_WAD) $(DOL) $(WAD_NAME).wad 0001000144454C54 resources/wii/icon.png; \
	else \
		echo "WARNING: No trucha template found at $(TEMPLATE_WAD)"; \
		echo "Download one from https://github.com/Wii-Mini-Hacking/hbc/releases/download/v1.1.5/Open_HBC_1.1.5_LULZ.wad"; \
	fi

hbc: dol content
	@echo "Building HBC zip..."
	mkdir -p $(HBC_DIR)
	cp $(DOL) $(HBC_DIR)/boot.dol
	[ ! -f "$(ICON)" ] || cp $(ICON) $(HBC_DIR)/icon.png
	cp $(META) $(HBC_DIR)/meta.xml
	[ ! -d "$(ROMFS)" ] || cp -r $(ROMFS)/assets $(HBC_DIR)/assets 2>/dev/null || true
	cd $(BUILD)/hbc && zip -r ../$(HBC_ZIP) $(APP_NAME)
	@echo built ... $(HBC_ZIP)

clean:
	rm -rf $(BUILD) $(WAD_NAME).wad $(WAD_NAME)-wii.zip
