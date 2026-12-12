##################################################
# Bioink formulation optimisation using R
# Part 4: Mixture regression analysis
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################

install.packages("readxl")           #needed for opening excel files

# Load the readxl package
library(readxl)

# Import the mixture experimental design (see 03_Mixture_Design)
mixture <- read.csv("mixture_design.csv")

# Import viscosity dataset
# NOTE: Private dataset; add your own viscosities when using this script.  
experimental <- read_excel("mixture_data_PRIVATE.xlsx")



