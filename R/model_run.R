.f4_vars <- c("age", "ast", "alt", "platelets")
.f4_alias <- c(age_years = "age",
               ast_u_l = "ast", ast_ul = "ast", sgot = "ast", aspartate_aminotransferase = "ast",
               alt_u_l = "alt", alt_ul = "alt", sgpt = "alt", alanine_aminotransferase = "alt",
               platelet = "platelets", plt = "platelets", platelet_count = "platelets",
               platelets_10_9_l = "platelets")

#' FIB-4 index (ModelsCloud entry point)
#' @param ... The input fields as named arguments, or one unnamed list.
#' @param model_input Named list of inputs; see [fib4_index()].
#' @return See [fib4_index()]; inputs echoed under `input`.
#' @export
model_run <- function(..., model_input = NULL) {
  dots <- list(...)
  if (is.null(model_input) && length(dots) == 1L && is.null(names(dots)) && is.list(dots[[1]])) {
    model_input <- dots[[1]]
    dots <- list()
  }
  args <- .f4_normalize(model_input, dots, .f4_vars, .f4_alias)
  if (is.null(args)) stop("No input supplied.", call. = FALSE)
  missing <- setdiff(.f4_vars, names(args))
  if (length(missing))
    stop("Missing input(s): ", paste(missing, collapse = ", "),
         ". Required: age (years), ast (U/L), alt (U/L), platelets (10^9/L).", call. = FALSE)
  res <- do.call(fib4_index, args[.f4_vars])
  c(list(model = "FIB-4 index, original formula (Sterling et al., Hepatology 2006)",
         output_type = "Diagnostic index for advanced liver fibrosis (not a probability)"),
    res,
    list(input = args[.f4_vars]))
}

#' Example inputs
#' @param n Optional number of rows.
#' @param ... Ignored.
#' @export
get_sample_input <- function(n = NULL, ...) {
  rows <- list(
    get_default_input(),
    # Sterling et al. 2006, second worked example: FIB-4 about 1.0.
    list(age = 35, ast = 75, alt = 100, platelets = 263),
    # Synthetic: age over 65, where the AASLD fatty liver cutoff changes.
    list(age = 70, ast = 30, alt = 25, platelets = 230))
  if (!is.null(n)) rows <- utils::head(rows, n)
  rows
}

#' Default input (Sterling et al. 2006, first worked example: FIB-4 = 5)
#' @param ... Ignored.
#' @export
get_default_input <- function(...) {
  list(age = 45, ast = 110, alt = 100, platelets = 99)
}
