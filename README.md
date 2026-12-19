# Bioink_DoE_R : Bioink Formulation Optimisation Using R
Implementation of Design of Experiments (DoE) and statistical optimisation methods in R, based on the published research:

**Upton, Mylona and Zimbitas (2025).**  </br>
*Utilising design of experiment to design an optimised bioink for 3D bioprinting,* Journal of Materials Science.  
[DOI: 10.1007/s10853-025-11076-1](https://doi.org/10.1007/s10853-025-11076-1)

## Project Overview

This project implements the statistical methodology originally applied using Minitab for the development and optimisation of a bioink comprising hyaluronic acid (HA), alginate (ALG) and dextran-40 (DEX).

The objective is to identify a bioink formulation that achieves a target viscosity of `3.275 Pa·s` and assess the capability of the manufacturing process.

## Project Structure

| Part | Description | Methodology |
|---|---|---|
| 01 | [Factorial design](./01_Factorial_Design.R) | Two-level full factorial design with centre point |
| 02 | [Factorial analysis](./02_Factorial_Analysis.R) | Regression modelling, factor effects and interactions |
| 03 | [Mixture design](./03_Mixture_Design.R) | Extreme vertices mixture design |
| 04 | [Mixture analysis](./04_Mixture_Analysis.R) | Quadratic Scheffé regression, ANOVA, model performance and residual diagnostics |
| 05 | [Response optimisation](./05_Response_Optimisation.R) | Constrained numerical optimisation using L-BFGS-B and desirability analysis |
| 06 | [Process capability analysis](./06_Capability_Analysis.R) | Overall and within-batch capability and performance indices |

## Requirements

- R
- RStudio (optional)
- `readxl` package (required for Part 04)

All other calculations and statistical analyses are implemented using base R and its standard packages.

## Execution

The scripts are intended to be executed sequentially, from Part 01 to Part 06.

Part 06 can also be executed independently.

## Data Availability and Reproducibility

Published experimental data and summary statistics are used where available.

Unpublished experimental datasets and fitted regression models are excluded from this public repository. Consequently, Parts 04 and 05 require the relevant experimental data and fitted model, respectively, to be executed.

NOTE: Minor differences between the calculated results and the original Minitab outputs may arise from numerical methods and rounding of published data.

## Citation

If using this methodology or code in academic work, please cite the associated publication referenced above.

## Licence

The source code in this repository is licensed under the
[MIT Licence](LICENSE).

This licence applies to the source code only and does not
extend to unpublished experimental datasets or fitted models.

## Developed By:
Matter and Models [(matterandmodels0001)](https://github.com/matterandmodels0001)
