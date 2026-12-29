# -----------------------------------------------------------------------------
# Vs-Haxe-UT - Nintendo 3DS build (Haxe3DS + hxcpp)
#
#   make 3dsx  -> export/output.3dsx (Homebrew Launcher executable)
#   make cia   -> export/output.cia  (installable title)
#   make all   -> 3dsx + cia
#   make clean
#
# haxe build.hxml (run by the Haxe3DS tool or CI) compiles the game and
# produces export/output (the linked ARM ELF). This Makefile only packages
# that ELF into a .3dsx and/or a .cia using devkitPro's bannertool + makerom.
#
# Needs: haxe, hxcpp (PsychEngine-report/hxcpp), haxe3ds, libcwav, libncsnd,
#        devkitPro (devkitARM + 3ds-dev + portlibs), bannertool, makerom
# -----------------------------------------------------------------------------

DEVKITPRO  ?= /opt/devkitpro
DEVKITARM  ?= $(DEVKITPRO)/devkitARM
PATH := $(DEVKITARM)/bin:$(DEVKITPRO)/tools/bin:$(PATH)

TARGET := output
BUILD  := export

ELF    := $(BUILD)/$(TARGET)
ICON   := resources/icon.png
SMDH   := $(BUILD)/icon.smdh
BANNER := $(BUILD)/banner.bnr

3DSX   := $(BUILD)/$(TARGET).3dsx
CIA    := $(BUILD)/$(TARGET).cia

TITLE  := Vs-Haxe-UT
AUTHOR := ArkoseLabs

.PHONY: all cia 3dsx clean

all: 3dsx cia

# --- Homebrew Launcher executable -------------------------------------------
3dsx: $(ELF)
	@[ -f $(ELF) ] || { echo "ERROR: $(ELF) missing - run 'haxe build.hxml' first"; exit 1; }
	makerom -f 3dsx -o $(3DSX) $(ELF) -icon $(ICON)
	@echo built ... $(3DSX)

# --- Installable CIA title --------------------------------------------------
cia: $(ELF)
	@[ -f $(ELF) ] || { echo "ERROR: $(ELF) missing - run 'haxe build.hxml' first"; exit 1; }
	@if [ -f "$(BANNER)" ]; then \
		makerom -f cia -o $(CIA) $(ELF) -banner $(BANNER); \
	else \
		echo "WARNING: No banner.bnr available, building CIA without banner"; \
		makerom -f cia -o $(CIA) $(ELF); \
	fi
	@echo built ... $(CIA)

# Banner + icon (SMDH) for the CIA installable title (optional - bannertool may not work in all containers)
$(SMDH): $(ICON)
	@bannertool makesmdh -s "$(TITLE)" -l "$(TITLE)" -p "$(AUTHOR)" -i $(ICON) -o $(SMDH) 2>/dev/null || echo "WARNING: bannertool failed, skipping SMDH"

$(BANNER): $(SMDH)
	@bannertool makebnr -a $(SMDH) -o $(BANNER) 2>/dev/null || echo "WARNING: bannertool failed, skipping banner"

clean:
	rm -rf $(BUILD)
