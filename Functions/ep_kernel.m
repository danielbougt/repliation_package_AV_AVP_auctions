function ep=ep_kernel(x)
    
        ep=3/4.*(1-x.^2).*(abs(x) <= 1);
   
end