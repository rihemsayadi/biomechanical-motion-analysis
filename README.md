# Biomechanical Motion Analysis

![MATLAB](https://img.shields.io/badge/MATLAB-data%20analysis-blue) ![Coursework](https://img.shields.io/badge/UBC-BMEG%20230-blue)

Push-up range of motion analysis developed for BMEG 230 at UBC using my own MATLAB code.

## Objective

Investigate how push-up tempo affects elbow range of motion during eccentric and concentric phases. Three repetitions were analyzed at each target tempo (1, 2 and 4 seconds per repetition).

## Analysis pipeline

```mermaid
flowchart TD
    A[Shoulder, elbow and wrist coordinates] --> B[Timestamp alignment and interpolation]
    B --> C[Elbow angle calculation]
    C --> D[Five-sample median filter]
    D --> E[Phase segmentation]
    E --> F[Range of motion per phase]
    F --> G[Mean and standard deviation]
```

## Results

The original plots show lower mean ROM at the fast tempo and greater concentric than eccentric ROM at all three tempos in this experiment.

![Elbow angle over time](figures/Lab6_angle_time_MATLAB.png)

![Range of motion by tempo](figures/Lab6_ROM_MATLAB.png)

## Running the analysis

Open MATLAB and run `pushup_rom_analysis.m`. The input workbook belongs in `data/Lab 6 Data.xlsx`. The script exports trial and summary tables to `results/` and two figures to `figures/`.

## Repository structure

```text
pushup_rom_analysis.m
data/
figures/
results/
```
