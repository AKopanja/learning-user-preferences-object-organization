# Data-collection application

Interactive "put the groceries away" game used to record the participants' arrangements (thesis ch. 6).

* `slaganje.py` – application (pygame GUI, tkinter login window, cairosvg asset conversion, CSV export).
* `1.svg … 25.svg` – the 25 grocery icons (item id = file number, see `../data/items.csv`); `shelves.svg`, `freezer.svg` – the furniture.

## How it works

1. A tkinter window asks for a user name (stored in the first CSV row).
2. All SVGs are rasterised once to `output_*.png` (`cairosvg`); the pygame window opens with two shelves, a fridge/freezer and the items on the right.
3. Items are dragged with the mouse and **snap to the nearest of 28 predefined slots** (`snap_to_nearest`).
4. *Snimi* ("Save") writes `data_<timestamp>.csv`: for every pair of items offered in the session, `1` if both stand at the same shelf height, else `0`.
   Pairs are written as `(item_a, item_b)` using the 1-based ids.

Aggregating all sessions of a user (`#together / #offered` per pair) yields one column of the rating matrix in `../data/rating_matrix.csv`.

## Running

```bash
cd data_collection_app            # the script loads the SVGs from the working directory
pip install -r requirements.txt
python slaganje.py
```

## Notes on the archived version

* The file is kept exactly as used in 2024. In this snapshot the per-session random draw (`random.choice(range(1, 26))`) is commented out and the nine item ids
  `2, 3, 5, 11, 15, 18, 23, 24, 25` are hard-coded — a leftover of debugging; the thesis protocol draws 8 random items out of 25 per session.
* Windows-only wheels for `pycairo` / `cairocffi` that were shipped next to the script are not part of the repository; install `cairosvg` from PyPI.
* The GUI could not be re-run while preparing this repository (no `pygame` wheel for the interpreter used), only byte-compiled.
