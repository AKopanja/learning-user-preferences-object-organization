# Data card: grocery co-placement preferences

**What was measured.** Each of 19 participants repeatedly (17–39 sessions, mean ≈ 29) arranged 8 groceries, drawn at random
from a pool of 25, onto shelves in a drag-and-drop GUI (`../data_collection_app`). Only *which items ended up on the same
shelf* was recorded (not shelf position, order or orientation).

**Derived rating.** For a pair of items (a, b) and a user u:

    R[(a,b), u] = (# sessions in which u put a and b on the same shelf) / (# sessions in which both were offered to u)  ∈ [0, 1]

and `NaN` if the pair was never offered to that user. Pool of 25 items → C(25,2) = 300 pairs.

## Files

| File | Content |
|---|---|
| `rating_matrix.csv` | 300 rows (one per unordered pair, `itertools.combinations` order) × 19 user columns; empty cell = unobserved |
| `items.csv` | item id (1-based), English name, SVG icon used in the GUI |

## Statistics

| | |
|---|---|
| matrix size | 300 × 19 = 5 700 cells |
| observed cells | 3 082 (54.1 %), i.e. 45.9 % missing |
| observed per user | 105 – 225 (median 154) |
| observed per pair | 4 – 15 users (median 10) |
| observed values | 13 distinct fractions in [0, 1]; mean 0.113; 46.9 % exactly 0, 5.2 % exactly 1 |

The target is heavily **zero-inflated**: most item pairs are almost never put together.

## Privacy

Participants are identified only as `user_01 … user_19` (original column order). Real first names present in the
original spreadsheet were removed. The data are 19 people's self-chosen arrangements of groceries; no other personal
attributes are included.

## Not included

* MovieLens ratings used in the thesis to validate the algorithms (GroupLens licence).
