DOCKER_IMAGE ?= ghdl/ext:latest
HOST_ROOT ?= $(abspath ..)
CONTAINER_ROOT ?= /work
CONTAINER_WORKDIR ?= $(CONTAINER_ROOT)/$(notdir $(CURDIR))

PROJECT_NAME ?= multiplier_8_bit

TOP ?= $(PROJECT_NAME)_testbench
SRC ?= ../decoder/decoder.vhd ../mux/mux_select.vhd ../counter/counter.vhd ../shifter/shifter.vhd ../register/register.vhd ../multiplier/mult.vhd multiplier_8_bit.vhd testbench.vhd
STD ?= 08

BUILD_DIR ?= build
STOP ?= 2000ns
WAVE_NAME ?= wave.ghw
WAVE ?= $(BUILD_DIR)/$(WAVE_NAME)

VIEWER ?= surfer
SURFER_CMD ?= surfer.sucl
SURFER_STATE ?= surfer_state.ron

ANALYZE_ARGS ?=
ELAB_ARGS ?=
SIM_ARGS ?=

QUARTUS_BIN ?= /opt/intelFPGA/25.1/quartus/bin
QUARTUS_SH ?= $(QUARTUS_BIN)/quartus_sh
QUARTUS_PGM ?= $(QUARTUS_BIN)/quartus_pgm
JTAGCONFIG ?= $(QUARTUS_BIN)/jtagconfig

QUARTUS_DIR ?= de10_lite
QUARTUS_PROJECT ?= de10_lite
QUARTUS_REVISION ?= $(QUARTUS_PROJECT)
QUARTUS_OUTPUT_DIR ?= output_files
SOF ?= $(QUARTUS_DIR)/$(QUARTUS_OUTPUT_DIR)/$(QUARTUS_PROJECT).sof

# Sources that trigger a Quartus rebuild when changed
QUARTUS_SRC ?= multiplier_8_bit_de10_lite_port.vhd multiplier_8_bit.vhd \
	../decoder/decoder.vhd ../register/register.vhd ../multiplier/mult.vhd \
	../mux/mux_select.vhd ../counter/counter.vhd ../shifter/shifter.vhd \
	$(QUARTUS_DIR)/$(QUARTUS_PROJECT).qsf $(QUARTUS_DIR)/$(QUARTUS_PROJECT).sdc

# Override CABLE to pick a specific programmer, for example:
# make quartus-flash CABLE="USB-Blaster [USB-0]"
CABLE ?=
PGM_MODE ?= jtag

ANALYZE_STAMP := $(BUILD_DIR)/analyze.stamp
ELAB_STAMP := $(BUILD_DIR)/elaborate.stamp

DOCKER_RUN = docker run --rm -v "$(HOST_ROOT):$(CONTAINER_ROOT)" -w "$(CONTAINER_WORKDIR)" $(DOCKER_IMAGE)
GHDL_STD = --std=$(STD)
GHDL_WORKDIR = --workdir=$(BUILD_DIR)
PGM_ARGS = -m $(PGM_MODE)

ifneq ($(strip $(CABLE)),)
PGM_ARGS += -c "$(CABLE)"
endif

.PHONY: analyze elaborate sim view clean quartus-build quartus-jtag quartus-flash quartus-clean

$(BUILD_DIR):
	@mkdir -p $(BUILD_DIR)

$(ANALYZE_STAMP): $(SRC) | $(BUILD_DIR)
	@$(DOCKER_RUN) sh -c 'ghdl -a $(GHDL_STD) $(GHDL_WORKDIR) $(ANALYZE_ARGS) $(SRC)'
	@touch $@

$(ELAB_STAMP): $(ANALYZE_STAMP)
	@$(DOCKER_RUN) sh -c 'ghdl -e $(GHDL_STD) $(GHDL_WORKDIR) $(ELAB_ARGS) $(TOP)'
	@touch $@

$(WAVE): $(ELAB_STAMP)
	@$(DOCKER_RUN) sh -c 'ghdl -r $(GHDL_STD) $(GHDL_WORKDIR) $(TOP) --wave=$(WAVE) --stop-time=$(STOP) $(SIM_ARGS)'
	@echo "Simulation done: $(WAVE)"

analyze: $(ANALYZE_STAMP)

elaborate: $(ELAB_STAMP)

sim: $(WAVE)

view: $(WAVE)
	@if ! command -v $(VIEWER) >/dev/null 2>&1; then \
		echo "$(VIEWER) not found in PATH."; \
		exit 1; \
	fi
	@if [ "$(VIEWER)" = "surfer" ]; then \
		CMD='$(VIEWER) "$(WAVE)"'; \
		if [ -f "$(SURFER_CMD)" ]; then CMD="$$CMD --command-file $(SURFER_CMD)"; fi; \
		if [ -f "$(SURFER_STATE)" ]; then CMD="$$CMD --state-file $(SURFER_STATE)"; fi; \
		eval "$$CMD"; \
	else \
		$(VIEWER) "$(WAVE)"; \
	fi

quartus-build:
	@cd "$(QUARTUS_DIR)" && "$(QUARTUS_SH)" --flow compile "$(QUARTUS_PROJECT)" -c "$(QUARTUS_REVISION)"

quartus-jtag:
	@"$(JTAGCONFIG)"

quartus-flash: $(SOF)
	@"$(QUARTUS_PGM)" $(PGM_ARGS) -o "p;$(SOF)"

$(SOF): $(QUARTUS_SRC)
	@$(MAKE) quartus-build

quartus-clean:
	@rm -rf $(QUARTUS_DIR)/$(QUARTUS_OUTPUT_DIR) $(QUARTUS_DIR)/db $(QUARTUS_DIR)/incremental_db
	@rm -f $(QUARTUS_DIR)/$(QUARTUS_PROJECT).qws

clean: quartus-clean
	@rm -rf $(BUILD_DIR)
	@rm -f e~$(TOP).o $(TOP)