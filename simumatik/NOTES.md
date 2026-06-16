# Simumatik — Project Notes

The production cell was built directly in Simumatik's cloud-based online platform.

## What's in this folder

- `simumatik-export.xml` — exported component/scene file from the Simumatik environment.

## Build notes

- All part models were originally designed in Autodesk Inventor and imported into Simumatik.
- Physical properties configured per part: mass, inertia, friction, bounciness, collision geometry.
- I/O signals mapped to CodeSys via OPC-UA (bidirectional, 100 ms subscription interval).
- Camera placed at the detection station; captured image path read by `vision.py`.
- Signal tower configured with three states: green (idle/running), yellow (robot picking), red (fault/defect).
