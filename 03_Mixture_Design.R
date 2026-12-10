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
#NOTE: 3 levels for three factors: N = 3^3 = 27 data points created from expand grid.
# These include:
# - 8 vertices (corner points)
# - 12 edge midpoints
# - 6 face points
# - 1 overall centre point
print(mixture)                   # displays the 'mixture' dataframe

#NOTE: the original 'mixture' data used in the paper included 35 formulations (see Supplementary Info of DOI: 10.1007/s10853-025-11076-1)
# As such, we will generate 8 additional points to match the formulation numbers of the paper. 
# These points lie halfway between each vertex and the overall centre point. 
# For each factor, we calculate 2 intermediate concentrations: 

# Calculate intermediate concentration levels

HA_interior <- c(              #the vector HA_interior will contain the two following elements:
  mean(HA_levels[1:2]),        # calculates the mean of the 1st to 2nd elements of the vector HA_levels
  mean(HA_levels[2:3])         # calculates the mean of the 2nd to 3rd elements of the vector HA_levels
)
# Likewise for ALG_interior and DEX_interior: 
ALG_interior <- c(
  mean(ALG_levels[1:2]),
  mean(ALG_levels[2:3])
)

DEX_interior <- c(
  mean(DEX_levels[1:2]),
  mean(DEX_levels[2:3])
)

# Generate the eight additional interior points
# From the above 3 vectors (each containing 2 elements) we will obtain the 8 additional interior points for our 'mixure' data:

interior <- expand.grid(           # creating 'interior' from `expand.grid`, which generates every possible combination of the three included vectors 
  HA  = HA_interior,               # 
  ALG = ALG_interior,
  DEX = DEX_interior
)



