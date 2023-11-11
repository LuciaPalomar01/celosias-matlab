function [nodos]= SacarNodos (radio, altura)

    
    longBase = sqrt(radio^2-altura^2);
    
    x_base   = linspace(-longBase,longBase,9); % Divide la base entre los 9 nodos
    y_base   = altura*ones(1,9);
    
    x_arco = x_base(2:end-1);
    y_arco = sqrt(radio^2-x_arco.^2);


   %Nodos base 9 nodos
   NnodBase = size(x_base,2);
   nodosBase = zeros(NnodBase,2);
   for i=1 : NnodBase
       nodosBase(i,1) = x_base(i);
       nodosBase(i,2) = y_base(i);
   end

   %Nodos arco 7 nodos
   NnodArco = size(x_arco,2);
   nodosArco = zeros(NnodArco,2);
   for i=1 : NnodArco
       nodosArco(i,1) = x_arco(i);
       nodosArco(i,2) = y_arco(i);
   end

   % NODOS
   nodos = zeros(16,2);
   nodos = [nodosBase; nodosArco];
end