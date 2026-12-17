% function [s,t,bi,bj] = extractParameters(x1,m,n,k)
% 
% [z,~]= size(x1);
% s1 = zeros(k*m, 1);
% t1= zeros(k*n, 1);
% bi1 = zeros(m, 1);
% bj1 = zeros(n, 1); 
% %E1=zeros();
% 
% for j= 1:(k*m)
%     s1(j)=x1(j);
% end    
% s= reshape(s1,k,m); 
% 
% for j= (k*m+1):(k*m+k*n)  
%     t1(j-k*m)=x1(j);
% end    
% t= reshape(t1,k,n);
% 
% for j= (k*m+k*n+1):(k*m+k*n+m)   
%     bi1(j-(k*m+k*n))=x1(j);
% end    
% bi= reshape(bi1,1,m);
% 
% 
% for j=(k*m+k*n+m+1):z    
%    bj1(j-(k*m+k*n+m))=x1(j);
% end    
% bj= reshape(bj1,n,1);
% 
% 
% end
function [s,t,bi,bj] = extractParameters(x1,m,n,k)

[z,~]= size(x1);
s1 = zeros();
t1= zeros();
bi1 = zeros();
bj1 = zeros(); 

for j= 1:(k*m)
    s1(j,1)=x1(j,1);
end    
s= reshape(s1,k,m); 

for j= (k*m+1):(k*m+k*n)  
    t1(j-k*m,1)=x1(j,1);
end    
t= reshape(t1,k,n);

for j= (k*m+k*n+1):(k*m+k*n+m)   
    bi1(j-(k*m+k*n),1)=x1(j,1);
end    
bi= reshape(bi1,1,m);


for j=(k*m+k*n+m+1):z    
   bj1(j-(k*m+k*n+m),1)=x1(j,1);
end    
bj= reshape(bj1,n,1);

end

