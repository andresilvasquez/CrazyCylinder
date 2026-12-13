# Crazy Cylinder

This repository contains the code and data associated with the study of vortex-induced vibrations (VIV) of a tethered cylinder moving through a confined fluid channel. The project originated from Problem #17, *Crazy Cylinder*, proposed for the International Physicists' Tournament (IPT) 2026.

The repository includes a finite-element solver developed in FreeFem++, Bash scripts for running simulation campaigns, experimental and numerical datasets, and a Jupyter notebook for data analysis and figure generation.

Two branches are maintained:
- `ipt`: contains the code and materials developed up to the IPT competition.
- `main`: contains the ongoing development of the project and the results presented in the accompanying manuscript.

## Repository structure

```text
CrazyCylinder/
├── codes/
│   ├── baseCode.edp
│   ├── dataAnalysis.ipynb
│   ├── Dockerfile
│   └── *.sh
├── data/
│   ├── rawSim/
│   └── rawExp/
├── figures/
│   └── *.png
└── manuscript.pdf
```

### `codes/`

Contains the computational tools used in the project:

- `baseCode.edp`: main FreeFem++ finite-element solver for the fluid-structure interaction simulations.
- `dataAnalysis.ipynb`: Jupyter notebook containing the data-processing and analysis routines used to generate the figures.
- `*.sh`: Bash scripts for organizing and launching the different simulation campaigns.
- `Dockerfile`: defines the computational environment used to run the FreeFem++ simulations.

### `data/`

Contains the raw numerical and experimental datasets in `.txt` format:

- `rawSim/`: numerical simulation data.
- `rawExp/`: experimental measurements.

### `figures/`

Contains the figures generated for the manuscript in PNG format.

### `manuscript.pdf`

PDF version of the manuscript describing the methodology and main findings of this project.

## Running the code

### Computational environment

The FreeFem++ environment can be reproduced using Docker. The `Dockerfile` is based on FreeFem++ v4.17 and includes the additional system dependencies required by the simulation scripts.

From the repository root, build the image with:

```bash
docker build -f codes/Dockerfile -t crazy-cylinder .
```

Start an interactive container with the repository mounted:

```bash
docker run --rm -it \
    -v "$(pwd)":/project \
    -w /project/codes \
    crazy-cylinder
```

The container starts in `codes/`, which is the expected working directory for the simulation scripts.

The Dockerfile also includes an optional Python environment for data analysis, currently commented out. This can be enabled if you wish to run the Jupyter notebook inside the container. For reproducing the numerical simulations, the default FreeFem++ environment is sufficient.

### Reproducing data

The Bash scripts in `codes/` automate the execution of the different simulation campaigns and organize the resulting datasets in `data/rawSim/`. These scripts cover the parameter sweeps and sensitivity analyses used in the study.

The processed numerical and experimental datasets used in the manuscript are already included in `data/`. The experimental recordings can be provided upon request. 

If the goal is only to reproduce the figures or check the data analysis script, there is no need to rerun the simulations, just refer to the `dataAnalysis.ipynb` notebook.

### Running simulations

For individual simulations with specific parameter values, the main solver can be executed directly from `codes/` using:

```bash
FreeFem++ -v 0 baseCode.edp -w 0.066 -vin 0.023 -mulabel 1.0 -l 0.6 -displacement 0.1 -vtk 0
```

The main input parameters are:

| Parameter | Description | Default | 
|---|---|---:|
| `-w` | Channel width (m) | 0.066 |
| `-vin` | Inflow velocity (m/s) | 0.023 |
| `-mulabel` | Fluid viscosity (1e-3 Pa * s) | 1.0 | 
| `-l` | Tether length (m) | 0.6 |
| `-displacement` | Initial transverse displacement (m) | 0.0 |
| `-vtk` | Save VTK output files | 0 (disabled) |

All parameters are optional and default to the values shown above. The viscosity parameter `mulabel` is a label corresponding to the viscosity cases considered in the study.

### Data analysis

The numerical and experimental results are analyzed using `dataAnalysis.ipynb`. The notebook reads the datasets from `../data/` and generates the figures stored in `../figures/`.

To run the notebook, use a Python environment with the required scientific Python packages installed and launch Jupyter from `codes/`.

## Main results

The study investigates the frequency response of a tethered cylinder undergoing vortex-induced vibrations in confined channels, combining a coupled-oscillator theoretical framework, two-dimensional finite-element simulations, and pulling-tank experiments.

![Experimental setup](figures/figure1.png)

### Coupled-oscillator model and confinement correction

- The coupled-oscillator model can be extended to describe the oscillation frequency response under hydrodynamic confinement.
- A confinement-corrected Strouhal number, \(St^* = St(1-D/W)\), collapses the results across the tested blockage ratios toward the unconfined-flow value \(St^*\approx 0.16\).

![Model predictions and modified Strouhal number](figures/figure2.png)

### Viscosity dependence

- The pendulum natural frequency decreases with increasing fluid viscosity and increases with confinement.
- The normalized oscillation frequency, \(f/f_n\), remains approximately constant across the explored viscosity range.

![Viscosity dependence of the oscillation frequency](figures/figure3.png)

For further details, see the accompanying manuscript.
