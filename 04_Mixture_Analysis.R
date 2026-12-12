##################################################
# Bioink formulation optimisation using R
# Part 4: Mixture regression analysis
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################

install.packages("readxl")           #needed for opening excel files

# Load the readxl package
library(readxl)

# Import the mixture experimental design (see 03_
mixture <- read.csv("mixture_design.csv")

# Import the modified viscosity dataset
experimental <- read_excel("mixture_data_PRIVATE.xlsx")



# Import the mixture experimental design

mixture <- read.csv("mixture_design.csv")  #imports `mixture_design.csv` created in 03_Mixture_Design; Includes 35 formulations/combinations of DMEM, HA, ALG, and DEX. 

print(mixture)         # displays the dataframe 'mixture'

