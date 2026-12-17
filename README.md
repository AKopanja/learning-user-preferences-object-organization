# Learning User Preferences for Organizing Objects

**Collaborative filtering and spectral clustering for grocery arrangement in service robotics**

Bachelor thesis by **Anđela Kopanja**, Mechatronics, Faculty of Technical Sciences, University of Novi Sad (2024).
Mentor: doc. dr Srđan Savić. Full text (Serbian): [`docs/thesis/thesis_sr.pdf`](docs/thesis/thesis_sr.pdf).

## Problem

A service robot putting away groceries should respect how a particular person organises them. The goal is to learn, from
observed arrangements of several users, how likely a given user is to put two items on the same shelf, and to turn that
into a shelf assignment.

## Approach

1. **Data collection.** A custom Python application (`pygame`, `tkinter`, `cairosvg`) in which participants drag groceries
   onto shelves and a fridge. 19 participants; 25 items, 300 item pairs.
2. **Rating matrix.** 300 item pairs × 19 users; each value is the share of sessions in which the user put the pair together.
3. **Matrix completion**, implemented in MATLAB with two approaches:
   * biased latent-factor model optimised with **L-BFGS** (`fminunc`);
   * **KNN regression** with cosine similarity (user-based and item-based), hold-out and 5-fold cross-validation.
4. **Shelf assignment.** Item graph from the predicted scores, **spectral clustering** (graph Laplacian and k-means).

<p align="center">
<img src="docs/assets/app_login.png" height="260"> &nbsp;&nbsp;
<img src="docs/assets/app_session.png" height="260">
</p>

## Results reported in the thesis

| Model | RMSE, grocery data | Evaluated on |
|---|---|---|
| L-BFGS latent factors | 0.2644 | all observed data (no train/test split) |
| KNN (k = 6) | 0.2949 | 20 % hold-out test set |

The two numbers come from different evaluation protocols, so they do not rank the models against each other.

## Repository

| Path | Content |
|---|---|
| `matlab/` | MATLAB implementation of both models and the shelving decision |
| `data_collection_app/` | Python application used to collect the data |
| `data/` | anonymised rating matrix and item list |
| `docs/` | thesis and application screenshots |

The repository was prepared for publication with AI assistance (documentation, data anonymisation and `matlab/load_data.m`).

## License

MIT, see [`LICENSE`](LICENSE).
