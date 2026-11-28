# Standalone Makefile for GxRat (gx_aclipper.lv2) + MODEP MODGUI
# Builds headless LV2 DSP plugin + bundled zita-resampler (no X11/GTK/Waf needed)

BUNDLE      := gx_aclipper.lv2
TARGET_SO   := gx_aclipper.so
BUILD_DIR   := build
OUT_BUNDLE  := $(BUILD_DIR)/$(BUNDLE)

CXX         ?= g++
STRIP       ?= strip

# Auto-detect MODEP LV2 install path (override with: make install INSTALL_DIR=/path)
ifeq ($(INSTALL_DIR),)
  ifneq ($(wildcard /usr/modep/lv2),)
    INSTALL_DIR := /usr/modep/lv2
  else
    INSTALL_DIR := /usr/local/lib/lv2
  endif
endif

LV2_CFLAGS  := $(shell pkg-config --cflags lv2 2>/dev/null)
OPT_FLAGS   ?= -O3 -fno-math-errno -fno-trapping-math

INCLUDES    := -Isrc -Isrc/dsp -Isrc/faust -Isrc/zita-resampler $(LV2_CFLAGS)
CXXFLAGS    += $(OPT_FLAGS) -fPIC -DPIC -fvisibility=hidden -std=c++11 -Wall $(INCLUDES)
LDFLAGS     += -shared -Wl,-z,noexecstack -Wl,-z,relro,-z,now -Wl,--exclude-libs,ALL
LDLIBS      += -lm

SRCS := \
	src/gx_aclipper.cpp \
	src/dsp/gx_resampler.cc \
	src/zita-resampler/resampler.cc \
	src/zita-resampler/resampler-table.cc

OBJS := $(patsubst src/%,$(BUILD_DIR)/obj/%.o,$(SRCS))

.PHONY: all check-lv2 install install-restart uninstall clean

all: check-lv2 $(OUT_BUNDLE)/$(TARGET_SO) $(OUT_BUNDLE)/manifest.ttl

check-lv2:
	@echo '#include <lv2.h>' | $(CXX) -x c++ $(INCLUDES) -E - >/dev/null 2>&1 || { \
		echo "ERROR: lv2.h not found. Install it first with:"; \
		echo "  sudo apt update && sudo apt install -y build-essential lv2-dev"; \
		exit 1; \
	}

$(BUILD_DIR)/obj/%.cpp.o: src/%.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) -c $< -o $@

$(BUILD_DIR)/obj/%.cc.o: src/%.cc
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) -c $< -o $@

$(OUT_BUNDLE)/$(TARGET_SO): $(OBJS)
	@mkdir -p $(OUT_BUNDLE)
	$(CXX) $(OBJS) $(LDFLAGS) $(LDLIBS) -o $@
	$(STRIP) --strip-unneeded $@

$(OUT_BUNDLE)/manifest.ttl: bundle/manifest.ttl bundle/gx_aclipper.ttl bundle/modgui.ttl $(wildcard bundle/modgui/*)
	@mkdir -p $(OUT_BUNDLE)/modgui
	cp -f bundle/manifest.ttl bundle/gx_aclipper.ttl bundle/modgui.ttl $(OUT_BUNDLE)/
	cp -f bundle/modgui/* $(OUT_BUNDLE)/modgui/

install: all
	@echo "Installing $(BUNDLE) to $(INSTALL_DIR)/$(BUNDLE) ..."
	install -d "$(INSTALL_DIR)/$(BUNDLE)/modgui"
	install -m 755 "$(OUT_BUNDLE)/$(TARGET_SO)" "$(INSTALL_DIR)/$(BUNDLE)/"
	install -m 644 "$(OUT_BUNDLE)/manifest.ttl" "$(OUT_BUNDLE)/gx_aclipper.ttl" "$(OUT_BUNDLE)/modgui.ttl" "$(INSTALL_DIR)/$(BUNDLE)/"
	install -m 644 "$(OUT_BUNDLE)/modgui/"* "$(INSTALL_DIR)/$(BUNDLE)/modgui/"
	@if id -u modep >/dev/null 2>&1; then \
		chown -R modep:modep "$(INSTALL_DIR)/$(BUNDLE)" 2>/dev/null || true; \
	fi
	@echo ""
	@echo "Done! Restart MODEP UI to load GxRat:"
	@echo "  sudo systemctl restart modep-mod-ui"

install-restart: install
	systemctl restart modep-mod-ui

uninstall:
	rm -rf "$(INSTALL_DIR)/$(BUNDLE)"

clean:
	rm -rf $(BUILD_DIR)
