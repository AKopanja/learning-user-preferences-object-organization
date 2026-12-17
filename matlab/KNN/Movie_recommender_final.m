% Broj komsija u KNN
k=10;
s_num=10;

% Kreiraj matricu ocena R, od sirovog ulaza ratings
temp=NaN(max(ratings(:,2)),max(ratings(:,1)));

for i=1:size(ratings,1)
    temp(ratings(i,2),ratings(i,1))=ratings(i,3);
end

% Iterativno izbaci filmove koje niko nije ocenio i korisnike koji nisu dali nijednu
% ocenu. Ponavljam vise puta jer svako izbacivanje utice na drugu
% kategoriju
for i=1:10
    non_null_rows=find(sum(isnan(temp),2));
    non_null_columns=find(sum(isnan(temp),1));
end

% Matrice ocena redukovanih dimenzija, bez nultih vrsta ili kolona
Rnan=temp(non_null_rows,non_null_columns); 
R=Rnan;

% Izdvoj statisticki relevantne filmove koji su dobili minimum 15 ocena
% Izdvoj statisticki relevantne korisnike koji su dodelili minimum 15 ocena
N=sum(~isnan(Rnan),2);   % Broj nenultih elemenata po vrstama
M=sum(~isnan(Rnan),1);    % Broj nenultih elemenata po kolonama
relevant_movies_IDs=find(N>15);
relevant_users_IDs=find(M>15);

Rnan=Rnan(relevant_movies_IDs,relevant_users_IDs);
R=R(relevant_movies_IDs,relevant_users_IDs);

Rnan_mean=mean(Rnan,"omitmissing");
for i=1:(size(Rnan,1))
    for j=1:(size(Rnan,2))
        if(isnan(Rnan(i,j)))
            R(i,j)=Rnan_mean(j);
        end
    end
end

Z=R;
Z_mean=mean(Z);
Z_std=std(Z);
% Zscore standardizacija (zasad samo centriranje)
for j=1:size(Z_mean,2)
    for i=1:size(Z,1)
        Z(i,j)=(R(i,j)-Z_mean(j));  %   /Z_std(j)
    end
end

% M=zeros(size(Rnan));
% % Normalizacija min-max [0,1]
% minimums=min(Rnan,[],1,"omitnan");
% maximums=max(Rnan,[],1,"omitnan");
% M_mean=nanmean(Rnan);
% M_std=nanstd(Rnan);
% for j=1:(size(M,2))
%     for i=1:(size(M,1))
%         if(~isnan(Rnan(i,j)))
%             M(i,j)=(Rnan(i,j)-minimums(j))/(maximums(j)-minimums(j));
%         else
%             M(i,j)=(M_mean(j)-minimums(j))/(maximums(j)-minimums(j));
%         end
%     end
% end

% Holdout validation - Delim podatke na trening i test skup
NaN_IDs=find(isnan(Rnan));
Data_IDs=find(~isnan(Rnan));

rng(42);
mask1=rand(size(Data_IDs))<0.8;

training_set_IDs=Data_IDs(find(mask1==1)); % 80%
test_set_IDs=Data_IDs(find(mask1==0)); % 20%

% Alternativa 1
R_training=Z;
% Na pozicije test podataka upisujem prosecne vrednosti datih kolona. Nule
% bi unele preveliku pristrasnost ka niskim ocenama. 
for i=1:size(test_set_IDs)
    [x,y]=ind2sub(size(R_training),test_set_IDs(i));
    R_training(x,y)=(Rnan_mean(y)-Z_mean(y));
end

% % Alternativa 2
% R_training=M;
% for i=1:size(test_set_IDs)
%     [x,y]=ind2sub(size(R_training),test_set_IDs(i));
%     R_training(x,y)=(M_mean(y)-minimums(y))/(maximums(y)-minimums(y));
% end

%kros-validacija

num_folds = 5;  

% Podela podataka na folds
fold_indices = crossvalind('Kfold', numel(Data_IDs), num_folds);

% Inicijalizacija matrica za čuvanje rezultata
RMSE_user_fold = zeros(num_folds, 1);
RMSE_item_fold = zeros(num_folds, 1);
prediction_user_nan = zeros(size(NaN_IDs));
prediction_item_nan = zeros(size(NaN_IDs));

cnt1=zeros(1,num_folds);
% Kros-validacija
for fold = 1:num_folds
    % Izdvajanje trening i test seta za trenutni fold
    test_set_indices = (fold_indices == fold);
    training_set_indices = ~test_set_indices;

    training_set_fold = Data_IDs(training_set_indices);
    test_set_fold = Data_IDs(test_set_indices);

    % Inicijalizacija matrica za trenutni fold
    R_training_fold = R_training;
    %R_training_fold(test_set_fold) = 0;
    for m=1:size(test_set_IDs)
        [x,y]=ind2sub(size(R_training_fold),test_set_IDs(m));
        R_training_fold(x,y)=(Rnan_mean(y)-Z_mean(y));
    end

    prediction_user_fold = zeros(size(test_set_fold));
    prediction_item_fold = zeros(size(test_set_fold));

    % Računanje sličnosti za trenutni fold
    % [U,S,V] = svds(R_training_fold,s_num);
    % U_cosine_sim_fold = cosineSimilarity(V);
    % I_cosine_sim_fold = cosineSimilarity(U);

    U_cosine_sim_fold = cosineSimilarity(R_training_fold');
    I_cosine_sim_fold = cosineSimilarity(R_training_fold);

    % Predviđanje ocena za trenutni fold
    for i = 1:numel(test_set_fold)
        [item, user] = ind2sub(size(Rnan), test_set_fold(i));

        user_candidates = find(~isnan(Rnan(item, :)));
        user_candidates_filtered = user_candidates(user_candidates ~= user);

        item_candidates = find(~isnan(Rnan(:, user)));
        item_candidates_filtered = item_candidates(item_candidates ~= item);

        if ((size(user_candidates_filtered, 2) >= k) && (size(item_candidates_filtered, 1) >= k))
            [max_sim1, pos1] = maxk(U_cosine_sim_fold(user_candidates_filtered, user), k);
            U_sim_users = user_candidates_filtered(pos1);

            [max_sim2, pos2] = maxk(I_cosine_sim_fold(item_candidates_filtered, item), k);
            I_sim_users = item_candidates_filtered(pos2);

            U_sim_sum=0;
            I_sim_sum=0;
            product_sum1=0;
            product_sum2=0;

            for n=1:k
                U_sim_sum=U_sim_sum+abs(U_cosine_sim_fold(user, U_sim_users(n)));
                I_sim_sum=I_sim_sum+abs(I_cosine_sim_fold(item, I_sim_users(n)));
            end

            for j = 1:k
                product_sum1 = product_sum1 + R_training_fold(item, U_sim_users(j)) * U_cosine_sim_fold(user, U_sim_users(j));
                product_sum2 = product_sum2 + R_training_fold(I_sim_users(j), user) * I_cosine_sim_fold(item, I_sim_users(j));
            end
            prediction_user_fold(i,1)=product_sum1/ U_sim_sum;%+Z_mean(user);
            prediction_item_fold(i,1)=product_sum2 / I_sim_sum;%+Z_mean(user);

        else
            % Dodaj upozorenje za nedovoljno komsija
            disp('Upozorenje - Nema dovoljno komsija');
            cnt1(fold)=cnt1(fold)+1;
        end
    end
     
    % % Ažuriranje globalnih matrica predikcija
    % prediction_user_all(test_set_fold) = prediction_user_fold;
    % prediction_item_all(test_set_fold) = prediction_item_fold;

    % Računanje RMSE za trenutni fold
    RMSE_user_fold(fold) = rmse(prediction_user_fold, Z(test_set_fold),"omitmissing"); % M R
    RMSE_item_fold(fold) = rmse(prediction_item_fold, Z(test_set_fold),"omitmissing"); % M R
end

% Srednja vrednost RMSE preko svih foldova
mean_RMSE_user = mean(RMSE_user_fold);
mean_RMSE_item = mean(RMSE_item_fold);

% Ukupni RMSE
RMSE_total_cross_val = 1/2 * (mean_RMSE_user + mean_RMSE_item);

% Prikaz rezultata
disp(['Srednji RMSE (User-based): ', num2str(mean_RMSE_user)]);
disp(['Srednji RMSE (Item-based): ', num2str(mean_RMSE_item)]);
disp(['Ukupni srednji RMSE: ', num2str(RMSE_total_cross_val)]);



%T E S T I R A NJ E 

prediction_user=zeros(size(test_set_IDs));
prediction_item=zeros(size(test_set_IDs));

% Racunanje kosinusne mere slicnosti medju korisinicima i parovima
% namirnica
U_cosine_sim=cosineSimilarity(R_training');
I_cosine_sim=cosineSimilarity(R_training);

% Racunanje kosinusne mere slicnosti medju korisinicima i parovima
% namirnica u latentnom prostoru
% [U,S,V] = svds(R_training,s_num);
% U_cosine_sim=cosineSimilarity(V);
% I_cosine_sim=cosineSimilarity(U);

cnt2=0;
for i=1:size(test_set_IDs)
    [item,user]=ind2sub(size(Rnan),test_set_IDs(i)); % Pozicija u matrici na osnovu pozicije u nizu. Identifikuj upit.
    user_candidates=find(~isnan(Rnan(item,:))); % Izdvoj korisnike koji su ocenili doticni par proizvoda, a zatim medju njima nadji k najslicnijih
    user_candidates_filtered=user_candidates(user_candidates~=user);  % Izbaci slicnost sa samim sobom

    item_candidates=find(~isnan(Rnan(:,user))); % Izdvoj parove objekata koje je ocenio doticni korisnik, a zatim medju njima nadji k najslicnijih
    item_candidates_filtered=item_candidates(item_candidates~=item);  % Izbaci slicnost sa samim sobom

    % Proracun se radi samo pod pretpostavkom da uopste postoji k komsija
    if((size(user_candidates_filtered,2)>=k) && (size(item_candidates_filtered,1)>=k))
        [max_sim,pos]=maxk(U_cosine_sim(user_candidates_filtered,user),k); % k najslicnijih korisnika i njihove kosinusne slicnosti
        [max_sim2,pos2]=maxk(I_cosine_sim(item_candidates_filtered,item),k); % k najslicnijih parova objekata i njihove kosinusne slicnosti
        U_sim_users=user_candidates_filtered(pos); % Indeksi najslicnijih korisnika
        I_sim_users=item_candidates_filtered(pos2); % Indeksi najslicnijih parova objekata
        
        % Predikcija - KNN regresija
        % Racunanje teyinske sume ocena slicnih komsija. Tezine su mere
        % kosinusne slicnosti
            U_sim_sum=0;
            I_sim_sum=0;
            product_sum1=0;
            product_sum2=0;

            for n=1:k
                U_sim_sum=U_sim_sum+abs(U_cosine_sim(user, U_sim_users(n)));
                I_sim_sum=I_sim_sum+abs(I_cosine_sim(item, I_sim_users(n)));
            end

            for j = 1:k
                product_sum1 = product_sum1 + R_training(item, U_sim_users(j)) * U_cosine_sim(user, U_sim_users(j));
                product_sum2 = product_sum2 + R_training(I_sim_users(j), user) * I_cosine_sim(item, I_sim_users(j));
            end
            prediction_user(i,1)=Z_mean(user)+product_sum1/ U_sim_sum;%+Z_mean(user);
            prediction_item(i,1)=Z_mean(user)+product_sum2 / I_sim_sum;%+Z_mean(user);
    else
        u="Upozorenje - Nema dovoljno slicnih korisnika ili parova objekata"
        cnt2=cnt2+1;
    end
end

RMSE_user=rmse(prediction_user,R(test_set_IDs),"omitmissing") % M R
%R_squared_user=rsquare(R(test_set_IDs),prediction_user)
RMSE_item=rmse(prediction_item,R(test_set_IDs),"omitmissing") % M R
%R_squared_item=rsquare(R(test_set_IDs),prediction_item)
RMSE_total=1/2*(RMSE_user+RMSE_item)



%P R E D I K C I J A    NAN    P O L J A 

% Racunanje kosinusne mere slicnosti medju korisinicima i parovima
% namirnica
U_cosine_sim=cosineSimilarity(R_training');
I_cosine_sim=cosineSimilarity(R_training);

% Racunanje kosinusne mere slicnosti medju korisinicima i parovima
% namirnica u latentnom prostoru
% [U,S,V] = svds(Z,s_num);
% U_cosine_sim=cosineSimilarity(V);
% I_cosine_sim=cosineSimilarity(U);

cnt3=0;
for i=1:size(NaN_IDs)
    [item,user]=ind2sub(size(Rnan),NaN_IDs(i)); % Pozicija u matrici na osnovu pozicije u nizu. Identifikuj upit.
    user_candidates=find(~isnan(Rnan(item,:))); % Izdvoj korisnike koji su ocenili doticni par proizvoda, a zatim medju njima nadji k najslicnijih
    user_candidates_filtered=user_candidates(user_candidates~=user);  % Izbaci slicnost sa samim sobom

    item_candidates=find(~isnan(Rnan(:,user))); % Izdvoj parove objekata koje je ocenio doticni korisnik, a zatim medju njima nadji k najslicnijih
    item_candidates_filtered=item_candidates(item_candidates~=item);  % Izbaci slicnost sa samim sobom

    % Proracun se radi samo pod pretpostavkom da uopste postoji k komsija
    if((size(user_candidates_filtered,2)>=k) && (size(item_candidates_filtered,1)>=k))
        [max_sim,pos]=maxk(U_cosine_sim(user_candidates_filtered,user),k); % k najslicnijih korisnika i njihove kosinusne slicnosti
        [max_sim2,pos2]=maxk(I_cosine_sim(item_candidates_filtered,item),k); % k najslicnijih parova objekata i njihove kosinusne slicnosti
        U_sim_users=user_candidates_filtered(pos); % Indeksi najslicnijih korisnika
        I_sim_users=item_candidates_filtered(pos2); % Indeksi najslicnijih parova objekata
        
        % Predikcija - KNN regresija
        % Racunanje tezinske sume ocena slicnih komsija. Tezine su mere
        % kosinusne slicnosti
            U_sim_sum=0;
            I_sim_sum=0;
            product_sum1=0;
            product_sum2=0;

            for n=1:k
                U_sim_sum=U_sim_sum+abs(U_cosine_sim(user, U_sim_users(n)));
                I_sim_sum=I_sim_sum+abs(I_cosine_sim(item, I_sim_users(n)));
            end

            for j = 1:k
                product_sum1 = product_sum1 + Z(item, U_sim_users(j)) * U_cosine_sim(user, U_sim_users(j));
                product_sum2 = product_sum2 + Z(I_sim_users(j), user) * I_cosine_sim(item, I_sim_users(j));
            end
            prediction_user_nan(i,1)=product_sum1/ U_sim_sum;%+Z_mean(user);
            prediction_item_nan(i,1)=product_sum2 / I_sim_sum;%+Z_mean(user);
    else
        u="Upozorenje - Nema dovoljno slicnih korisnika ili parova objekata"
        cnt3=cnt3+1;
    end

    prediction_nan= 0.5*prediction_user_nan + 0.5*prediction_item_nan;
   
end
 prediction = Z;
 for i=1:size(NaN_IDs)
     [item,user]=ind2sub(size(Rnan),NaN_IDs(i));
     prediction(item,user)= prediction_nan(i);
 end

 %ODLUKA O SLAGANJU OD STRANE ROBOTA 

id_user=10;  
id_items=[3,7,10,14,19,22,24]; %primjeri !!Moraju biti zapisani od manjeg ka vecem broju
% 1,5,8,12,17,22,25 za korisnike 5 i 17  idx5=1;2;2;1;1;1;1  idx17=1;2;4;1;3;1;1
%1,2,9,15,19,23,25 idx17 1;2;4;5;3;5;5; ne radi mincut
%1,4,6,10,14,18,21 za 17 radi MINCUT idx17 1;1;2;1;1;1;1
%4,13,15,18,20,21 korisnik 1 idx=1;2;1;1;1;1 MINCUT ne funk za ovu kombinaciju
%3,7,10,14,19,22,24  korisnik 10 %idx10=1;2;1;3;1;3;1
kombinacije = nchoosek(id_items, 2);  %formiranje kombinacija parova izmedju namirnice
stringoviParova = arrayfun(@(x, y) sprintf("(%d, %d)", x, y), kombinacije(:, 1), kombinacije(:, 2), 'UniformOutput', false);

%izdvajanje indeksa trazenih parova iz prvobitne matrice
for i = 1:length(stringoviParova)
    trenutniPar = stringoviParova{i}; 
    % Poređenje celih struktura parova
    for j=1:length(indeksiparova) %indeksi_parova predstavljaju prvu kolonu matrice koja sadrzi samo ispisane sve mmoguce kombinacije namirnica, tip cell array
      if(isequal(indeksiparova{j},trenutniPar))
        indeksiparova{i} = j;
      end
    end
end


for i=1:length(indeksiparova) %novaMat sadrzi izdvojene trazene parove i korisnika od citave matrice
    trInd=indeksiparova{i};
    novaMat{i,1}=stringoviParova{i};
    novaMat{i,2}=prediction(trInd,id_user); %svi parovi zajedno sa ocjenama
end

%formiranje grafa
num_nodes= numel(id_items);
G = graph();
G = addnode(G, num_nodes);
x=1;
for i = 1:num_nodes
    for j = i+1:num_nodes
            if novaMat{x, 2} ~= 0 
                G = addedge(G, i, j, novaMat{x, 2});
            end   
            x=x+1;
    end
end
%plot(G);
adjacencyMatrix = adjacency(G);
%[mv, mw] = mincut(adjacencyMatrix)
%mv sadrzi pripadnost klastera za svaki red tj objekat
degreeMatrix = diag(sum(adjacencyMatrix, 2));
Num=numel(id_items);
L=degreeMatrix-adjacencyMatrix;
[eigenvecs, eigenvals] = eigs(L,Num);
threshold = 1e-10;
zeroEigs = sum(abs(diag(eigenvals)) < threshold); %prebrojavanje sopstvenih vrijednosti koje su priblizne nuli 

for i= 1:zeroEigs
    V(:,i)= eigenvecs(:,i);
end

idx = kmeans(V, zeroEigs);
% idx sadrzi pripadnost klastera za svaki red tj objekat  
