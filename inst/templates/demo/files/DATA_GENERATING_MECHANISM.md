# Synthetic data-generating mechanism

The demonstration creates 1,000 independent encounter records with a fixed seed.
Age is sampled from a truncated normal distribution; counts are sampled from
Poisson distributions; emergency status is Bernoulli; and the binary outcome is
sampled from a logistic model documented in `R/data.R`. These data contain no
protected health information and support software demonstration only.
