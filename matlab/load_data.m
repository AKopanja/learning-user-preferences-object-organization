% Builds the variables the thesis scripts expect from the anonymised CSV in ../data:
%   KonacnaMatricaNamirnice : 300 x 19 rating matrix (NaN = not observed)
%   indeksiparova           : 300 x 1 cell array of strings "(a, b)" in nchoosek order
% Usage (from this folder):  run('load_data.m')  then run L-BFGS/F1.m or KNN/Groceries_recommender_final.m
T = readtable(fullfile('..', 'data', 'rating_matrix.csv'));
KonacnaMatricaNamirnice = table2array(T(:, 3:end));      % empty cells are read as NaN
R = KonacnaMatricaNamirnice;                             % F1.m / objectiveFcn.m read R from the base workspace
indeksiparova = arrayfun(@(a, b) sprintf("(%d, %d)", a, b), T.item_a, T.item_b, 'UniformOutput', false);
