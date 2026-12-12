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
tolerance <- 0.10                                   # Define 'tolerance' (here being 10%)

# Specification Limits: within +/- 10% of the target viscosity
LSL <- target * (1 - tolerance)                     # Define lower specification limit (Pa.s) (to be used in "Desirability of the optimised formulation")
USL <- target * (1 + tolerance)                     # Define upper specification limit (Pa.s) (to be used in "Desirability of the optimised formulation")

# Concentration Limits: defined by the user in the beginning of the experiment
llimit <- c(HA = 0.5, ALG = 0.5, DEX = 0.5)          # Define lower concentration limits (% w/v) (to be used in "Constrained Optimisation")
ulimit <- c(HA = 2.0, ALG = 5.0, DEX = 2.0)          # Define upper concentration limits (% w/v) (to be used in "Constrained Optimisation")



#----------------------------------------------------
# Define objective function to be used in the Optimiser
# Mathematical Objective: to minimise f(x) = (ή - η_target)^2, where ή is the viscosity predicted from the Scheffe Model
# Squaring the difference ensures that deviations above and below the target are penalised equally.
#----------------------------------------------------
objective <- function(x) {                        # create 'objective' as a function of x, whereby....
   
  formulation <- data.frame(                      #...'formulation' is used, a single-row data frame containing the three component concentrations (and the corresponding DMEM concentration, calculated by difference).
    HA   = x[1],                                  # 'objective' will include 3 variables, x[1] for HA, x[2] for ALG, and x[3] for DEX 
    ALG  = x[2],
    DEX  = x[3],
    DMEM = 100 - sum(x)                          
  )

  prediction <- predict(ScheffeModel, formulation)  # 'prediction' is produced from the 'predict()' function, which uses an already fitted statistical model to predict the dependent variable for a given set of predictor values.
                                                    # In this case, 'ScheffeModel' is the fitted statistical model, and 'formulation' is the set of predictor values. 
  return((prediction - target)^2)                   # The output will be the (predicted viscosity - target viscosity)^2; the objective is to minimise this value in the Optimiser.
}




#---------------------------------------------------
# Constrained Optimisation
# --------------------------------------------------

result <- optim(                                # 'result' comes from using `optim()` for optimisation; 
  par = c(1.25, 2.75, 1.25),                    # 'par' is a vector of the initial values of HA, ALG and DEX respectively, from which the optimiser begins its search.
  fn = objective,                               # the function ('fn') to be optimised (minimised) is the 'objective' function created above
  method = "L-BFGS-B",                          # the method to be applied for optimisation; here it is L-BFGS-B*; use whichever method you think works best for your dataset (as long as it supports concentration bounds).
  lower = llimit,                               # the lower limit will be our previously defined 'llimit' vector (in % w/v)
  upper = ulimit                                # the upper limit will be our previously defined 'ulimit' vector (in % w/v)        
)                                               # *NOTE: L-BFGS-B (Limited-memory Broyden–Fletcher–Goldfarb–Shanno with bounds), is a gradient-based optimisation algorithm that accommodates lower and upper constraints on the variables.

cat("\nNumerical optimisation results:\n")      # print text, followed by the output below
print(result)                                   # display 'result' (a list containing named components; needs 'print' to display)

# NOTE: The 'optim()' function returns an object containing several named components, one of which is 'convergence', which we will use to see if there are any convergence problems 

if (result$convergence != 0) {                # if 'convergence' from 'results' is not 0...
  warning(result$message)                     # ....displays the warning message stored in result$message....
}
stopifnot(                                    # ..and verify that the returned solution satisfies our requirements; so, halt the programme if any of the following DO NOT apply: 
  all(result$par >= llimit),                  #  All concentrations ('results$par') must be greater than or equal to their respective lower limits ('llimit')
  all(result$par <= ulimit),                  #  All concentrations ('results$par') must be lesser than or equal to their respective upper limits ('llimit') (so 'result$par' need to be in between lower and upper limits)
  sqrt(result$value) <= 1e-3                  #  The absolute difference between the predicted and target viscosities is no greater than 0.001 Pa·s. This is a single numerical value.
)                                             # REMEMBER: value is (prediction - target)^2, so the sqrt of this is the absolute value of the difference (prediction - target)  


#--------------------------------------------
# Optimised Formulation
#--------------------------------------------

OptimalFormulation <- data.frame(              # Extract the optimised formulation into the dataframe 'OptimalFormulation', using:
  HA   = result$par[1],                        # 'par' from 'result'; specifically, the 1st 'par' value will go to the HA column of 'OptimalFormulation',
  ALG  = result$par[2],                        # the second 'par' value to column ALG, the third 'par' value to the DEX column, 
  DEX  = result$par[3],            
  DMEM = 100 - sum(result$par)                # and the difference between 100 and the sum of all the 'par' values will go to the DMEM column of 'OptimalFormulation'
)

cat("\nOptimal formulation (% w/v):\n")       # print this descriptive text, which is followed by the relevant dataframe (see below)
print(OptimalFormulation)                     # display the dataframe 'OptimalFormulation', which is the optimised formulation for the target viscosity we want to achieve (you need 'print' for a dataframe)


#-----------------------------------------------------------
# Predicted viscosity of the optimised formulation
#-----------------------------------------------------------

OptimalViscosity <- predict(ScheffeModel, OptimalFormulation)     # as done above, we apply 'predict()', this time using 'ScheffeModel' for the fitted statistical model, and 'OptimalFormulation' as the set of predictor values. 

cat("Predicted optimal viscosity:", OptimalViscosity, "Pa.s\n")   # displays 'OptimalViscosity' which is the viscosity of the optimised formulation (and should be close or equal to the target viscosity)
cat("Target viscosity:", target, "Pa.s\n")                        # displays the target viscosity


#-----------------------------------------------------------
# Desirability of the optimised formulation
# Desirability quantifies how closely the predicted response satisfies our optimisation objective, on a dimensionless scale from 0 to 1. 
# Desirability is zero at or beyond the specification limits, and is
# 1 when the predicted response is the same as the target value (100% agreement)
#-----------------------------------------------------------


   
if (OptimalViscosity <= LSL || OptimalViscosity >= USL){         # || represents logical OR; so if 'OptimalViscosity' lesser or equal to Lower Specification Limit (LSL) OR greater or equal to Upper Specification Limit (USL)
  desirability <- 0                                              # then 'desirability' is set to zero
  } else if (OptimalViscosity <= target) {                       # Otherwise, if 'OptimalViscosity' is lesser or equal to 'target' (target viscosity), 
  desirability <- (OptimalViscosity - LSL) / (target - LSL)      # 'desirability' is set as ('OptimalViscosity' - lower spec. limit) / (target viscosity - lower spec. limit)
  } else {                                                       # for any remaining possibilities....
  desirability <- (USL - OptimalViscosity) / (USL - target)      # 'desirability' is set as (upper spec. limit - 'OptimalViscosity') / (upper spec. limit - target viscosity)
 }

cat("Lower specification limit:", LSL, "Pa.s\n")                # Print the results
cat("Upper specification limit:", USL, "Pa.s\n")
cat("Desirability:", desirability, "\n")


