# Learning User Preferences for Organizing Objects

**A recommender-system approach to grocery arrangement for service robots**

Bachelor thesis by **Anđela Kopanja** · Mechatronics · Faculty of Technical Sciences, University of Novi Sad · 2024
Mentor: doc. dr Srđan Savić · Full text (Serbian): [`docs/thesis/thesis_sr.pdf`](docs/thesis/thesis_sr.pdf)

`MATLAB` · `Python` · `Collaborative filtering` · `L-BFGS` · `KNN` · `Spectral clustering`

| 19 participants | 554 sessions | 25 groceries | 300 item pairs | 3 082 observed ratings |
|:-:|:-:|:-:|:-:|:-:|

## Contents

[Problem](#problem) · [Pipeline](#pipeline) · [Data collection](#data-collection) · [Data and statistics](#data-and-statistics) ·
[Models](#models) · [From predictions to shelves](#from-predictions-to-shelves) · [Results](#results) · [Examples](#examples) ·
[Conclusions](#conclusions-and-future-work) · [Repository](#repository)

## Problem

A service robot that puts groceries away should follow the habits of the person it works for. People differ, but their
habit of **grouping** items is fairly stable: someone may move salt and pepper to another shelf, yet still keep them together.

The system therefore learns, from the behaviour of several users, **how likely a given user is to put two items in the same
place**, and uses that to arrange a new set of items. Learning at the level of item pairs does not depend on the number or
type of containers.

## Pipeline

```mermaid
flowchart LR
    A["Sorting game<br/>(Python, pygame)"] --> B["Rating matrix<br/>300 pairs × 19 users"]
    B --> C["L-BFGS<br/>latent factors"]
    B --> D["KNN<br/>regression"]
    C --> E["Completed matrix"]
    D --> E
    E --> F["Item graph<br/>for one user"]
    F --> G["Spectral clustering<br/>+ k-means"]
    G --> H["Shelf assignment"]
```

## Data collection

No public dataset fitted the task, so a custom application was built. It simulates coming home from shopping: the
participant drags groceries onto shelves and a fridge, items snap to the nearest slot, and the layout is saved to CSV.
A game like this gives more situational context than a questionnaire asking about isolated pairs.

<p align="center">
<img src="docs/assets/app_login.png" height="270"> &nbsp;&nbsp;
<img src="docs/assets/app_session.png" height="270">
</p>

* **Libraries:** `pygame` (GUI and events), `cairosvg` (SVG to PNG), `tkinter` (login), `csv`, `math`, `random`, `time`.
* **Protocol:** 8 randomly chosen items out of 25 in each session.
* **Participants:** 19 (8 male, 11 female), aged 21 to 32, on average 29 sessions each.
* **Item set:** an initial set of 51 objects produced an extremely sparse matrix, so it was reduced to 25 groceries.

![sessions per user](docs/assets/sessions_per_user.png)

**The 25 groceries:** apples, bananas, cornflakes, tomato sauce, orange juice, milk, oil, macaroni, pepper, salt,
strawberries, margarine, pickles, jam, flour, sugar, bell peppers, coffee, honey, carrots, potatoes, peas, alcohol, rice, sweets.

## Data and statistics

Each cell of the matrix **R** (pairs × users) is

$$r_{pu} = \frac{\text{sessions in which user } u \text{ put the pair } p \text{ together}}{\text{sessions of user } u \text{ in which both items appeared}} \in [0, 1]$$

and is empty when the user was never offered that pair.

| Statistic | Value |
|---|---|
| Matrix size | 300 × 19 = 5 700 cells |
| Observed cells | 3 082 (54.1 %) |
| Missing cells | 2 618 (45.9 %) |
| Observed ratings equal to 0 | 86.8 % |
| Observed ratings equal to 1 | 9.7 % |
| Observed ratings strictly between 0 and 1 | 3.6 % |
| Mean observed rating | 0.113 |
| Rated pairs per user | 105 to 225 (median 154) |
| Users per pair | 4 to 15 (median 10) |
| Pairs never put together by anyone | 144 of 300 |

![data statistics](docs/assets/data_statistics.png)

### What people put together

<p align="center"><img src="docs/assets/pair_heatmap.png" width="760"></p>

| Pair | Mean rating | Users who rated it |
|---|---|---|
| bell peppers + carrots | 0.94 | 9 |
| pepper + salt | 0.85 | 15 |
| carrots + potatoes | 0.77 | 11 |
| apples + strawberries | 0.71 | 7 |
| orange juice + milk | 0.71 | 12 |
| bananas + strawberries | 0.70 | 11 |
| pickles + peas | 0.67 | 13 |
| flour + sugar | 0.65 | 10 |
| pepper + sugar | 0.64 | 8 |
| apples + bananas | 0.64 | 11 |

The anonymised matrix is in [`data/`](data).

## Models

Both models are implemented in MATLAB ([`matlab/`](matlab)) and fill in the missing cells of **R**.

### 1. Latent factors optimised with L-BFGS

The matrix is split into a bias part and a residual, and the residual is factorised into pair factors **s** and user factors **t**:

$$\hat r_{ij} = \mu + b_i + b_j + \mathbf s_i^{\top} \mathbf t_j$$

$$\min_{b,S,T} \sum_{(i,j)\,\text{observed}} e_{ij}^2 + \frac{\lambda}{2}\left(b_i^2 + b_j^2 + \lVert \mathbf s_i\rVert^2 + \lVert \mathbf t_j\rVert^2\right),\qquad e_{ij} = r_{ij} - \hat r_{ij}$$

* μ is the global mean, b<sub>i</sub> the bias of pair *i*, b<sub>j</sub> the bias of user *j*.
* Settings in the code: 3 latent factors, λ = 0.01.
* **L-BFGS** is a quasi-Newton method that keeps only a few previous iterations to approximate the Hessian, instead of
  storing the full matrix (`fminunc` in MATLAB).

### 2. KNN regression

1. Missing values are replaced by the column (user) mean, then the data are centred.
2. **Cosine similarity** is computed between users and between item pairs:
   $$\cos\theta = \frac{\mathbf a \cdot \mathbf b}{\lVert\mathbf a\rVert\,\lVert\mathbf b\rVert}$$
3. The data are split 80 / 20 (hold-out), with 5-fold cross-validation.
4. A rating is predicted as the similarity-weighted average of the *k* nearest neighbours, both user-based and item-based.
5. Missing cells are filled with the average of the two predictions.

#### Choosing k

![k selection](docs/assets/knn_k_selection.png)

| k | 1 | 2 | 3 | 4 | 5 | **6** | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|---|
| total | 0.2586 | 0.2332 | 0.2238 | 0.2209 | 0.2215 | **0.2208** | 0.2248 | 0.2214 | 0.2408 |
| user-based | 0.3135 | 0.2791 | 0.2659 | 0.2610 | 0.2593 | **0.2577** | 0.2590 | 0.2593 | 0.2650 |
| item-based | 0.2036 | 0.1873 | 0.1818 | 0.1807 | 0.1837 | **0.1840** | 0.1906 | 0.1994 | 0.2166 |

*Cross-validation RMSE as reported in the thesis (Table 7.1).* k = 6 gives the lowest total error. The matrix is sparse, so
larger values of k make little sense.

## From predictions to shelves

For a chosen user and set of items a graph is built: items are **nodes**, pair ratings are **edge weights**. Splitting
items into shelves means cutting the graph while breaking as little preference as possible.

<p align="center"><img src="docs/assets/graph_cut_example.png" width="430"></p>

In this example from the thesis there are three items and two containers: oil, sugar (*шећер*) and flour (*брашно*).
Sugar and flour have the strongest link (0.7), so the two weaker links to oil (0.2 and 0.5) are cut.

The method (spectral clustering):

1. Build the adjacency matrix **A** and degree matrix **D**, and the Laplacian **L = D − A**.
2. Compute the eigenvalues and eigenvectors of **L**. The number of eigenvalues close to zero indicates the number of
   separate groups.
3. Collect those eigenvectors into a matrix **V**.
4. Run **k-means** on **V** to assign every item to one of the available shelves.

## Results

| Model | RMSE, grocery data | RMSE, MovieLens subset | Note |
|---|---|---|---|
| L-BFGS latent factors | 0.2644 | 0.1783 | computed on the whole set, no train/test split |
| KNN (k = 6 for groceries) | 0.2949 | 0.2961 | computed on the 20 % test set |

Because the evaluation protocols differ, these numbers **do not rank the two models** against each other.

As an additional check, both algorithms were run on a public movie-rating dataset (MovieLens), reduced to 1000 × 50 so
that the optimisation could run on a personal computer.

## Examples

Both completed matrices were used to arrange the same items for the same users. The graphs are MATLAB plots; node numbers
are the positions of the items in the listed order. The shelf layouts are shown in the application.

### User 8: bananas, cornflakes, orange juice, strawberries, flour, coffee, alcohol, rice, sweets, 5 shelves

| | L-BFGS | KNN |
|---|---|---|
| **Item graph** | <img src="docs/assets/u8_graph_lbfgs.png" width="380"> | <img src="docs/assets/u8_graph_knn.png" width="380"> |
| **Shelves** | <img src="docs/assets/u8_shelves_lbfgs.jpg" width="380"> | <img src="docs/assets/u8_shelves_knn.png" width="380"> |
| **Grouping** | bananas, cornflakes, rice, alcohol<br>orange juice, strawberries<br>flour<br>coffee<br>sweets | sweets, alcohol, coffee, flour, strawberries<br>bananas<br>cornflakes<br>orange juice<br>rice |

The two models disagree strongly here; the thesis notes that no clear regularity appears for this example.

### User 13: apples, orange juice, milk, salt, pickles, sugar, honey, peas, 4 shelves

| | L-BFGS | KNN |
|---|---|---|
| **Item graph** | <img src="docs/assets/u13_graph_lbfgs.png" width="380"> | <img src="docs/assets/u13_graph_knn.png" width="380"> |
| **Shelves** | <img src="docs/assets/u13_shelves_lbfgs.jpg" width="380"> | <img src="docs/assets/u13_shelves_knn.png" width="380"> |
| **Grouping** | apples, orange juice, salt, peas<br>pickles, honey<br>milk<br>sugar | peas, honey, sugar, pickles, salt<br>apples<br>orange juice<br>milk |

**Common to both:** peas with salt, pickles with honey, and milk on its own.

### User 19: bananas, cornflakes, milk, flour, honey, potatoes, rice, sweets, 4 shelves

| | L-BFGS | KNN |
|---|---|---|
| **Item graph** | <img src="docs/assets/u19_graph_lbfgs.png" width="380"> | <img src="docs/assets/u19_graph_knn.png" width="380"> |
| **Shelves** | <img src="docs/assets/u19_shelves_lbfgs.png" width="380"> | <img src="docs/assets/u19_shelves_knn.jpg" width="380"> |
| **Grouping** | bananas, cornflakes, sweets, potatoes<br>rice, honey<br>milk<br>flour | bananas, milk, rice, sweets<br>honey, flour<br>cornflakes<br>potatoes |

**Common to both:** bananas and sweets stay together.

### User 5: apples, tomato sauce, macaroni, pepper, margarine, bell peppers, honey, carrots, 4 shelves

| | L-BFGS | KNN |
|---|---|---|
| **Item graph** | <img src="docs/assets/u5_graph_lbfgs.png" width="380"> | <img src="docs/assets/u5_graph_knn.png" width="380"> |
| **Shelves** | <img src="docs/assets/u5_shelves_lbfgs.jpg" width="380"> | <img src="docs/assets/u5_shelves_knn.png" width="380"> |
| **Grouping** | apples, tomato sauce, bell peppers, carrots<br>honey, margarine<br>macaroni<br>pepper | carrots, bell peppers, pepper, macaroni, tomato sauce<br>apples<br>honey<br>margarine |

**Common to both:** carrots, bell peppers and tomato sauce form a group of three.

## Conclusions and future work

* Both approaches produce personalised arrangements. The layouts are similar in some examples and differ in others, but
  regularities in user preferences appear with both.
* The interactive game gives a more natural context for collecting preferences than a survey.
* Graphs and spectral clustering make it possible to adapt the result to any number of shelves.
* The collected data only describe which items were together, not their position, weight, fragility or real size.

**Possible next steps (from the thesis):** better item visuals (photos, 3D models or virtual reality), additional factors
such as nutritional value, sustainability, price and availability, and the context in which groceries are bought or used.

## Repository

| Path | Content |
|---|---|
| [`matlab/`](matlab) | MATLAB implementation of both models and the shelving decision |
| [`data_collection_app/`](data_collection_app) | Python application used to collect the data |
| [`data/`](data) | anonymised rating matrix and item list |
| [`docs/`](docs) | thesis, figures and screenshots |

**Main reference:** N. Abdo, C. Stachniss, L. Spinello, W. Burgard, *Organizing objects by predicting user preferences
through collaborative filtering*, The International Journal of Robotics Research 35(13), 2016.

The repository was prepared for publication with AI assistance (documentation, charts, data anonymisation and
`matlab/load_data.m`). License: MIT, see [`LICENSE`](LICENSE).
