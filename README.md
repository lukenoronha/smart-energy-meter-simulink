# CTE Mini Project (Simulink)

Energy meter models built in Simulink, with a MATLAB script to generate a basic electricity bill from simulation outputs.

## Models
- Energy_Meter.slx
- Energy_Meter_Fixed.slx
- Energy_Meter_Fixed (1).slx
- Smart_Energy_Meter.slx
- Test.slx

## Scripts
- scripts/GenerateBill.m: reads `Energy_Out` and `Bill_Out` from the base workspace or from `simOut`

## Run
1. Open a model from the `models` folder in Simulink.
2. Run the simulation to produce `Energy_Out` and `Bill_Out`.
3. In MATLAB, run:

```matlab
GenerateBill
```

You can also call it with a simulation output object:

```matlab
GenerateBill(simOut)
```
