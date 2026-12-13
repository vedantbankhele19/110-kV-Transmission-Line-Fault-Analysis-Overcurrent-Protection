110 kV Transmission Line Fault Analysis & Automated Overcurrent Protection
A high-voltage power system modeling, short-circuit fault simulation, and automated relay protection study built in MATLAB R2026b using native Simscape Electrical physical network blocks.
________________________________________
📌 Project Overview
This project models a 50 Hz radial transmission corridor stepping up generation from 11 kV to 110 kV across a 100 km overhead transmission line. It verifies healthy steady-state power transfer, injects five standard symmetrical and asymmetrical faults at the line midpoint (50 km), and  isolates faults using Overcurrent Relay logic coupled with a three-phase circuit breaker.
MATLAB automation script (run_5fault_study.m) allows users to simulate all 5-faults (L-G, L-L, L-L-G, L-L-L, L-L-L-G) comparison with automated waveform plotting and tabular reporting.
________________________________________
⚡ System Specifications & Parameters
Component	Parameter	Rating / Value
System Frequency	Nominal Grid Frequency	50 Hz
Three-Phase Source	Nominal Voltage (L-L RMS)	11 kV
Step-Up Transformer	Apparent Power / Ratio / Vector Group	25 MVA, 11 kV / 110 kV, Dyn11
Transmission Line	Total Length (Split into 50 km + 50 km)	100 km
Line 	Resistance	0.214 Ω/km
Line	Inductance	2.33 mH/km
Receiving-End Load	Active Power (P) / Inductive Reactive (Q)	10 MW, 2 MVAr (~53.5 A RMS at 110 kV)
Overcurrent Relay	Pickup Threshold / Trip Latch	196A (1.5 X Irated) 
________________________________________
🏗️ Simulink Model Architecture
The physical network is constructed using Simscape Electrical three-phase blocks (Voltage Source, Two-Winding Transformer, Circuit Breaker, Transmission Line, Fault, and Wye-Connected Load) interfaced with Simulink measurement and protection logic via PS-Simulink and Simulink-PS converters.
Protection Logic
1.	3-Phase Current Sensing: Measures sending-end current on the 110 kV bus and computes 50 Hz RMS phase currents (Ia, Ib, Ic).
2.	Maximum Phase Selection: A MinMax (max) block tracks the highest phase current to detect both balanced and unbalanced faults.
3.	Threshold & Trip Latch: When current exceeds the pickup threshold (> 196A), a Relational Operator triggers an S-R Flip-Flop latch, holding the trip command open (0) so the breaker does not reclose into an active fault.
________________________________________
🚀 How to Run the Simulation
1.	Clone or download this repository and open MATLAB R2026b.
2.	Set the cloned repository folder as your Current Folder in MATLAB.
3.	Ensure DAY_3AND4_POWER_SYSTEM_FAULT_MODEL_RELAY_PROTECTION.slx has Scope logging enabled in Dataset format (outV for Voltage Scope, outI for Current Scope).
4.	Run the teractive script in the MATLAB Command Window:
matlab
run_5fault_study
Use code with caution.
________________________________________
📊 Simulation Results & Protection Validation
1. Healthy Steady-State Verification
Under normal load (10 MW, 2 MVAr), the system steps up 11 kV input to ~109 kV at the receiving end (~535 A primary current stepping down to ~53.5 A secondary line current).
________________________________________
2. Unprotected Fault (Relay OFF) vs. Isolated Fault (Relay ON)
When a three-phase fault occurs at t = 0.10 s:
•	Relay OFF (Unprotected): High short-circuit current persists across the entire 0.10 s fault duration while bus voltage collapses.
•	Relay ON (Protected): The overcurrent relay detects the spike within half a cycle and opens the circuit breaker at current zero-crossing, isolating the fault in < 20 ms.
Unprotected Fault (Relay OFF)	Protected Fault (Relay ON)
	
________________________________________
3. Automated 5-Fault Benchmark (run_5fault_study.m)
Running automatically evaluates all five fault conditions at the 50 km midpoint(relay disconnected):
Fault Type	Simscape Mode	Peak Fault Current (A)	Min Phase Voltage (kV)	
L-G (a-g)	1	2,738.7	138.96	
L-L (a-b)	4	3,265.8	124.44 	
L-L-G (a-b-g)	7	3,678.7	126.22	
L-L-L (a-b-c)	10	4,136.7	131.28	
L-L-L-G (a-b-c-g)	11	4,136.7	131.28	
________________________________________
💡 Key Engineering Insights
•	Symmetrical Fault Equivalence: L-L-L and L-L-L-G produce nearly identical peak fault currents because balanced three-phase fault currents sum to zero (\(I_a + I_b + I_c = 0\)), resulting in negligible ground-return current.
•	General Load-Independent Pickup: Sizing the overcurrent threshold (196 A) to ~1.5× the 25 MVA transformer's rated secondary current (131.2 A) ensures reliable fault detection regardless of downstream customer load variations.

