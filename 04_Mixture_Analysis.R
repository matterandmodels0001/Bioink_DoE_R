##################################################
# Bioink formulation optimisation using R
# Part 4: Mixture regression analysis
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################

#install.packages("readxl")           # needed for opening excel files; run once if not already installed
library(readxl)                      # Load the readxl package


# Import the mixture experimental design (see 03_Mixture_Design)
mixture <- read.csv("mixture_design.csv")

# Import viscosity dataset
# NOTE: This is a private dataset; add your own viscosities file when using this script.  
# NOTE: to use your own file, it would need to have 6 columns: SampleNo, HA, ALG, DEX, DMEM, Viscosity,
#       and 36 rows: row 1 contains column headings, and the remaining 35 rows are data entries for each respective column
#       This file should have the same data as, e.g., 'mixture', but with the additional 'Viscosity' column data added. Note that viscosities in this file are in Pa.s

experimental <- read_excel("mixture_data_PRIVATE.xlsx")


# Verification: Check to see if the experimental formulations match the reconstructed mixture design
#NOTE: to use your own file here, you would need for it to have 
components <- c("HA", "ALG", "DEX", "DMEM")                        # Create a character vector containing the four column names  "HA", "ALG", "DEX", and "DMEM" (use " " for text)

print(all(mixture[, components] == experimental[, components]))    # mixture[,components] selects all rows from 'mixture', and only the columns in 'mixture' that are the same as in 'components'
                                                                   # the above is compared to the same data in 'experimental' (data from the uploaded private file; use your own file here)
                                                                   # Expected output from print: TRUE
          # NOTE: The function all() checks whether all 140 elements of the resulting logical matrix are TRUE. If even one element is FALSE, the function returns FALSE (assuming no missing values).


stopifnot(                                                         #'stopifnot' will halt the process if even one of the 4 subsequent conditions do not apply:
  nrow(mixture) == nrow(experimental),                             # compares the number of rows of 'mixture' and 'experimental' that refer to the data in 'components' to see if they are the same (TRUE)
  all(mixture[, components] == experimental[, components]),        # compares all the data of the rows in 'mixture' and 'experimenta' that refer to the data in 'components' (if same, TRUE)
  is.numeric(experimental$Viscosity),                              # 'is.numerical' checks to see if the data in the 'Viscosity' column of 'experimental' is numerical (and not text) (if this applies, TRUE)
  all(is.finite(experimental$Viscosity))                           # checks all the data of 'Viscosity' in 'experimental' is finite (e.g., not NaN or Inf) (if this applies, TRUE)
)
#NOTE: if either of the 4 conditions in 'stopifnot()' are FALSE, the programme will halt so as to not proceed with incorrect values. 


# Add the experimental viscosity measurements (Pa.s) to the reconstructed mixture design
mixture$Viscosity <- experimental$Viscosity   # '$' accesses a named column; assignment creates or replaces that column; here the column in question is 'Viscosity' from 'experimental'
print(mixture)                                # done to see if column 'Viscosity' is, indeed, now in 'mixture'



#----------------------------------------------------
# Fit the quadratic Scheffe mixture regression model
# The quadratic Scheffé mixture model is a regression model specifically designed for experiments in which the independent variables are components of a mixture 
# and their proportions must sum to a constant (in this case, HA + ALG + DEX + DMEM = 100). With this in mind, the model establishes a mathematical relationship 
# between the composition of the bioink and its viscosity.
#----------------------------------------------------

ScheffeModel <- lm(                            # 'lm()' - fitted linear regression model using least squares
  Viscosity ~ 0                                # 'Viscosity~' defines 'Viscosity' as the dependent variable; everything to the right of '~' are predictor terms; '0' excludes the intercept from the regression equation. This is necessary because the four component concentrations always sum to 100%.
  + (HA + ALG + DEX + DMEM)^2,                 # '+' adds more terms; in this case we have our four components '^2': this includes all individual component terms and all possible two-component interaction terms, giving 10 regression coefficients representing four individual component terms and six pairwise interactions; it is NOT to the power of 2!
  data = mixture                               # 'data = mixture' specifies the data frame from which the concentration and viscosity values are obtained
)                                              
 
print(coef(ScheffeModel))                      # 'coef()' selects the 10 regression coefficients calculated from all the interactions of the 4 components, and 'print' displays these coefficients.  
p <- length(coef(ScheffeModel))                # 'length' will give us the number of elements in the vector 'coef(ScheffeModel)'; e.g., the number of regression coefficients. 'p' is equal to this number - we will need this for later
print(summary(ScheffeModel))                   # Use 'summary' to display all statistical data of the fitted model

# NOTE: for regression models, '~ 0 +' will exclude the intercept and include everything after the '+'
#                              '~ 1 +' will include the intercept and everything after the '+'
# Either 1 or 0 are needed if no extra data is added with '+'

#-------------------------------------------------------------
# Calculation of centred coefficient of determination,  R²
# NOTE: As explicitly excluded the intercept from the Scheff Model, we have obtained an uncentred R² by default. 
# As such, we will now calculate the conventional, centred R² separately (e.g., to compare with results from Minitab)
# R² = 1 - (SSres / SStot), with SSres: residual sum of squares, and SStot: total sum of squares
#-------------------------------------------------------------
SSres <- sum(residuals(ScheffeModel)^2)                          # takes residuals from 'ScheffeModel'; NOTE: '^2' here actually performs mathematical squaring on each residual! 'sum' adds the results to give 'SSres'
SStot <- sum((mixture$Viscosity - mean(mixture$Viscosity))^2)    # takes the mean of the column 'Viscosity' in 'mixture' and subtracts it from each value of the same column, and then squares the results for each row and sums them up to give 'SStot'

R2 <- 1 - (SSres / SStot)                                        # calculates centred R² using the previously calculated values
print(R2 * 100)                                                  # displays the centred R² as a percentage


#----------------------------------------------------------------
# Calculation of adjusted coefficient of determination, adjusted R²
# The adjusted R² accounts for the number of regression coefficients relative to the number of experimental observations. 
# It penalises the inclusion of terms that do not sufficiently improve the model fit.
# Basically: 
# - R² tells us how well does the model describes the experimental data
# - Adjusted R² tells us if the improvement in fit justifies the number of coefficients being estimated
# adjusted R² = 1 - (1 - R²)(n-1)/(n-p) where n: No of experimental observations (35 in this case), and p: total number of fitted regression coefficients (10 in this case; calculated above in the ScheffeModel)
#----------------------------------------------------------------

n <- nrow(mixture)                                             # calculates the number of rows in mixture (excluding column headers); it thus gives us the number of experimental observations
R2adjusted <- 1 - (1 - R2) * (n - 1) / (n - p)                 # calculates adjusted R² from the standard equation; note that 'p' was calculated above in the ScheffeModel calculations
print(R2adjusted * 100)                                        # displays adjusted R² as a percentage



#----------------------------------------------------------------
# Calculation of predicted coefficient of determination, predicted R²
# The predicted R² tells us how well the model can predict unseen observations, e.g., how well will it predict a result. This is especially important in our case, where we
# will need to predict the viscosity of a formulation not yet prepared (see 05_Response_Optimisation). 
# NOTE: A large difference between adjusted R² and predicted R² would, therefore, raise concerns about the reliability of our model for formulation optimisation.
# predicted R² = 1 - (PRESS/SStot) where PRESS: Prediction Residual Error Sum of Squares, and SStot: total sum of squares
#----------------------------------------------------------------

PRESS <- sum(
  (residuals(ScheffeModel) /               # 'residuals(ScheffeModel)' is the Residual vector stored within the ScheffeModel object
  (1 - hatvalues(ScheffeModel)))^2         # 'hatvalues()' returns the leverage of each experimental observation. Leverage measures how strongly an observation's predictor values influence its own fitted response.
)                                          # Once again, '^2' here is mathematical squaring. We have [residuals / (1 - hatvalues)]^2, all of which are added together to give 'PRESS'

R2predicted <- 1 - (PRESS / SStot)         # predicted R² is calculated from PRESS and SStot
print(R2predicted * 100)                   # predicted R² is displayed as a percentage



#----------------------------------------------------------------
# ANOVA - Analysis of Variance
# Performed to determine whether the fitted quadratic Scheffé model explains a statistically significant proportion of the variation in viscosity

# Explanation:  
# - 'NullModel': will be created as it predicts viscosity using only the mean experimental viscosity.
# - 'ScheffeModel': predicts viscosity using the mixture composition and component interactions.
# If the p-value in the resulting comparison is below 0.05, the Scheffé model provides a statistically significant improvement over the mean-only model.
# We are, essentially, testing whether incorporating the mixture composition into our regression model significantly improves our ability to explain the observed viscosity variation.

#----------------------------------------------------------------
# Fit a reference model containing only the mean viscosity
NullModel <- lm(Viscosity ~ 1, data = mixture)  # 'Nullmodel': result of linear regression fit of least squares performed on 'Viscosity' (data taken from 'mixture'); 
                                                # NOTE: this is an intercept-only fit ('~1') 

# Compare the two regression models
print(anova(NullModel, ScheffeModel))          # displays comparison of the residual sum of squares (via use of 'anova') for the models 'NullModel' and 'ScheffeModel'


# NOTE: Predicted viscosities and residual data already exist within ScheffeModel, but as named vectors rather than rows or columns of a data frame. We will extract them to use them. 
PredictedViscosity <- fitted(ScheffeModel)   # Extracts the predicted viscosity values of the 'ScheffeModel' using 'fitted'
Residuals <- residuals(ScheffeModel)         # Extracts the differences between the measured and predicted viscosities (residuals) of the 'ScheffeModel' using 'residuals'



#-------------------------------------------------------------------
# Visual Representation: Plot residuals against predicted viscosities
#-------------------------------------------------------------------
plot(
  PredictedViscosity,                               # plot  'PredictedViscosity' (x-axis) vs 'Residuals' (y-axis)
  Residuals,
  xlab = "Predicted viscosity (Pa.s)",              # put labels on the x and y axes
  ylab = "Residuals (Pa.s)",
  main = "Residuals vs Predicted Viscosity"         # and place a title on your plot
)

abline(h = 0, col = "red", lty = 2)                 # `abline()` adds a straight line to an existing plot:
                                                    #  h = 0: horizontal line at zero.
                                                    #  col = "red": red line.
                                                    # lty = 2: line type; 2 is dashed line.


# Assess the normality of the residuals
qqnorm(
  Residuals,                                 # uses quantiles data in 'Residuals' to compare with theoretical quantiles of a standard normal distribution
  main = "Normal Q-Q Plot of Residuals",     # title of plot
  xlab = "Theoretical Quantiles",            # x-axis label
  ylab = "Residual Quantiles (Pa.s)"         # y-axis label
)

qqline(Residuals, col = "red", lty = 2)     # adds a reference line passing through the first and third quartiles of the plotted data




#-----------------------------------------------------
# Save the fitted Scheffe regression model
#-----------------------------------------------------

saveRDS(                                       #use 'saveRDS()' to save an entire R object to a file, preserving its internal structure
  ScheffeModel,                                # we are saving 'ScheffeModel' as "ScheffeModel_PRIVATE.rds"
  file = "ScheffeModel_PRIVATE.rds"
)



