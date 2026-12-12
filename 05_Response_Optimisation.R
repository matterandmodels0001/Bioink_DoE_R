##################################################
# Bioink formulation optimisation using R
# Part 5: Response optimisation
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################
# The objective is to use our fitted quadratic Scheffé model to identify a bioink formulation that achieves a predicted viscosity of 3.275 Pa·s.

ScheffeModel <- readRDS("ScheffeModel_PRIVATE.rds") # Import the fitted Scheffe regression model (see 04_Mixture_Analysis)

target <- 3.275                                     # Define target viscosity (Pa.s); this is η_target
tolerance <- 0.10                                   # Define 'tolerance'

LSL <- target * (1 - tolerance)                     # Define lower specification limit (Pa.s)
USL <- target * (1 + tolerance)                     # Define upper specification limit (Pa.s)

lower <- c(HA = 0.5, ALG = 0.5, DEX = 0.5)          # Define lower concentration limits (% w/v)
upper <- c(HA = 2.0, ALG = 5.0, DEX = 2.0)          # Define upper concentration limits (% w/v)



#----------------------------------------------------
# Define objective function to be used in the Optimise
# Mathematical Objective: to minimise f(x) = (ή - η_target)^2, where ή is the viscosity predicted from the Scheffe Model
# Squaring the difference ensures that deviations above and below the target are penalised equally.
#----------------------------------------------------
objective <- function(x) {                        # create 'objective' as a function of x, whereby....
   
  formulation <- data.frame(                      #...'formulation' is used, a single-row data frame containing the three componeny concentrations (and the corresponding DMEM concentration, calculated by difference).
    HA   = x[1],                                  # 'objective' will include 3 variables, x[1] for HA, x[2] for ALG, and x[3] for DEX 
    ALG  = x[2],
    DEX  = x[3],
    DMEM = 100 - sum(x)                          
  )

  prediction <- predict(ScheffeModel, formulation)  # 'prediction' is produded from the 'predict()' function, which uses an already fitted statistical model to predict the dependent variable for a given set of predictor values.
                                                    # In this case, 'ScheffeModel' is used for the statistical data, and 'formulation' is the set of predictor values. 
  return((prediction - target)^2)                   # The output will be the (predicted viscosity - target viscosity)^2; the objective is to minimise this value in the Optimiser.
}
