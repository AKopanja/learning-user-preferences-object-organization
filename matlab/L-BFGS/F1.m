function [x,Rk] = F1(R)


k = 3;
[m,n] = size(R); 

s = zeros(k,m); %s
t= zeros(k,n); %t
bi= zeros(1,m); %bi
bj = zeros(n,1);  %bj
x = [s(:); t(:); bi(:); bj(:)]; 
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

rng('default');
%num_var=length(x);
%options = gaoptimset('PopulationSize', 100, 'CrossoverFcn', @customCrossoverFcn, 'MutationFcn', @customMutationFcn);
%x1 = ga(@objectiveFcn, num_var);
options = optimoptions('fminunc','Algorithm', 'quasi-newton',HessianApproximation="lbfgs");
[x1,fval]=fminunc(@objectiveFcn,x,options);

[s, t, bi, bj] = extractParameters(x1, m, n, k)

x=x1;
Rk = zeros();

for i = 1:m
    for j=1:n
        Rk(i,j) = mi+bi(i)+bj(j)+s(:,i)'*t(:,j) ;
    end      
end 


rmse= RMSE(R,Rk)


end