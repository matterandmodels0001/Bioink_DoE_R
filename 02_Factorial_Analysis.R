##################################################
# Bioink formulation optimisation using R
# Part 2: Full factorial analysis
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################

# Import the experimental design

design <- read.csv("factorial_design.csv") #open `factorial_design.csv' as a dataframe named `design'

# Introduce experimental viscosity values (Pa.s) - see relevant paper (DOI: 10.1007/s10853-025-11076-1)

design$Viscosity <- c(         # design$Viscosity allows acess to the column `Viscosity`; as it previously didn't exist, it is now created,
  7.411,                       # and the elements of the provided vector are assigned to this newly-created column. 
  6.419,
  4.475,
  3.065,
  0.268,
  0.200,
  3.589,
  4.875,
  3.108
)
