%prediction= Rp;
id_user=13;  
id_items=[1,5,6,10,13,16,19,22]; %primjeri !!Moraju biti zapisani od manjeg ka vecem broju
% 1,5,8,12,17,22,25 za korisnike 5 i 17  idx5=1;2;2;1;1;1;1  idx17=1;2;4;1;3;1;1
%1,2,9,15,19,23,25 idx17 1;2;4;5;3;5;5; ne radi mincut
%1,4,6,10,14,18,21 za 17 radi MINCUT idx17 1;1;2;1;1;1;1
%4,13,15,18,20,21 korisnik 1 idx=1;2;1;1;1;1 MINCUT ne funk za ovu
%kombinaciju, radi za s = 1
%3,7,10,14,19,22,24  korisnik 10 %idx10=1;2;1;3;1;3;1
%2,3,5,11,15,18,23,24,25  idx8 prvi put nije radio mincut prilikom drugog
%pustanja jeste ????
%5,11,15,18,23,24,25  idx5 
kombinacije = nchoosek(id_items, 2);  %formiranje kombinacija parova izmedju namirnice
stringoviParova = arrayfun(@(x, y) sprintf("(%d, %d)", x, y), kombinacije(:, 1), kombinacije(:, 2), 'UniformOutput', false);

%izdvajanje indeksa trazenih parova iz prvobitne matrice
for i = 1:length(stringoviParova)
    trenutniPar = stringoviParova{i}; 
    % Poređenje celih struktura parova
    for j=1:length(indeksiparova) %indeksi_parova predstavljaju prvu kolonu matrice koja sadrzi samo ispisane sve mmoguce kombinacije namirnica, tip cell array
      if(isequal(indeksiparova{j},trenutniPar))
        indeksiParova{i} = j;
      end
    end
end


for i=1:length(indeksiParova) %novaMat sadrzi izdvojene trazene parove i korisnika od citave matrice
    trInd=indeksiParova{i};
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
numShel=4;

if zeroEigs>numShel
    shelv = numShel;
else 
    shelv = zeroEigs;
end

for i= 1:zeroEigs
    V(:,i)= eigenvecs(:,i);
end


idx = kmeans(V, numShel);