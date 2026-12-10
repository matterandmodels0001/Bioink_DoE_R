##################################################
# Bioink formulation optimisation using R
# Part 3: Extreme vertices mixture DoE
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################

# Define lower, centre and upper concentration levels

HA_levels  <- c(0.5, 1.25, 2.0)  # Hyaluronic acid lower-centre-upper limits
ALG_levels <- c(0.5, 2.75, 5.0)  # Alginate lower-entre-upper limits
DEX_levels <- c(0.5, 1.25, 2.0)  # Dextran 40 lower-centre-upper limits


# Generate the initial mixture design

mixture <- expand.grid(          # expand.grid generates every possible combination of the pre-defined three vectors 
  HA  = HA_levels,               # HA, ALG, DEX: column names of the resulting 'mixture' dataframe
  ALG = ALG_levels,
  DEX = DEX_levels
)

print(mixture)                   # displays the 'mixture' dataframe
