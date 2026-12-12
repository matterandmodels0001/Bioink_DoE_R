##################################################
# Bioink formulation optimisation using R
# Part 4: Mixture regression analysis
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################

install.packages("readxl")           # needed for opening excel files
library(readxl)                      # Load the readxl package


# Import the mixture experimental design (see 03_Mixture_Design)
mixture <- read.csv("mixture_design.csv")

# Import viscosity dataset
# NOTE: This is a private dataset; add your own viscosities file when using this script.  
experimental <- read_excel("mixture_data_PRIVATE.xlsx")


# Verification: Check to see if the experimental formulations match the reconstructed mixture design
components <- c("HA", "ALG", "DEX", "DMEM")                        # create 'components' from the vectors 'HA', 'ALG', 'DEX', and 'DMEM'

print(all(mixture[, components] == experimental[, components]))    # mixture[,components] selects all rows from 'mixture', and only the columns in 'mixture' that are the same as in 'components'
                                                                   # the above is compared to the same data in 'experimental' (uploaded private file; use your own data here; 
# Expected output: TRUE

# Add the experimental viscosity measurements (Pa.s)
# to the reconstructed mixture design

mixture$Viscosity <- experimental$Viscosity

print(mixture)
