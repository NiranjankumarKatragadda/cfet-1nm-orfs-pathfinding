export PLATFORM               = cfet_1nm
export DESIGN_NAME            = ibex_top

export VERILOG_FILES          = $(sort $(wildcard $(DESIGN_HOME)/src/$(DESIGN_NAME)/*.v))
export SDC_FILE               = $(DESIGN_HOME)/$(PLATFORM)/ibex/constraint.sdc

export DIE_AREA               = 0 0 40.0 40.0
export CORE_AREA              = 2.5 2.5 37.5 37.5
export PLACE_DENSITY          = 0.60
export SKIP_LAST_GASP         ?= 1
