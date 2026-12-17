function fitness = objectiveFcn(x)

R=evalin('base','R');
k=3;
[m,n] = size(R);

[s, t, bi, bj] = extractParameters(x, m, n, k);

global mi;  
a=0;
c=0;
for i=1:m 
    for j=1:n 
       if ~isnan(R(i, j))  
           a = a + R(i,j); %suma svih elemenata 
           c = c + 1; %broj ne nultih elemenata
       end               
    end
end
mi = a/c; 

l = 0.01; %iz rada Collaborative Filtering for Predicting User Preferences for Organizing Objects Nichola Abdo
Esum=0;

for i=1:m 
    for j=1:n
        if ~isnan(R(i, j))
             Esum = Esum + (R(i, j) - (mi + bi(i) + bj(j) + s(:,i)' * t(:,j)))^2 + l/2 * (bi(i)^2 + bj(j)^2 + norm(s)^2 + norm(t)^2); 
        end    
        if isnan(R(i, j))
            continue;      
        end
    end
end

fitness = Esum;
end
