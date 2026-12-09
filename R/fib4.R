# FIB-4 index (Sterling et al., Hepatology 2006;43:1317-1325), section
# "Development of a Novel Model to Predict Fibrosis":
#   FIB-4 = age (yr) x AST (U/L) / (platelet count (10^9/L) x sqrt(ALT (U/L)))
# No intercept, centring or transformation. The paper's worked examples:
#   age 45, AST 110, platelets 99, ALT 100 -> 5;  age 35, AST 75, platelets 263, ALT 100 -> 1.0.
#
# Interpretation layers (both returned, labelled; neither is a probability):
#  * Original (HIV/HCV coinfection, Ishak 4-6 vs 0-3): < 1.45 and > 3.25 (abstract;
#    the same cutoffs are the AASLD 2025 guideline's "non-NAFLD" thresholds, Figure 1).
#  * Fatty liver disease (NAFLD/MASLD): AASLD 2025 blood-based NILDA guideline, Figure 1
#    (doi:10.1097/HEP.0000000000000845): < 1.3, 1.3-2.67, > 2.67. AASLD 2023 practice
#    guidance (doi:10.1097/HEP.0000000000000323): "In patients older than age 65, a FIB-4
#    cutoff of >2.0 should be used" and "FIB-4 has low accuracy in those under age 35".

.f4_range <- list(age = c(18, 110), ast = c(1, 20000), alt = c(1, 20000), platelets = c(1, 2000))

.f4_label <- c(age = "age, years", ast = "AST, U/L", alt = "ALT, U/L",
               platelets = "platelet count, 10^9/L")

.f4_number <- function(x, name) {
  if (is.list(x)) x <- unlist(x)
  if (length(x) != 1L) stop(name, " must be a single number.", call. = FALSE)
  if (is.character(x)) {
    v <- suppressWarnings(as.numeric(trimws(x)))
    if (is.na(v)) stop(name, " must be a number (use '.' as the decimal mark); got '", x, "'.",
                       call. = FALSE)
    x <- v
  }
  if (is.logical(x) || !is.numeric(x) || is.na(x) || !is.finite(x))
    stop(name, " must be a finite number.", call. = FALSE)
  r <- .f4_range[[name]]
  if (x < r[1] || x > r[2]) {
    hint <- switch(name,
                   platelets = paste(" Give platelets in 10^9/L (e.g. 250, not 250000 per",
                                     "microlitre)."),
                   age = " FIB-4 is defined for adults (18 years or older).",
                   "")
    stop(name, " (", .f4_label[[name]], ") must be between ", r[1], " and ", r[2], "; got ", x,
         ".", hint, call. = FALSE)
  }
  as.numeric(x)
}

.f4_band <- function(v, low, high, labels) {
  if (v < low) labels[1] else if (v > high) labels[3] else labels[2]
}

#' FIB-4 index
#'
#' The original FIB-4 index of Sterling et al. (Hepatology 2006), with two
#' labelled interpretations. FIB-4 is a diagnostic index for advanced liver
#' fibrosis, not a probability, and no probability is derived from it.
#'
#' @param age Age, years (18 or older).
#' @param ast Aspartate aminotransferase, U/L.
#' @param alt Alanine aminotransferase, U/L.
#' @param platelets Platelet count, 10^9/L.
#' @return A list with `fib4` (full precision), `fib4_2dp`, the original
#'   HIV/HCV interpretation, the AASLD fatty liver disease interpretation and
#'   notes.
#' @export
fib4_index <- function(age, ast, alt, platelets) {
  age <- .f4_number(age, "age")
  ast <- .f4_number(ast, "ast")
  alt <- .f4_number(alt, "alt")
  platelets <- .f4_number(platelets, "platelets")
  v <- (age * ast) / (platelets * sqrt(alt))

  orig <- .f4_band(v, 1.45, 3.25,
                   c("advanced fibrosis unlikely (< 1.45)", "indeterminate (1.45 to 3.25)",
                     "advanced fibrosis likely (> 3.25)"))

  older <- age > 65
  low_cut <- if (older) 2.0 else 1.3
  masld <- .f4_band(v, low_cut, 2.67,
                    c(sprintf("low risk of advanced fibrosis (< %s)", format(low_cut, nsmall = 1)),
                      sprintf("indeterminate (%s to 2.67)", format(low_cut, nsmall = 1)),
                      "high risk of advanced fibrosis (> 2.67)"))
  masld_notes <- character(0)
  if (older) masld_notes <- c(masld_notes, paste(
    "Age over 65: lower cutoff 2.0 instead of 1.3 (AASLD 2023 practice guidance).",
    sprintf("With 1.3 the band would be: %s.",
            .f4_band(v, 1.3, 2.67, c("low", "indeterminate", "high")))))
  if (age < 35) masld_notes <- c(masld_notes,
    "Age under 35: FIB-4 has low accuracy (AASLD 2023 practice guidance).")

  list(
    fib4 = v,
    fib4_2dp = round(v, 2),
    original_interpretation = list(
      band = orig,
      cutoffs = c(1.45, 3.25),
      target = "Advanced fibrosis, Ishak stage 4-6 versus 0-3",
      source = paste("Sterling et al., Hepatology 2006 (HIV/HCV coinfection; abstract and",
                     "Table 5A). The same cutoffs are the AASLD 2025 guideline's non-NAFLD",
                     "thresholds.")),
    masld_interpretation = list(
      band = masld,
      cutoffs = c(low_cut, 2.67),
      target = "Advanced fibrosis, F3-F4",
      source = paste("AASLD 2025 blood-based noninvasive assessment guideline, Figure 1",
                     "(NAFLD thresholds 1.3 and 2.67); AASLD 2023 NAFLD practice guidance",
                     "(cutoff 2.0 above age 65; low accuracy under 35)."),
      notes = as.list(masld_notes)),
    not_a_probability = paste("FIB-4 is an index. The fibrosis probabilities in Sterling et al.",
                              "Figure 1 describe the 2006 derivation cohort and are not returned."))
}
