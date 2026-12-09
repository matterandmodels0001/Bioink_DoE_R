##################################################
# Bioink formulation optimisation using R
# Part 3: Extreme vertices mixture DoE
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################

# Define lower, centre and upper concentration levels

HA_levels  <- c(0.5, 1.25, 2.0)
ALG_levels <- c(0.5, 2.75, 5.0)
DEX_levels <- c(0.5, 1.25, 2.0)

# Generate the initial mixture design

mixture <- expand.grid(
  HA  = HA_levels,
  ALG = ALG_levels,
  DEX = DEX_levels
)

print(mixture)
