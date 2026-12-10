##################################################
# Bioink formulation optimisation using R
# Part 4: Mixture regression analysis
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################

# Import the mixture experimental design

mixture <- read.csv("mixture_design.csv")  #imports `mixture_design.csv` created in 03_

print(mixture)
