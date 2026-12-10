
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
DEX_limits <- c(0.5, 2.0)      # Dextran 40 lower-upper limits


# Generate the full factorial design (2^3; two levels, 3 factors)

design <- expand.grid(           # expand.grid generates every possible combination of the pre-defined three lower-upper limits vectors 
  HA  = HA_limits,               # HA, ALG, DEX: column names of the resulting `design' dataframe
  ALG = ALG_limits,
  DEX = DEX_limits
)


# Calculate the centre point

centrepoint <- data.frame(     # data.frame() creates a two-dimensional tabular data structure (consisting of rows and named columns), 
  HA  = mean(HA_limits),       # that consist of each mean of the elements of each of the included vectors. 
  ALG = mean(ALG_limits),      # Here the column names are HA, ALG, DEX for the resulting dataframe 'centrepoint'; we need the same column names as for `design` or else we can't bind the two
  DEX = mean(DEX_limits)       # the data used to create the means comes from the pre-defined three lower-upper limits vectors. A single row vector is produced.
)


# Add the centre point to the factorial design

design <- rbind(design, centrepoint) #row bind (rbind) combines data frames or matrices vertically by appending rows. We are appending `centrepoint` to `design`.
                                     # NOTE: the two dataframes need to have the same column names, or else rbind will not work. 

# Reproduce the published experimental running order

run_order <- c(4, 8, 3, 2, 5, 1, 9, 7, 6)   # create a vector called `run_order` with the experimental running order 

design <- design[run_order, ]              # the dataframe `design` is redefined with rows in the sequence stated in run_order, and columns remaining as is

rownames(design) <- NULL                   # the above comamd now gives row names in the sequence set by run_order; the command NULL here resets the row names to begin at 1 and increase sequentially


# Assign sample numbers
# nrow(dataframeA): returns the number of rows in `dataframeA`, e.g. X rows; In this case, `design` has 9 rows
# seq_len(X) generates a vector containing the integers 1 to X
# Sample = names the newly-created column vector as 'Sample'

design <- cbind(                       # column bind (cbind) combines data frames or matrices horizontally by appending columns.
  Sample = seq_len(nrow(design)),      # here, a new column, 'Sample' is created with the numbers 1  - 9, and to this column the data frame 'design' is attached
  design                               # giving us the new dataframe 'design'
)
# Basically, another column, labelled `Sample`, was added to the front of `design` with the numbers 1 - 9 in it. 
# NOTE: row names have also been re-arranged to be 1-9 (not a necessary step, but done nonetheless). These numbers are data labels, and not usable data,
# hence the need to create a new column containing the individual sample numbers.  




# Display the experimental design

print(design)


# Export the experimental design

write.csv(
  design,
  "factorial_design.csv",      # 'design' being exported as 'factorial_design.csv', with
  row.names = FALSE            # FALSE here meaning that the row data labels will not be exported. 
)
