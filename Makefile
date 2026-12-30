# -----------------------------------------------------------------------------
# Vs-Haxe-UT - Nintendo 3DS build (Haxe3DS + hxcpp)
#
#   make 3dsx  -> output.3dsx (Homebrew Launcher executable)
#   make cia   -> output.cia  (installable title)
#   make all   -> 3dsx + cia
#   make clean
#
# haxe3DS compiles the game and produces export/output (the linked ARM ELF),
# then copies this Makefile to export/ and runs `make clean && make all`.
# All paths are relative to the export/ directory.
#
# Needs: haxe, hxcpp (PsychEngine-report/hxcpp), haxe3ds, libcwav, libncsnd,
#        devkitPro (devkitARM + 3ds-dev + portlibs), makerom
# -----------------------------------------------------------------------------

DEVKITPRO  ?= /opt/devkitpro
DEVKITARM  ?= $(DEVKITPRO)/devkitARM
PATH := $(DEVKITARM)/bin:$(DEVKITPRO)/tools/bin:$(PATH)

# When make runs from export/ (as haxe3DS does), paths are relative to export/
# Haxe3DS outputs the ELF as either output (a file) or output/output.elf (inside dir)
ELF := $(firstword $(wildcard output/*.elf output))
ICON   := ../resources/icon.png
SMDH   := icon.smdh
BANNER := banner.bnr

3DSX   := $(TARGET).3dsx
CIA    := $(TARGET).cia

TITLE  := Vs-Haxe-UT
AUTHOR := ArkoseLabs

.PHONY: all cia 3dsx clean

all: 3dsx cia

# --- Homebrew Launcher executable -------------------------------------------
3dsx: $(ELF)
	@[ -f $(ELF) ] || { echo "ERROR: $(ELF) missing - run 'haxelib run haxe3ds -c' first"; exit 1; }
	makerom -f 3dsx -o $(3DSX) $(ELF) -icon $(ICON)
	@echo built ... $(3DSX)

# --- Installable CIA title --------------------------------------------------
# bannertool doesn't execute in the devkitpro container, so CIA is built
# without a banner. The banner is optional for CIA installation.
cia: $(ELF)
	@[ -f $(ELF) ] || { echo "ERROR: $(ELF) missing - run 'haxelib run haxe3ds -c' first"; exit 1; }
	@if [ -f "$(BANNER)" ]; then \
		makerom -f cia -o $(CIA) $(ELF) -banner $(BANNER); \
	else \
		echo "WARNING: No banner.bnr available, building CIA without banner"; \
		makerom -f cia -o $(CIA) $(ELF); \
	fi
	@echo built ... $(CIA)

# Banner + icon (SMDH) for the CIA installable title (optional - bannertool may not work)
$(SMDH): $(ICON)
	@bannertool makesmdh -s "$(TITLE)" -l "$(TITLE)" -p "$(AUTHOR)" -i $(ICON) -o $(SMDH) 2>/dev/null || echo "WARNING: bannertool failed, skipping SMDH"

$(BANNER): $(SMDH)
	@bannertool makebnr -a $(SMDH) -o $(BANNER) 2>/dev/null || echo "WARNING: bannertool failed, skipping banner"

clean:
	# Don't delete $(ELF) (the ELF) - haxe3DS built it; make only packages it
	rm -f $(3DSX) $(CIA) $(SMDH) $(BANNER)
	rm -rf obj
