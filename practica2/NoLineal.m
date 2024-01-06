function [DNL] = NoLineal(nodos, soportes, materiales, areas, elementos, cargas, D, P, tolerancia)

        s1=size(nodos,1)*2;
        SNL = zeros(s1);
        DNL = zeros(s1,1);
        %DN = zeros(s1,1);

  while tolerancia > DNL
     for i=1 : length(elementos)

        nodo_i = elementos(i,1);
        nodo_j = elementos(i,2);
    
        xiNL = nodos(nodo_i,1);
        xjNL = nodos(nodo_i,2);
        yiNL = nodos(nodo_j,1);
        yjNL = nodos(nodo_j,2);

        % Saco la longitud del elemento
        L_i=sqrt((yiNL-xiNL)^2+(yjNL-xjNL)^2);
        L_f=sqrt((yiNL-xiNL)^2+(yjNL-xjNL)^2);

        % Saco el ángulo 
        theta2_c=acosd((yiNL-xiNL)/L_f);
        cX=cosd(theta2_c);
        theta2_s=asind((yjNL-xjNL)/L_f);
        cY=sind(theta2_s);

        E = elementos(i,3);
        A = elementos(i,4);

        u = L_f-L_i;
        Q = (E*A/L_f) * u;

        %Cargas globales
        F = [-cX -cY cX cY]*Q;

        % Matriz de rigidez local
        KTangen (:,:,i) = Kt(E, A, L_f, Q, cX, cY);

        SNL([elementos(i,1)*2-1, elementos(i,1)*2, elementos(i,2)*2-1, elementos(i,2)*2], [elementos(i,1)*2-1, elementos(i,1)*2, elementos(i,2)*2-1, elementos(i,2)*2]) = SNL([elementos(i,1)*2-1, elementos(i,1)*2, elementos(i,2)*2-1, elementos(i,2)*2], [elementos(i,1)*2-1, elementos(i,1)*2, elementos(i,2)*2-1, elementos(i,2)*2]) + KTangen(:,:,i);

        %disp(SNL); % matriz
        AU = P - F;
        % disp(AU); % matriz
        Ad = SNL\AU;
        %disp(Ad); % matriz

        tol_result = sqrt()
     end %FOR
     DN = DN + Ad;
  end %WHILE
  DNL = DN;
end %FUNCION




%% APENDICE

% Matriz de rigidez tangencial

function Ktangente = Kt (E, A, L_f, Q, cX, cY)
    
    Ktangente=E*A/L_f*[cX^2 cX*cY -cX^2 -cX*cY;
                    cX*cY cY^2 -cX*cY -cY^2;
                    -cX^2 -cX*cY cX^2 cX*cY;
                    -cX*cY -cY^2 cX*cY cY^2]+ ...
            Q/L_f * [-cY^2 cX*cY cY^2 -cX*cY;
                    cX*cY -cX^2 -cX*cY cX^2;
                    cY^2 -cX*cY -cY^2 cX*cY;
                    -cX*cY cX^2 cX*cY -cX^2];

end