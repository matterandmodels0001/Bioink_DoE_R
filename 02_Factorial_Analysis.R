##################################################
# Bioink formulation optimisation using R
# Part 2: Full factorial analysis
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################

# Import the experimental design

design <- read.csv("factorial_design.csv") #open `factorial_design.csv' as a dataframe named `design'
