cases <- jsonlite::fromJSON(test_path("fib4_reference_cases.json"), simplifyVector = FALSE)


test_that("Sterling et al. 2006 worked examples are reproduced", {
  # "a 45-year-old patient with an AST of 110 U/L, platelet count of 99 x 10^9/L,
  # and an ALT of 100 U/L would have a FIB-4 index of 5"
  expect_equal(fib4_index(45, 110, 100, 99)$fib4, 5, tolerance = 1e-14)
  # "a 35-year-old with an AST of 75 U/L, platelet count of 263 x 10^9/L, and an
  # ALT of 100 U/L would have a FIB-4 index of 1.0"
  o <- fib4_index(35, 75, 100, 263)
  expect_equal(round(o$fib4, 1), 1.0)
  expect_equal(o$fib4, 35 * 75 / (263 * 10), tolerance = 1e-14)
})

test_that("the independent reference cases are reproduced, bands included", {
  for (r in cases) {
    i <- r$input
    o <- fib4_index(i$age, i$ast, i$alt, i$platelets)
    expect_equal(o$fib4, r$fib4, tolerance = 1e-12, info = r$id)
    orig <- c(unlikely = "low", indeterminate = "indeterminate", likely = "high")[[
      sub(" .*", "", sub("^advanced fibrosis ", "", o$original_interpretation$band))]]
    expect_identical(orig, r$original_band, info = r$id)
    expect_identical(sub(" .*", "", o$masld_interpretation$band), r$masld_band, info = r$id)
    expect_equal(o$masld_interpretation$cutoffs[1], r$masld_low_cut, info = r$id)
  }
})

test_that("cutoffs: values equal to a cutoff are indeterminate", {
  expect_match(fib4_index(29, 50, 100, 100)$original_interpretation$band, "^indeterminate")
  expect_match(fib4_index(65, 50, 100, 100)$original_interpretation$band, "^indeterminate")
  expect_match(fib4_index(26, 50, 100, 100)$masld_interpretation$band, "^indeterminate")
  expect_match(fib4_index(66, 100, 100, 330)$masld_interpretation$band, "^indeterminate")
})

test_that("age layers of the fatty liver interpretation", {
  o65 <- fib4_index(65, 30, 25, 230)   # exactly 65: not 'older than 65'
  expect_equal(o65$masld_interpretation$cutoffs, c(1.3, 2.67))
  o70 <- fib4_index(70, 30, 25, 230)
  expect_equal(o70$masld_interpretation$cutoffs, c(2.0, 2.67))
  expect_match(o70$masld_interpretation$band, "^low")
  expect_match(o70$masld_interpretation$notes[[1]], "indeterminate")
  expect_match(fib4_index(34, 40, 36, 210)$masld_interpretation$notes[[1]], "under 35")
  expect_length(fib4_index(50, 40, 36, 210)$masld_interpretation$notes, 0)
})

test_that("model_run calling styles and aliases agree", {
  ref <- fib4_index(52, 48, 64, 180)$fib4
  expect_equal(model_run(age = 52, ast = 48, alt = 64, platelets = 180)$fib4, ref)
  expect_equal(model_run(list(age = "52", sgot = "48", sgpt = "64", plt = "180"))$fib4, ref)
  expect_equal(model_run(model_input = list(age = 52, ast = 48, alt = 64, platelets = 180,
                                            extra = "ignored", inr = NULL))$fib4, ref)
  expect_equal(do.call(gateway, list(age = 52, ast = 48, alt = 64, platelets = 180)) |>
                 jsonlite::fromJSON() |> (\(x) x$fib4)(), ref, tolerance = 1e-12)  # JSON keeps 15 digits
  expect_equal(model_run(model_input = get_default_input())$fib4, 5)
  for (s in get_sample_input()) expect_silent(do.call(model_run, s))
})

test_that("invalid inputs are rejected with unit hints", {
  expect_error(fib4_index(45, 110, 100, 99000), "10\\^9/L")
  expect_error(fib4_index(17, 110, 100, 99), "adults")
  expect_error(fib4_index(45, 0, 100, 99), "ast")
  expect_error(fib4_index(45, 110, 0, 99), "alt")
  expect_error(fib4_index(45, "abc", 100, 99), "must be a number")
  expect_error(fib4_index(45, "1,5", 100, 99), "decimal mark")
  expect_error(fib4_index(NA, 110, 100, 99), "finite number")
  expect_error(fib4_index(c(45, 50), 110, 100, 99), "single number")
  expect_error(model_run(model_input = list(age = 45)), "Missing input")
})
