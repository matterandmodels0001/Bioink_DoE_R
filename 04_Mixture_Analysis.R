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
# NOTE: to use your own file, it would need to have 6 columns: SampleNo, HA, ALG, DEX, DMEM, Viscosity,
#       and 36 rows: column 1 - column headings; and the remaining 35 data entries for each respective column
#       This file should have the same data as, e.g., 'mixture', but with the additional 'Viscosity' column data added. Note that viscosities in this file are in Pa.s

experimental <- read_excel("mixture_data_PRIVATE.xlsx")


# Verification: Check to see if the experimental formulations match the reconstructed mixture design
#NOTE: to use your own file here, you would need for it to have 
components <- c("HA", "ALG", "DEX", "DMEM")                        # create 'components' from the vectors 'HA', 'ALG', 'DEX', and 'DMEM'

print(all(mixture[, components] == experimental[, components]))    # mixture[,components] selects all rows from 'mixture', and only the columns in 'mixture' that are the same as in 'components'
                                                                   # the above is compared to the same data in 'experimental' (data from the uploaded private file; use your own file here)
                                                                   # Expected output from print: TRUE
          # NOTE: The function all() checks whether all 140 elements of the resulting logical matrix are TRUE. If even one element is FALSE, the function returns FALSE (assuming no missing values).


# Add the experimental viscosity measurements (Pa.s) to the reconstructed mixture design
mixture$Viscosity <- experimental$Viscosity   # $ appends the column 'Viscosity' from 'experimental' in to 'mixture'
print(mixture)                                # done to see if column 'Viscosity' is, indeed, now in 'mixture'
