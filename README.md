# ADAS Adaptive Cruise Control — AUTOSAR & Functional Safety Validation

## Project Overview

Development and verification of an Adaptive Cruise Control (ACC) system using a Model-Based Design approach, AUTOSAR Classic software component architecture, and preliminary ISO 26262 functional safety analysis.

The project focuses on automotive embedded software testing, controller validation, fault injection, and MIL/SIL equivalence.

## Technologies and Tools

- MATLAB R2023a
- Simulink and Stateflow
- AUTOSAR Blockset
- Embedded Coder
- Embedded C and ARXML
- Python
- ISO 26262 concepts
- Model-in-the-Loop (MIL)
- Software-in-the-Loop (SIL)
- Fault Injection
- Git and GitHub

## System Architecture

The ACC controller processes vehicle speed, target vehicle speed, following distance, and sensor fault information to generate acceleration commands and controller states.

### Controller Operating Modes

| State | Operating Mode |
|---|---|
| 0 | Speed Control |
| 1 | Distance Control |
| 2 | Emergency Braking |
| 3 | Sensor Fault Mode |

## AUTOSAR Classic Implementation

The ACC controller was implemented as an AUTOSAR software component (SWC).

### Receiver Ports

- distance
- ego_speed
- target_speed
- sensor_fault

### Sender Ports

- accel_cmd
- state

### Runnables

- ACC_SWC_Init
- ACC_SWC_Step

The controller uses a 10 ms simulation step. Embedded C source files and AUTOSAR ARXML descriptions were generated using Embedded Coder.

## Verification and Validation

### MATLAB Functional Testing

| Test Case | Result |
|---|---|
| Speed Control | PASS |
| Distance Control | PASS |
| Emergency Braking | PASS |
| Sensor Fault Injection | PASS |

**Results: 4/4 functional test cases passed.**

### MIL/SIL Equivalence

The generated AUTOSAR C code was compiled and executed in Software-in-the-Loop mode.

| Metric | Result |
|---|---|
| Simulation duration | 10 seconds |
| Number of samples | 1001 |
| Acceleration error (displayed precision) | 0.0000000000 |
| Controller state error | 0 |
| MIL/SIL equivalence | PASS |

![MIL SIL Comparison](SIL_Results/ACC_MIL_SIL_Comparison.png)

### Python Automated Validation

| Verification | Result |
|---|---|
| Sample Count | PASS |
| Finite Values | PASS |
| Acceleration Equivalence | PASS |
| State Equivalence | PASS |
| State Transitions | PASS |
| Fault Response | PASS |

**Results: 6/6 automated data checks passed.**

## Functional Safety — ISO 26262

A preliminary academic functional safety analysis was conducted, including:

- Hazard Analysis and Risk Assessment (HARA)
- Failure Mode and Effects Analysis (FMEA)
- Preliminary ASIL classification
- Safety Goals
- Safety Requirements
- Requirements-to-test traceability

The safety analysis identifies potential hazards, proposed mitigation mechanisms, and available validation evidence.

## Repository Structure

| Directory | Description |
|---|---|
| ACC_Results | MATLAB test scripts and functional validation results |
| AUTOSAR_Architecture | AUTOSAR models, generated C code and ARXML files |
| SIL_Results | MIL/SIL comparison data and plots |
| Functional_Safety | HARA, FMEA, safety goals and traceability |
| Python_Validation | Automated result validation and test report |

## Running Python Validation

From the repository root, execute:

`python Python_Validation/validate_acc.py`

No third-party Python packages are required.

## Project Limitations

This project is an academic simulation-based implementation. The reported results apply to the executed test scenarios.

The Python checks analyze existing simulation results rather than executing additional simulations.

Full AUTOSAR BSW/RTE integration, physical ECU deployment, HIL testing, exhaustive safety verification, and ISO 26262 certification are outside the project scope.

## Author

Fatima-Zahrae Idrissi Jaouzi

Master's Student — Embedded Systems and Robotics

Interests: Automotive Embedded Systems, ADAS, Software Verification, Hardware Verification and Functional Safety.