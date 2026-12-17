# Original MATLAB implementation (thesis code, unmodified)

These are the scripts written for the thesis, kept as archived (comments are in Serbian).
They were run with MATLAB + Optimization Toolbox + Statistics and Machine Learning Toolbox.

| Path | Purpose |
|---|---|
| `L-BFGS/F1.m` | main entry: fits the biased latent-factor model with `fminunc` (quasi-Newton, L-BFGS Hessian approximation) |
| `L-BFGS/objectiveFcn.m`, `extractParameters.m` | loss (eq. 7.8) and parameter unpacking |
| `L-BFGS/odluka_o_slaganju.m` | builds the item graph for one user and clusters it into shelves (Laplacian eigenvectors + `kmeans`) |
| `KNN/Groceries_recommender_final.m` | user-/item-based cosine KNN with hold-out + 5-fold CV for the grocery matrix |
| `KNN/Movie_recommender_final.m` | same pipeline on the MovieLens sub-matrix (validation of the algorithm) |

The participants' raw spreadsheets and the MovieLens-derived `.mat`/`ratings.csv` are **not** in this repository
(real first names / GroupLens licence). Use `load_data.m` to create `KonacnaMatricaNamirnice`, `R` and
`indeksiparova` from the anonymised `../data/rating_matrix.csv`. (`load_data.m` was added when preparing the
repository and has not been run in MATLAB; it uses only `readtable`/`table2array`.)
