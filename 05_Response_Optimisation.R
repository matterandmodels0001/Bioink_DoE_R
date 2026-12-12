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

print(result)

# NOTE: The 'optim()' function returns an object containing several named components, one of which is 'convergence': 
stopifnot(result$convergence == 0)  # if 'convergence' from 'result' is not 0, then the program halts; this basically verifies successful convergence







