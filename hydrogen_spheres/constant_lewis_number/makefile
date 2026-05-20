LMR_DIR := lmrsim

help:
	@echo "Main targets available are:"
	@echo "   prep"
	@echo "   run"
	@echo "   post"

prep: job.lua
	mkdir -p lmrsim
	prep-gas gas-giant-3sp.inp gm-gas-giant-3sp.lua
	prep-chem gm-gas-giant-3sp.lua reaction_scheme_higdon_25.lua rr-gas-giant-3sp.lua
	
	lmr prep-grid -j grid.lua
	lmr prep-sim

run:
	mpirun -np 8  lmrZ-mpi-run --max-wall-clock=-1 --verbose=0

post:
	lmr snapshot2vtk --all --add-vars="mach"
	#lmr slice-flow --slice-list="0,:,0,0;4,:,0,0;8,:,0,0;12,:,0,0" --add-vars="molef" --output=stag-line.data

clean:
	- rm -rf $(LMR_DIR)
	- rm -rf rr-gas-giant-3sp.lua gm-gas-giant-3sp.lua

debug:
	make prep
	make post
	
