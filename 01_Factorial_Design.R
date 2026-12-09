
##################################################
# Bioink formulation optimisation using R
# Part 1: Full factorial design of experiments
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################

# Define the lower and upper concentration limits for the three factors
# All concentrations are expressed as % w/v

HA_limits  <- c(0.5, 2.0)      # Hyaluronic acid lower-upper limits
ALG_limits <- c(0.5, 5.0)      # Alginate lower-upper limits
DEX_limits <- c(0.5, 2.0)      # Dextran lower-upper limits


# Generate the full factorial design (2^3; two levels, 3 factors)

design <- expand.grid(           # expand.grid generates every possible combination of the pre-defined three lower-upper limits vectors 
  HA  = HA_limits,               # HA, ALG, DEX: column names of the resulting `design' dataframe
  ALG = ALG_limits,
  DEX = DEX_limits
)


# Calculate the centre point

centrepoint <- data.frame(     # data.frame() creates a two-dimensional tabular data structure (consisting of rows and named columns), 
  HA  = mean(HA_limits),       # by finding the mean of the elements of each included vector separately. 
  ALG = mean(ALG_limits),      # Here the column names are HA, ALG, DEX for the resulting dataframe 'centrepoint'; 
  DEX = mean(DEX_limits)       # the data used is from the pre-defined three lower-upper limits vectors
)


# Add the centre point to the factorial design

design <- rbind(design, centrepoint)


# Reproduce the published experimental running order

run_order <- c(4, 8, 3, 2, 5, 1, 9, 7, 6)

design <- design[run_order, ]

rownames(design) <- NULL


# Assign sample numbers

design <- cbind(
  Sample = seq_len(nrow(design)),
  design
)


# Display the experimental design

print(design)


# Export the experimental design

write.csv(
  design,
  "factorial_design.csv",
  row.names = FALSE
)
