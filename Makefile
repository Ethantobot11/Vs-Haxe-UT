# -----------------------------------------------------------------------------
# Vs-Haxe-UT - Wii U build (G2X-WiiU directly, no Citro)
#
#   make rpx      -> export/Main.rpx
#   make wuhb     -> export/Main.wuhb (installable bundle, default)
#   make wup      -> export/wup_out (installable WUP title, needs Java + NUSPacker)
#   make rpx-assets -> export/rpx-assets/ (RPX + assets for Homebrew Launcher)
#   make timramisu  -> export/timramisu/ (RPX + assets + meta.xml for HBL)
#   make bundle   -> export/Vs-Haxe-UT-wiiu.zip (RPX + assets + meta.xml zipped)
#   make all      -> rpx + wuhb + wup + bundle
#   make clean
#
# Needs haxe, hxcpp (hxcpp-wiiu), g2x (G2X-WiiU), devkitPro and wuhbtool on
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
BANNER     ?= resources/banner.png
AUDIO      ?= resources/audio.wav

RPX        := $(BUILD)/$(TARGET).rpx
WUHB       := $(BUILD)/$(TARGET).wuhb
ROMFS      ?= assets
CONTENT    := $(BUILD)/content

WUHB_FLAGS := --name="$(APP_NAME)" --short-name="$(APP_SHORT)" --author="$(APP_AUTHOR)"

ifneq (,$(wildcard $(ICON)))
WUHB_FLAGS += --icon=$(ICON)
endif
ifneq (,$(wildcard $(BANNER)))
WUHB_FLAGS += --tv-image=$(BANNER) --drc-image=$(BANNER)
endif

.PHONY: all rpx wuhb assets content wup rpx-assets timramisu bundle clean

all: rpx wuhb wup bundle

rpx:
	$(HAXE) $(HXML)

assets:
	@echo "Copying PNG+XML/OGG/MP3 assets as-is (no CEA/T3X conversion needed)"
	@echo "Assets are loaded directly from fs:/vol/content/assets/"

content: assets
	rm -rf $(CONTENT)
	mkdir -p $(CONTENT)
	[ ! -d "$(ROMFS)" ] || cp -r $(ROMFS)/* $(CONTENT)/
	[ ! -f "$(AUDIO)" ] || cp $(AUDIO) $(CONTENT)/banner.wav

wuhb: rpx content
	wuhbtool $(RPX) $(WUHB) --content=$(CONTENT) $(WUHB_FLAGS)
	@echo built ... $(WUHB)

# ---- Installable WUP title (needs Java + NUSPacker) ----
NUSPACKER  ?= java -jar /opt/devkitpro/tools/bin/NUSPacker.jar
TITLE_ID   ?= 0005000014F4E002
COMMON_KEY ?= d7b00402659ba2abd2cb0db27fa2b656
RPX_NAME   ?= app.rpx
WUP_DIR    := $(BUILD)/wup
WUP_OUT    := $(BUILD)/wup_out

# group_id is a 4-byte hex field (e.g. 0000E002 from 0005000014F4E002),
# padded with leading zeros to match length="4" in meta.xml (FNF format).
GROUP_ID   := 0000$(shell echo $(TITLE_ID) | cut -c11-14)

# Wii U meta images required by the Home Menu:
#   iconTex.tga      128x128  32-bit BGRA  (system menu icon)
#   bootTvTex.tga    1280x720 24-bit BGR   (TV boot screen)
#   bootDrcTex.tga   854x480  24-bit BGR   (GamePad boot screen)
#   bootLogoTex.tga  170x42   32-bit BGRA  (boot logo, derived from icon)
WIIU_META  := $(WUP_DIR)/meta

wup: rpx content
	rm -rf $(WUP_DIR) $(WUP_OUT)
	mkdir -p $(WUP_DIR)/code $(WUP_DIR)/content $(WIIU_META)
	cp $(RPX) $(WUP_DIR)/code/$(RPX_NAME)
	cp -r $(CONTENT)/* $(WUP_DIR)/content/
	# Generate Wii U channel meta images from PNG sources (FNF/DELTASHIT style)
	[ ! -f "$(ICON)" ] || convert "$(ICON)" -resize 128x128 "$(WIIU_META)/iconTex.tga"
	[ ! -f "$(BANNER)" ] || convert "$(BANNER)" -resize 854x480! "$(WIIU_META)/bootDrcTex.tga"
	[ ! -f "$(BANNER)" ] || convert "$(BANNER)" -resize 1280x720! "$(WIIU_META)/bootTvTex.tga"
	[ ! -f "$(ICON)" ] || convert "$(ICON)" -resize 170x42! "$(WIIU_META)/bootLogoTex.tga"
	cp -f resources/wup/*.tga $(WIIU_META)/ 2>/dev/null || true
	[ ! -f resources/wup/bootSound.btsnd ] || cp -f resources/wup/bootSound.btsnd $(WIIU_META)/
	[ ! -f resources/wup/bootMovie.h264 ] || cp -f resources/wup/bootMovie.h264 $(WIIU_META)/
	python3 tools/fix_wup_tga.py $(WIIU_META)
	sed -e 's/@TITLE_ID@/$(TITLE_ID)/g' -e 's/@GROUP_ID@/$(GROUP_ID)/g' -e 's/@APP_NAME@/$(APP_NAME)/g' -e 's/@APP_SHORT@/$(APP_SHORT)/g' -e 's/@APP_AUTHOR@/$(APP_AUTHOR)/g' -e 's/WUP-P-VH02/WUP-P-$(shell echo $(TITLE_ID) | cut -c11-14)/g' resources/wup/meta.xml > $(WIIU_META)/meta.xml
	sed -e 's/@TITLE_ID@/$(TITLE_ID)/g' -e 's/@GROUP_ID@/$(GROUP_ID)/g' resources/wup/app.xml > $(WUP_DIR)/code/app.xml
	sed -e 's/@GROUP_ID@/$(GROUP_ID)/g' -e 's/@RPX_NAME@/$(RPX_NAME)/g' resources/wup/cos.xml > $(WUP_DIR)/code/cos.xml
	$(NUSPACKER) -in $(WUP_DIR) -out $(WUP_OUT) -tID $(TITLE_ID) -encryptKeyWith $(COMMON_KEY)
	python3 tools/fix_wup.py $(WUP_OUT) $(TITLE_ID) $(COMMON_KEY)
	@echo built ... $(WUP_OUT)

# ---- RPX + assets bundle for Homebrew Launcher (TimRamisu) ----
RPX_ASSETS := $(BUILD)/rpx-assets
TIMRAMISU  := $(BUILD)/timramisu
BUNDLE_ZIP := $(BUILD)/$(OUTPUT_NAME)-wiiu.zip

rpx-assets: rpx content
	rm -rf $(RPX_ASSETS)
	mkdir -p $(RPX_ASSETS)
	cp $(RPX) $(RPX_ASSETS)/$(OUTPUT_NAME).rpx
	cp -r $(CONTENT)/* $(RPX_ASSETS)/
	@echo built ... $(RPX_ASSETS)

timramisu: rpx-assets
	rm -rf $(TIMRAMISU)
	mkdir -p $(TIMRAMISU)
	cp $(RPX) $(TIMRAMISU)/$(OUTPUT_NAME).rpx
	cp -r $(CONTENT)/* $(TIMRAMISU)/
	sed -e 's/@APP_NAME@/$(APP_NAME)/g' -e 's/@APP_AUTHOR@/$(APP_AUTHOR)/g' resources/wiiu/meta.xml > $(TIMRAMISU)/meta.xml
	@echo built ... $(TIMRAMISU)

bundle: timramisu
	rm -f $(BUNDLE_ZIP)
	cd $(TIMRAMISU) && zip -r ../$(OUTPUT_NAME)-wiiu.zip . 2>/dev/null; \
	if [ ! -f ../$(OUTPUT_NAME)-wiiu.zip ]; then cd $(TIMRAMISU) && zip -r ../$(OUTPUT_NAME)-wiiu.zip *; fi
	@echo built ... $(BUNDLE_ZIP)

clean:
	rm -rf $(BUILD)
