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

llimit <- c(HA = 0.5, ALG = 0.5, DEX = 0.5)          # Define lower concentration limits (% w/v)
ulimit <- c(HA = 2.0, ALG = 5.0, DEX = 2.0)          # Define upper concentration limits (% w/v)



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




#---------------------------------------------------
# Perform constrained Optimisation
# --------------------------------------------------

result <- optim(                                # 'result' comes from using `optim()` for optimisation; 
  par = c(1.25, 2.75, 1.25),                    # 'par' is a vector of the initial values of HA, ALG and DEX respectively, from which the optimiser begins its search.
  fn = objective,                               # the function ('fn') to be optimised (minimised) is the 'objective' function created above
  method = "L-BFGS-B",                          # the method to be applied for optimisation; here it is L-BFGS-B*; use whichever method you thinks works best for your dataset
  lower = llimit,                               # the lower limit will be our previously defined 'llimit' vector (in % w/v)
  upper = ulimit                                # the upper limit will be our previously defined 'ulimit' vector (in % w/v)        
)                                               # *NOTE: L-BFGS-B (Limited-memory Broyden–Fletcher–Goldfarb–Shanno with bounds), is a gradient-based optimisation algorithm that accommodates lower and upper constraints on the variables.

print(result)                                   # display the matrix 'results'

# NOTE: The 'optim()' function returns an object containing several named components, one of which is 'convergence', which we will use to see if there are any convergence problems 

if (result$convergence != 0) {                # if 'convergence' from 'results' is not 0...
  warning(result$message)                     # ....place a warning in 'message' of 'result'...
}
stopifnot(                                    # ..and verify that the returned solution satisfies our requirements; so, halt the programme if any of the following DO NOT apply: 
  all(result$par >= llimit),                   #  the values for 'result$par' are all higher than the corresponding values in 'lower'
  all(result$par <= ulimit),                   #  the values for 'result$par' are all lower than the corresponding values for 'upper' (so 'result$par' need to be in between lower and upper limits)
  sqrt(result$value) <= 1e-3                  #  and the square root (sqrt) of 'results$value' are all below 1e-3
)


#--------------------------------------------
# Optimised Formulation
#--------------------------------------------

OptimalFormulation <- data.frame(              # Extract the optimised formulation into the dataframe 'OptimalFormulation', using:
  HA   = result$par[1],                        # 'par' from 'result'; specifically, the 1st 'par' value will go to the HA column of 'OptimalFormulation',
  ALG  = result$par[2],                        # the second 'par' value to column ALG, the third 'par' value to the DEX column, 
  DEX  = result$par[3],            
  DMEM = 100 - sum(result$par)                # and the difference between 100 and the sum of all the 'par' values will go to the DMEM column of 'OptimalFormulation'
)

cat("Optimal Formulation:", OptimalFormulation, "% w/v") # display the dataframe 'OptimalFormulation', which is the optimised formulation for the target viscosity we want to achieve


#-----------------------------------------------------------
# Calculate the predicted viscosity of the optimised formulation
#-----------------------------------------------------------

OptimalViscosity <- predict(ScheffeModel, OptimalFormulation) # as done above, we apply 'predict()', this time uing the Scheffe Model for the statistical data, and 'OptimalFormulation' as the set of predictor values. 

cat("Predicted optimal viscosity:", OptimalViscosity, "Pa.s\n")   # displays 'OptimalViscosity' which is the viscosity of the optimised formulation (and should be close or equal to the target viscosity)
cat("Target viscosity:", target, "Pa.s\n")      # displays the target viscosity





