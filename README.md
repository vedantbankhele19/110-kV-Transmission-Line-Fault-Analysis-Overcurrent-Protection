# ⚡ 110 kV Transmission Line Fault Analysis & Automated Overcurrent Protection

**A MATLAB R2026b-based power system simulation project** featuring high-voltage transmission line modeling, symmetrical and asymmetrical fault analysis, and automated overcurrent relay protection using native Simscape Electrical blocks.

---

## 📌 Project Overview

This project models a **50 Hz radial transmission system** that steps up generation voltage from **11 kV to 110 kV** through a 100 km overhead transmission line.

The project focuses on:

- Modeling a 110 kV, 100 km three-phase transmission corridor.
- Verifying healthy steady-state power transfer.
- Simulating five standard symmetrical and asymmetrical short-circuit faults at the transmission line midpoint (50 km).
- Implementing automated overcurrent relay protection.
- Isolating faults using a three-phase circuit breaker.
- Comparing protected and unprotected system responses.

A MATLAB automation script (`run_5fault_study.m`) executes all five fault simulations and generates waveform plots and tabular comparisons.

---

## ⚡ System Specifications & Parameters

| Component | Parameter | Rating / Value |
|:---|:---|:---|
| System Frequency | Nominal Grid Frequency | **50 Hz** |
| Three-Phase Source | Line-to-Line RMS Voltage | **11 kV** |
| Step-Up Transformer | Rating | **25 MVA** |
| Transformer Ratio | Primary / Secondary | **11 kV / 110 kV** |
| Vector Group | Transformer Connection | **Dyn11** |
| Transmission Line | Total Length | **100 km** |
| Transmission Line | Resistance | **0.214 Ω/km** |
| Transmission Line | Inductance | **2.33 mH/km** |
| Receiving-End Load | Active Power (P) | **10 MW** |
| Receiving-End Load | Reactive Power (Q) | **2 MVAr** |
| Receiving-End Current | Approximate RMS Current | **53.5 A** |
| Overcurrent Relay | Pickup Threshold | **196 A** |
| Relay Setting | Rated Current Multiplier | **1.5 × Transformer Rated Current** |

---

## 🏗️ Simulink Model Architecture

The power system is constructed using **MATLAB Simulink and Simscape Electrical** three-phase physical network blocks.

### Main Components

- Three-Phase Voltage Source
- Three-Phase Two-Winding Transformer
- Three-Phase Circuit Breaker
- Three-Phase PI Section Transmission Line
- Three-Phase Fault Block
- Three-Phase Wye-Connected Load
- Voltage and Current Measurement Blocks

The transmission line is divided into two sections:

- **Section 1:** 50 km
- **Section 2:** 50 km

This arrangement allows fault injection at the 50 km midpoint.

### 🔌 Protection Logic

The automated overcurrent protection system consists of the following stages:

**1. Three-Phase Current Sensing**

- Measures sending-end current on the 110 kV side.
- Extracts phase currents (Ia, Ib, Ic).
- Calculates 50 Hz RMS phase currents.

**2. Maximum Phase Current Selection**

- Uses a MinMax block configured for maximum selection.
- Continuously tracks the highest phase current.
- Detects both balanced and unbalanced fault conditions.

**3. Threshold Detection**

- Compares maximum phase current against the relay pickup setting of **196 A**.
- A Relational Operator generates the trip signal when the measured current exceeds the threshold.

**4. Trip Latch and Circuit Breaker Operation**

- An S-R Flip-Flop latches the trip command.
- Maintains the breaker-open command after fault detection.
- Prevents automatic reclosing into an active fault.

---

## 🚀 How to Run the Simulation

### Prerequisites

- MATLAB **R2026b**
- Simulink
- Simscape
- Simscape Electrical

### Execution Steps

**Step 1:** Clone or download this repository.

**Step 2:** Open MATLAB R2026b and set the cloned repository folder as the Current Folder.

**Step 3:** Open the Simulink model:

`DAY_3AND4_POWER_SYSTEM_FAULT_MODEL_RELAY_PROTECTION.slx`

**Step 4:** Ensure Scope logging is enabled in Dataset format:

- `outV` – Voltage Scope
- `outI` – Current Scope

**Step 5:** Execute the automated simulation script in the MATLAB Command Window:

```matlab
run_5fault_study
```

The script automatically executes all five fault conditions and generates waveform plots and a comparative results table.

---

## 📊 Simulation Results & Protection Validation

### 1. Healthy Steady-State Verification

Under normal operating conditions:

- Active Power Load: **10 MW**
- Reactive Power Load: **2 MVAr**
- Source Voltage: **11 kV**
- Transformer Secondary Voltage: **110 kV**

The system successfully steps up the voltage from 11 kV to approximately **109 kV** at the receiving end.

The corresponding approximate line currents are:

- Transformer Primary: **535 A**
- Transformer Secondary: **53.5 A**

This verifies the system's steady-state voltage transformation and power transfer capability.

### 2. Unprotected Fault vs. Protected Fault

A three-phase fault is introduced at:

- **Fault Initiation:** 0.10 s
- **Fault Location:** 50 km
- **Fault Duration:** 0.10 s

| Operating Condition | System Response |
|:---|:---|
| **Relay OFF (Unprotected)** | High short-circuit current persists during the fault, accompanied by bus voltage collapse. |
| **Relay ON (Protected)** | The relay detects the overcurrent condition and sends a trip command to the circuit breaker, isolating the fault. |

**Protection Performance:**

- Relay detection occurs within approximately half a cycle.
- Circuit breaker interrupts the fault current at an appropriate current zero.
- Fault isolation is achieved in less than **20 ms**.

### 3. Automated Five-Fault Benchmark

The `run_5fault_study.m` script evaluates five standard fault conditions at the 50 km transmission line midpoint.

**Fault simulation is performed with the relay disconnected to evaluate the unprotected short-circuit response.**

| Fault Type | Simscape Mode | Peak Fault Current (A) | Minimum Phase Voltage (kV) |
|:---|:---:|---:|---:|
| **L-G (a-g)** | 1 | 2,738.7 | 138.96 |
| **L-L (a-b)** | 4 | 3,265.8 | 124.44 |
| **L-L-G (a-b-g)** | 7 | 3,678.7 | 126.22 |
| **L-L-L (a-b-c)** | 10 | 4,136.7 | 131.28 |
| **L-L-L-G (a-b-c-g)** | 11 | 4,136.7 | 131.28 |

---

## 💡 Key Engineering Insights

### 1. Symmetrical Fault Equivalence

The L-L-L and L-L-L-G faults produce nearly identical peak fault currents in this simulation.

This occurs because, under balanced three-phase fault conditions:

\[
I_a+I_b+I_c=0
\]

Therefore, the ground-return current is ideally zero, resulting in negligible influence from the ground connection.

### 2. Overcurrent Relay Pickup Selection

The relay pickup threshold is selected as approximately **1.5 times the rated secondary current of the 25 MVA transformer**.

Transformer rated secondary current:

\[
I_{rated}=\frac{25\times10^6}
{\sqrt{3}\times110\times10^3}
\]

\[
I_{rated}\approx131.2\ A
\]

Relay pickup setting:

\[
I_{pickup}=1.5\times131.2
\]

\[
\boxed{I_{pickup}\approx196\ A}
\]

This setting provides an overcurrent detection threshold above the transformer's rated full-load current.

---

## 🛠️ Tools & Technologies

| Tool | Application |
|:---|:---|
| **MATLAB R2026b** | Simulation automation and data analysis |
| **Simulink** | Power system modeling |
| **Simscape Electrical** | Three-phase physical network modeling |
| **MATLAB Scripting** | Automated five-fault analysis |
| **Scope & Data Logging** | Voltage and current waveform analysis |

---

## 🎯 Project Outcomes

- Developed a 110 kV, 100 km three-phase transmission system model.
- Implemented a midpoint fault simulation arrangement.
- Analyzed five symmetrical and asymmetrical short-circuit fault conditions.
- Designed automated overcurrent detection and trip-latching logic.
- Integrated relay logic with a three-phase circuit breaker.
- Compared protected and unprotected fault responses.
- Automated simulation execution and result visualization using MATLAB scripting.

---

**Project Domain:** Electrical Power Systems | Power System Protection | Fault Analysis | MATLAB & Simulink
