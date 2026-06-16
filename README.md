# Digital Twin for Intelligent Assembly & Sorting — ABB Robotics, CodeSys PLC & AI Vision

A full-stack digital twin of an industrial assembly and sorting production cell, integrating 3D simulation, dual ABB robot programming, PLC control logic, and a deep learning vision system into one coordinated automation pipeline. Built as a virtual commissioning environment for the SYM-BIOTIC production cell at ASSAR Industrial Innovation Arena, in collaboration with the University of Skövde (SMART research group).

![Cell Overview](assets/cell-overview.png)

---

## Demo

A complete assembly cycle: the vision system classifies four incoming parts (Bottom, Cylinder × 2, Top), the IRB6620 assembly robot picks and assembles them sequentially, and the IRB1200 sorting robot places the finished assembly in the output bin. A defective part is also detected and routed directly to the reject bin.

<video src="assets/demo.mp4" controls width="100%"></video>

> If the video does not render, download [`assets/demo.mp4`](assets/demo.mp4) directly.

---

## Overview

This project replicates the behaviour of a real industrial production cell entirely in a virtual environment, before any deployment on physical hardware. The cell performs automated assembly and sorting of a multi-part product:

1. Parts are dropped onto a conveyor belt.
2. A camera captures an image of each part and a deep learning model classifies it in real time.
3. The classification result is sent to a virtual PLC, which decides the part's routing.
4. Non-defective parts are routed to an ABB robot for sequential assembly (Bottom → Cylinder → Cylinder → Top).
5. Defective parts are routed directly to a sorting robot and placed in a reject bin.
6. Completed assemblies are picked up by the sorting robot and placed in a finished-goods bin.

![Assembled Product](assets/product-model.png)
*The multi-part product: Bottom, two Cylinders, and Top.*

The project demonstrates an end-to-end Industry 4.0 architecture — simulation, robotics, PLC control, and AI vision — all communicating over **OPC-UA**, with a Discrete Event Simulation layer used to quantify and optimize system throughput.

---

## System Architecture

| Layer | Tool | Role |
|---|---|---|
| 3D Simulation | Simumatik 3D | Virtual replica of the physical cell — conveyors, robots, sensors, stoppers, safety cage |
| Robot Control | ABB RobotStudio + RAPID | Path planning and motion programming for two ABB robots (IRB6620 assembly robot, IRB1200 sorting robot) |
| PLC Logic | CodeSys (Sequential Function Chart) | Central coordination — process sequencing, stopper control, signal tower, fault handling |
| AI Vision | Python + MobileNetV3 | Real-time part classification (Bottom / Cylinder / Top / Defective) |
| Communication | OPC-UA | Real-time, bidirectional data exchange between Simumatik, CodeSys, and Python |
| Performance Analysis | FACTS Analyzer (DES) | Discrete Event Simulation used to quantify throughput, lead time, and WIP, and to evaluate an optimized process flow |

All subsystems communicate over **OPC-UA**, the industry-standard protocol for machine-to-machine communication in smart manufacturing, making the architecture directly transferable to a physical cell without being rewritten from scratch.

---

## Simulation Environment — Simumatik 3D

The full production cell — conveyor loop, two ABB robots, control panel, signal tower, and safety fencing — was modelled in Simumatik 3D to replicate the layout and behaviour of the physical SYM-BIOTIC cell. Each part model (originally designed in Autodesk Inventor) was imported and configured with realistic physical properties: mass, inertia, friction, bounciness, and collision geometry. I/O signals were mapped between Simumatik and CodeSys via OPC-UA to enable real-time, bidirectional communication across the system.

A three-colour signal tower communicates live system status: **green** for normal operation, **yellow** while the assembly robot is actively picking a part, and **red** for an error condition such as a defective part detection or unexpected part removal.

> **Note:** The Simumatik environment was built directly in Simumatik's cloud-based online platform. Where exportable, the project file is included in [`simumatik/`](simumatik/); otherwise, this folder contains configuration notes and the exported component file documenting the build.

---

## Robot Programming — RobotStudio & RAPID

Two ABB robots were programmed using RobotStudio and RAPID:

- **ABB IRB6620 (Assembly Robot)** — picks individual parts from the conveyor and assembles them sequentially. Programmed with a counter-based state machine: an incoming digital signal increments a counter, which triggers one of four assembly functions (`bottom()`, `cylinder1()`, `cylinder2()`, `top()`). Each function executes a `MoveL` motion sequence to predefined targets and controls a vacuum gripper via digital output signals.
- **ABB IRB1200 (Sorting Robot)** — picks completed assemblies and defective parts, sorting them into the appropriate output bin.

All target positions were defined and validated in RobotStudio to match their corresponding coordinates in the Simumatik environment, and all digital I/O signals (`in0`–`in3`, `out0`–`out3`) were mapped to the Local I/O system to communicate with the PLC.

![RobotStudio — Both Robots with Target Paths](assets/robotstudio-robots.png)
*IRB6620 (left) and IRB1200 (right) with their validated target positions in RobotStudio.*

The RAPID source files for both robots are in [`rapid/`](rapid/).

---

## PLC Logic — CodeSys

The central coordination of the cell is implemented as a Sequential Function Chart (SFC) in CodeSys, acting as the system's virtual brain. The SFC manages the complete process flow:

1. **Initialization** — waits for the start button, resets trigger variables.
2. **Part detection & image capture** — stops the part at the detection station and triggers the camera.
3. **Vision result routing** — reads the classification result from the OPC-UA variable `GVL.vision_result` and branches into one of three paths: standard assembly parts, the final Top part (longer cycle, completes the assembly), or defective parts (rejection path with red light activation).
4. **Process execution** — manages stopper control at multiple conveyor positions, robot trigger signals, and the signal tower state throughout the cycle.

The CodeSys project file is in [`codesys/`](codesys/).

---

## AI Vision System

A deep learning model based on the **MobileNetV3** architecture performs real-time part classification. A camera in the Simumatik environment captures an image of each part as it reaches the detection station; the image is processed in Python, which outputs a predicted class label and confidence score. The result is transmitted to CodeSys via OPC-UA and used to determine the part's routing through the cell. A confidence threshold of **90%** filters out low-certainty predictions before the result is passed to the PLC — anything below threshold is treated as a defective part.

A custom **Vision System Monitor** GUI (visible in the top-left of the simulation screenshot) displays the detected class and confidence score in real time during simulation.

**Model performance** — evaluated via confusion matrix across three classes, achieving an overall classification accuracy of **90.5%**, with perfect classification (7/7) for the Cylinder and Top classes:

![Confusion Matrix](assets/confusion-matrix.png)

The vision system source is in [`vision-system/vision.py`](vision-system/vision.py).

---

## Performance Analysis — Discrete Event Simulation (FACTS Analyzer)

To quantify system performance beyond the 3D simulation, a Discrete Event Simulation (DES) model was built in **FACTS Analyzer**, mirroring the production flow (sources, buffers, conveyors, robots, and output stations) to evaluate throughput, lead time, and work-in-process (WIP) in numerical terms.

**Baseline model** — manually tracked process times showed the system completing one full assembly cycle (4 parts + 1 defective unit) in 4 minutes 4 seconds, yielding a throughput of **16 units/hour** (2,087 units/week over 6 working days). The model also revealed significant waiting/idle time across most resources, highlighting clear bottlenecks.

![DES Baseline Utilization](assets/des-baseline.png)

**Optimized model** — a redesigned process flow released new parts onto the line as soon as the previous part reached a calculated safe distance, rather than waiting for a full lap to complete, combined with minimum-capacity buffers to prevent inventory collapse. This raised throughput to **66 units/hour** (8,017 units/week) while keeping WIP stable at 6.6 — roughly a **4x improvement** in productivity over the baseline.

![DES Optimized Utilization](assets/des-optimized.png)

These results provide a data-driven basis for the system's physical implementation, indicating where process changes would yield the greatest efficiency gains.

The DES model files are in [`des-facts-analyzer/`](des-facts-analyzer/).

---

## Tech Stack

`Simumatik 3D` · `ABB RobotStudio` · `RAPID` · `CodeSys (IEC 61131-3 SFC)` · `Python` · `TensorFlow / MobileNetV3` · `OPC-UA` · `FACTS Analyzer (DES)`

---

## Repository Structure

```
├── assets/                  # Screenshots, figures, and demo video used in this README
├── rapid/                   # RAPID programs for both ABB robots + RobotStudio project
│   ├── irb6620-assembly-robot.mod
│   ├── irb1200-sorting-robot.mod
│   └── robotstudio-project.zip
├── codesys/                 # CodeSys project file (SFC logic)
│   └── codesys-project.project
├── vision-system/           # Python vision classification script + Vision Monitor GUI
│   ├── vision.py
│   └── requirements.txt
├── simumatik/               # Simumatik exported component file (cloud-based project)
│   └── simumatik-export.xml
├── des-facts-analyzer/      # FACTS Analyzer DES models (baseline + optimized)
│   ├── des-baseline.xml
│   └── des-optimized.xml
└── README.md
```

---

## Context

This project was developed as a virtual commissioning environment for the SYM-BIOTIC production cell at **ASSAR Industrial Innovation Arena**, Skövde, Sweden, in collaboration with the **University of Skövde (SMART research group)**. The goal was to validate robot programs, PLC logic, and AI vision pipelines in a safe virtual environment ahead of deployment on the real physical cell, and to provide a quantitative basis (via DES analysis) for optimizing the system before implementation.
