##################################################
# Bioink formulation optimisation using R
# Part 3: Extreme vertices mixture DoE
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################

# Define lower, centre and upper concentration levels

HA_levels  <- c(0.5, 1.25, 2.0)  # Hyaluronic acid lower-centre-upper limits
ALG_levels <- c(0.5, 2.75, 5.0)  # Alginate lower-centre-upper limits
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
# - 6 face center points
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

# Generate the eight additional interior formulations
# From the above 3 vectors (each containing 2 elements) we will obtain the 8 additional interior formulations for our 'mixture' data:

interior <- expand.grid(           # creating 'interior' dataframe from `expand.grid`, which generates every possible combination of the three included vectors 
  HA  = HA_interior,               # NOTE: 2 elements in each of the 3 vectors will give 2^3 = 8 combinations
  ALG = ALG_interior,              # HA, ALG, DEX: column names of the resulting 'interior' dataframe
  DEX = DEX_interior
)

# Add 'interior' elements to 'mixture' dataframe
# We will append to the initial 'mixture' data the newly-calculated `interior` points

mixture <- rbind(mixture, interior)   # row bind (rbind): the data from `interior` will be added as extra rows to the dataframe `mixture`;
                                      # NOTE: the same column names were used in `mixture` and `interior`, to allow for the rbind to proceed. 

print(mixture)                        # displays the dataframe 'mixture'
print(nrow(mixture))                  # prints the number of rows in 'mixture' (should now be 35)
                                      # NOTE: each row represents a formulation 




# INTRODUCE DMEM AS THE 4th COMPONENT
# Since the total composition must equal 100%, the DMEM content is easily calculated as: DMEM = 100 - (HA + ALG + DEX)

mixture$DMEM <- 100 - rowSums(mixture) # `mixture$DMEM` selects the DMEM column of the dataframe 'mixture'; as it doesn't exist, the command creates the column at the end of the dataframe
                                       # `100 - rowSums(mixture)' is the data in the column DMEM, and for each row it is equal to 100 - the sum of all numerical elements in that row
print(mixture)                         # displays `mixture`, which should now include the DMEM percentage in each formunation / combination



# Reproduce the published experimental running order
# the rows in `mixture` are re-arranged in the following sequence, to match that of the experimental data in the paper

run_order <- c(                         # create a vector called `run_order` with the 35 elements seen here.
  19, 21, 24, 13, 32, 22, 34,
  15, 18, 12, 8, 28, 20, 35,
  23, 30, 2, 7, 1, 9, 17,
  26, 25, 11, 29, 16, 14, 31,
  3, 4, 27, 6, 33, 5, 10
)

mixture <- mixture[run_order, ]        #`mixture[run_order, ]` # rearranges the rows of 'mixture' according to the sequence specified in 'run_order', retaining all columns.

rownames(mixture) <- NULL              # Resets the row names to sequential numbering (1-35).



# Assign sample numbers

mixture <- cbind(                      # we will column bind (cbind) the column 'SampleNo' to the front of 'mixture',                
  SampleNo = seq_len(nrow(mixture)),   # 'SampleNo' will contain sequential numbers, starting from 1 up to the amount equal to the number of rows (nrow) of `mixture'
  mixture                              # In other words, `SampleNo` will contain the numbers 1 - 35 in order
)

print(mixture)                         # displays updated `mixture` dataframe


# VERIFICATION
# Before continuing, verify all 35 formulations/compositions with the additional DMEM are equal to 100%

percentagetotal <- rowSums(mixture[, c("HA", "ALG", "DEX", "DMEM")])  #'percentagetotal' is a new vector, and it is the result of the sum of each row in 'mixture'.
                                                                      # NOTE that we selected (using the column names) which columns are to be added up; e.g., the column
                                                                      # `SampleNo` is not included.  
print(percentagetotal)                                                # display `total`; it should only include 100 for all 35 formulations
print(all(percentagetotal == 100))                                    # `all()` checks to see if the statement in the brackets is TRUE or FALSE. Here we are checking to see
                                                                      # how all the elements of `total` compare to 100. If all are equal to 100, `all()` will return "TRUE".




# Export the 'mixture' experimental design as 'mixture_design.csv', without including the row names. 

write.csv(
  mixture,
  "mixture_design.csv",
  row.names = FALSE
)
