-- Setup run mode for Eilmer
title = "Wedge Simulations - Uranus Peak Heating"

--config.flux_calculator = "adaptive_hanel_ausmdv"
config.flux_calculator = "hanel"
config.interpolation_order = 2 --formerly 1 16/05/24
config.reacting = true
config.solver_mode = 'steady'
config.viscous = true
config.mass_diffusion_model = "ficks_first_law"
config.diffusion_coefficient_type = "constant_lewis_number"
config.scale_species_after_reconstruction = true
config.enforce_species_density_positivity = true
config.extrema_clipping = true
config.save_residual_values=false
config.axisymmetric = true

--Refinement flux_calculator, added q factor here to vary x and y bounds independently
config.reactions_file = 'rr-gas-giant-3sp.lua'
nsp, nmodes, gmodel = setGasModel('gm-gas-giant-3sp.lua')

Q = GasState:new{gmodel}
Q.p = 812
Q.T = 857
Vel = 15623
molef = {H2=0.6, He=0.4}

H2_molar_mass = 2.016
He_molar_mass = 4.002602

H2_massf = (H2_molar_mass * molef['H2']) / (H2_molar_mass * molef['H2'] + He_molar_mass * molef['He'])
He_massf = (He_molar_mass * molef['He']) / (H2_molar_mass * molef['H2'] + He_molar_mass * molef['He'])

Q.massf = {H2 = H2_massf, He=He_massf}

gmodel:updateThermoFromPT(Q)
gmodel:updateSoundSpeed(Q)

initialState=FlowState:new{p=Q.p, T=2000,velx=Vel/2,massf=Q.massf}

--initialState=FlowSolution:new{dir='../R1_1storder_3sp', snapshot=3, nBlocks=16, make_kdtree=true,tag="initial"}

inflowState = FlowState:new{p=Q.p, T=Q.T, velx=Vel,
         massf=Q.massf}
flowDict = {inflow = inflowState, initial=initialState}


flowBCDict = {
        outflow=OutFlowBC_Simple:new{},
        symmetry=WallBC_WithSlip:new{},
        inflow=InFlowBC_Supersonic:new{flowCondition=inflowState},
        inflow_sf=InFlowBC_ShockFitting:new{flowState=inflowState},
        noslip_hot_wall=WallBC_NoSlip_FixedT:new{Twall=300, group='loads'},
   noslip_cold_wall=WallBC_NoSlip_FixedT:new{Twall=300, group='loads', catalytic_type='none'}
}

makeFluidBlocks(flowBCDict, flowDict)
--mpiDistributeBlocks{ntasks=64} --total nib*bjb


-- ri = 0.050
-- N_flows = 100
-- N_solutions = 10
-- flow_time = ri/Vel -- 2 radaii / flow velocity
-- config.max_time = N_flows*flow_time
-- config.dt_plot = config.max_time/N_solutions
-- config.dt_init = 5.0e-14
-- config.cfl_value = 0.5
-- config.max_step = 100000000
-- config.print_count=100
-- config.control_count=100

-- config.shock_fitting_delay = 20.0*flow_time
-- config.interpolation_delay = 40.0*flow_time

-- ==========================================================
-- Solver configuration
-- ==========================================================
--
NewtonKrylovGlobalConfig{
   number_of_steps_for_setting_reference_residuals = 1, --formerly 1
   stop_on_relative_residual = 1.0e-9,
   inviscid_cfl_only = true,
   use_line_search = false,
   use_physicality_check = true,
   max_linear_solver_iterations = 80, -- was 20
   max_linear_solver_restarts = 0,
   use_scaling = true,
   frechet_derivative_perturbation = 1.0e-50,
   
   -- preconditioner settings --
   use_preconditioner = true,
   preconditioner_perturbation = 1.0e-50,
   preconditioner = "ilu",
   ilu_fill = 0,
   use_fgmres = false,
   --max_fgmres_preconditioning_iterations = 30,

   -- steps / snapshot settings
   max_newton_steps = 10000,
   steps_between_snapshots = 50,
   total_snapshots = 100,
   steps_between_diagnostics = 1,
   steps_between_status = 20,
   write_loads = true,
   steps_between_loads_update = 1000,
   write_residual_values = false,
   write_snapshot_on_last_step = true,
   write_diagnostics_on_last_step = true,


   -- phase settings
   number_of_phases = 2,
   phase_changes_at_relative_residual = {1e-7},
   max_steps_in_initial_phases = {2000}
}

NewtonKrylovPhase:new{
   residual_interpolation_order = 1,
   jacobian_interpolation_order = 1,
   frozen_preconditioner = true,
   use_adaptive_preconditioner = true, --formerly false, this stopped it crashing at step 50 from negative values
   steps_between_preconditioner_update = 5,
   linear_solve_tolerance = 0.001, --formerly 0.001
   use_auto_cfl = true,
   threshold_relative_residual_for_cfl_growth = 0.6, --used to be 0.6 --used to be 0.1
   start_cfl = 2.0, -- formerly 5
   max_cfl = 10000, -- formerly 100
   auto_cfl_exponent = 0.9, --formerly 0.8 --formerly 0.6,
   --fgmres_preconditioning_solve_tolerance = 1e-2
}

NewtonKrylovPhase:new{
   start_cfl = 10.0,
   residual_interpolation_order = 2,
   jacobian_interpolation_order = 2,
   max_cfl = 10000
}
--
--NewtonKrylovPhase:new{
--        start_cfl = -1,
--        residual_interpolation_order =1 ,
--        jacobian_interpolation_order = 1,
--        max_cfl = 10000
--}
