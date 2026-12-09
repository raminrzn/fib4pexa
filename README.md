# fib4pexa

The original **FIB-4 index** for advanced liver fibrosis, packaged as a ModelsCloud service. FIB-4 is a **diagnostic index, not a probability**. The service returns the index and two clearly labelled interpretations.

**Sources**
- Sterling RK, Lissen E, Clumeck N, et al. Development of a simple noninvasive index to predict significant fibrosis in patients with HIV/HCV coinfection. *Hepatology* 2006;43:1317–1325. [doi:10.1002/hep.21178](https://doi.org/10.1002/hep.21178). Free to read on the publisher's site.
- AASLD Practice Guideline on blood-based noninvasive liver disease assessment of hepatic fibrosis and steatosis. *Hepatology* 2025;81:321–357. [doi:10.1097/HEP.0000000000000845](https://doi.org/10.1097/HEP.0000000000000845). Figure 1 gives the thresholds.
- AASLD Practice Guidance on the clinical assessment and management of nonalcoholic fatty liver disease. *Hepatology* 2023;77:1797–1835. [doi:10.1097/HEP.0000000000000323](https://doi.org/10.1097/HEP.0000000000000323). Source of the age rules.

## Model

```
FIB-4 = age (years) × AST (U/L) / (platelets (10^9/L) × √ALT (U/L))
```

There is no intercept, centring or transformation. The index is kept at full precision; `fib4_2dp` is the usual 2-decimal display.

## Interpretations

| Layer | Low | Indeterminate | High | Target |
|---|---|---|---|---|
| Original (Sterling 2006, HIV/HCV coinfection; AASLD 2025 "non-NAFLD") | < 1.45 | 1.45–3.25 | > 3.25 | Ishak 4–6 vs 0–3 |
| Fatty liver disease, NAFLD/MASLD (AASLD 2025) | < 1.3 | 1.3–2.67 | > 2.67 | F3–F4 |
| Same, older than 65 (AASLD 2023) | < 2.0 | 2.0–2.67 | > 2.67 | F3–F4 |

- Values equal to a cutoff are indeterminate, as in the abstract and the AASLD figure. Sterling's Table 5A splits at ≤ 1.45 and ≥ 3.25 instead; this changes only results exactly at a cutoff.
- Under age 35, the fatty liver interpretation carries a note that FIB-4 has low accuracy (AASLD 2023).
- The age rule says "older than age 65", so age 65 itself uses 1.3.
- The fibrosis probabilities in Sterling's Figure 1 describe the 2006 derivation cohort. They are not returned.

## Validation

| Check | Result |
|---|---|
| Sterling 2006 worked examples: (45, AST 110, platelets 99, ALT 100) → 5; (35, 75, 263, 100) → about 1.0 | 5.000000 and 0.998, identical |
| 12 cases computed independently (Python), including values exactly at each cutoff | index to 1e-12; both bands identical |
| [Hepatitis C Online FIB-4 calculator](https://www.hepatitisc.uw.edu/page/clinical-calculators/fib-4) (University of Washington), 12 cases, 8 Dec 2026 | 12 / 12 identical at 2 decimals (0.36 to 10.31) |

## Service

`model_run()` takes `age` (years, 18 or older), `ast` and `alt` (U/L) and `platelets` (10^9/L). It returns `fib4`, `fib4_2dp`, `original_interpretation` and `masld_interpretation`.

```r
model_run(age = 45, ast = 110, alt = 100, platelets = 99)
# FIB-4 5.00: advanced fibrosis likely (original); high risk (fatty liver disease)
```

The formula is a published fact, reimplemented here with citation. No calculator code was copied. This service is for research and education; it is not endorsed by the authors or the AASLD.
