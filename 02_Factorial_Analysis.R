##################################################
# Bioink formulation optimisation using R
# Part 2: Full factorial analysis
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################

# Import the experimental design

design <- read.csv("factorial_design.csv") #open `factorial_design.csv' as a dataframe named `design'

# Introduce experimental viscosity values (Pa.s) - see relevant paper (DOI: 10.1007/s10853-025-11076-1)

design$Viscosity <- c(         # design$Viscosity allows acess to the column `Viscosity`; as it previously didn't exist, it is now created,
  7.411,                       # and the elements of the provided vector are assigned to this newly-created column. 
  6.419,
  4.475,
  3.065,
  0.268,
  0.200,
  3.589,
  4.875,
  3.108
)




# Convert concentrations into coded factor levels.
# Here we are replacing the actual numerical values of the factor levels with dimensionless, standardised values:
#- −1 represents the lower concentration,
#- 0 represents the centre concentration,
#- +1 represents the upper concentration.

design$A <- (design$HA - 1.25) / 0.75      #creating column `A` in `design`; it's elements will be: (column HA  of `design` - 1.25 (centrepoint)) / 0.75 (half the difference between limits); coded level -1 (actual lower limit)
design$B <- (design$ALG - 2.75) / 2.25     #creating column `B` in `design`; it's elements will be: (column ALG of `design` - 2.75) / 2.25; coded level 0  (actual centre)
design$C <- (design$DEX - 1.25) / 0.75     #creating column `C` in `design`; it's elements will be: (column DEX of `design` - 1.25) / 0.75; coded level +1 (actual upper limit)

# HA and ALG have different concentration ranges (1.5% and 4.5%, respectively).
# Coding is, essentially, a linear rescaling of the independent variables (not a modification of the experimental data):
# It puts all three factors on the same numerical scale, allowing for direct comparison of their effects across their respective experimental ranges. 

print(design) 




# Extract the factorial points (should be 8)

factorial <- design[design$A != 0, ] #creates 'factorial', comprising of elements from the rows of column A in `design` that are NOT equal to zero; we should get 8 rows






# Fit the full factorial regression model
# - lm(): linear model; it estimates the linear regression coefficients using least squares.
# - ~ : separates the dependent variable (Viscosity) from the independent variables (HA, ALG, DEX; here we are using their coded equivalents A, B, and C).
# - 'A * B * C':  instructs R to include all main effects and interaction terms; it's basically A + B + C + A:B + A:C + B:C + A:B:C, whereby : indicates an interaction.
# - 'data = factorial' : specifies the data frame from which the variables are obtained.
# - 'coef(model)' :  extracts the calculated regression coefficients from 'model'. 

model <- lm(                            # create `model` from application of lm (linear model) 
  Viscosity ~ A * B * C,                # using `Viscosity` as the dependent variable and all main effects between the three A,B,C independent (coded) variables
  data = factorial                      # with data for the above obtained from within 'factorial'.
)

#print(model)                           # displays the model formula and the calculated regression coefficients.
print(coef(model))                      # displays only the numerical regression coefficients, with their corresponding names.






# Calculate factorial effects
# NOTE: In a two-level factorial design using coded levels of −1 and +1, the factorial effect is twice the corresponding regression coefficient: Ei = 2βi
# This is because the difference between the upper and lower coded levels is:  (+1) - (-1) = 2.

effects <- 2 * coef(model)[-1]          #`coef(model)` extracts all eight regression coefficients; [-1] excludes the first element of the vector (intercept β0) 
                                        # the exracted vector has all its elements multiplied by two, and this new vector is named `effects`.
print(effects)

# NOTE: The intercept is excluded because it represents the mean response across the eight factorial points, rather than the effect of a factor or interaction.
# NOTE: These are the effects we will subsequently use to construct the Pareto chart.




# Pareto Chart of factorial effects: 
# Calculate absolute factorial effects and sort in descending order
# - `abs(effects)` calculates the absolute value of each factorial effect. We are only interested in the magnitude (not the direction (increase/decrease)) of the viscosity value
# - 'sort()' sorts the elements of the vector.
# - 'decreasing = TRUE' sorts from largest to smallest.

ranked_effects <- sort(abs(effects), decreasing = TRUE) #new vector 'ranked_effects' derived from the absolute values of vector `effects`, sorted in order of highest to lowest value



# Generation of Pareto chart

barplot(                                           # create a bar plot,
  ranked_effects,                                  # with data from `ranked_effects`; use `rev(ranked_effects)` to reverse the order of the vector, if you prefer. 
  horiz = TRUE,                                    # include horizontal bars
  las = 1,                                         # display labels of axes (las) horizontally (1)
  col = "steelblue",                               # defines the bar colour
  main = "Pareto Chart of Factorial Effects",      # defines chart title
  xlab = "Absolute Effect (Pa.s)"                  # defines the x axis label
)
# NOTE: the above is a Pareto chart of absolute effects, not standardised effects as seen in Figure 2 of relevant paper. 
