##################################################
# Bioink formulation optimisation using R
# Part 6: Process capability analysis
#
# Based on Upton, Mylona and Zimbitas (2025)
# DOI: 10.1007/s10853-025-11076-1
##################################################
# Minor differences between the calculated indices and the
# original Minitab results may arise from rounding of the
# published input parameters.
##################################################

# Input parameters: published values from Table 3 of Upton, Mylona and Zimbitas (2025)

target <- 3.275                   # target viscosity Pa.s
LSL <- 2.947                      # lower specification limit (10%) Pa.s
USL <- 3.602                      # upper specification limit (10%) Pa.s

MeanViscosity <- 3.249            # mean viscosity Pa.s 
SDoverall <- 0.059                # Overall standard deviation (accounting for within-batch and between batch variability) - for use in Pp and Ppk calculations
SDwithin <- 0.061                 # Within batch standard deviation - for use in Cp and Cpk calculations

N <- 100                          # Total no. of experimental viscosity measurements


#---------------------------------------------------
# Overall process performance indices
#---------------------------------------------------

Pp  <- (USL - LSL) / (6 * SDoverall)                     # Overall process performance index
PPL <- (MeanViscosity - LSL) / (3 * SDoverall)           # Lower performance index
PPU <- (USL - MeanViscosity) / (3 * SDoverall)           # Upper performance index
Ppk <- min(PPL, PPU)                                     # Overall process performance index accounting for centring

cat("\nOverall process performance:\n")                  # Print results
cat("Pp:", Pp, "\n")
cat("PPL:", PPL, "\n")
cat("PPU:", PPU, "\n")
cat("Ppk:", Ppk, "\n")


#---------------------------------------------------
# Within-batch process capability indices
#---------------------------------------------------

Cp  <- (USL - LSL) / (6 * SDwithin)                     # Potential capability index
CPL <- (MeanViscosity - LSL) / (3 * SDwithin)           # Lower capability index
CPU <- (USL - MeanViscosity) / (3 * SDwithin)           # Upper capability index
Cpk <- min(CPL, CPU)                                    # Capability index accounting for centring

cat("\nWithin-batch process capability:\n")             # Print results
cat("Cp:", Cp, "\n")
cat("CPL:", CPL, "\n")
cat("CPU:", CPU, "\n")
cat("Cpk:", Cpk, "\n")


#---------------------------------------------------
# Process capability index centred on the target
# NOTE: This calculation assumes that SDoverall is the conventional sample standard deviation.
# Cpm is calculated by dividing the minimum distance between the target viscosity and either specification limit by three times the root mean squared deviation from the target.
#---------------------------------------------------

Cpm <- min(target - LSL, USL - target) /                # Cpm is the minimun between (target viscocity - LSL) and [USL - [target viscosity / ((3*√(N-1)/N)* (SDoverall^2 + (mean viscosity - target viscosity)^2))]].      
       (3 * sqrt(((N - 1) / N) * SDoverall^2 +
       (MeanViscosity - target)^2))
cat("\nProcess capability centred on the target:\n")    # Print result
cat("Cpm:", Cpm, "\n")

