##################################################
# Bioink formulation optimisation using R
# Part 5: Response optimisation
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################
# The objective is to use our fitted quadratic Scheffé model to identify a bioink formulation that achieves a predicted viscosity of 3.275 Pa·s.

ScheffeModel <- readRDS("ScheffeModel_PRIVATE.rds") # Import the fitted Scheffe regression model (see 04_Mixture_Analysis)
