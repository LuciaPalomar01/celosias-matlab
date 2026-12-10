function [DNL, tensionesNL, iter] = NoLineal(nodos, soportes, materiales, areas, elementos, cargas, D, P, tolerancia)
% Análisis no lineal geométrico de la celosía por Newton-Raphson.
% Parte de la solución lineal D y en cada iteración:
%   1) calcula, con la geometría deformada, el axil Q de cada barra y el
%      vector de fuerzas internas f(d),
%   2) ensambla la matriz de rigidez tangente estructural St con Kt,
%   3) resuelve St * Ad = P - f(d) en los grados de libertad libres,
% hasta que el incremento relativo de desplazamientos es menor que la tolerancia.

    Ngdl = size(nodos,1)*2;

    % Grados de libertad restringidos por los apoyos (columna 2: x, columna 3: y)
    gdl_d = [];
    for j = 1:size(soportes,1)
        n = soportes(j,1);
        if soportes(j,2) == 1, gdl_d(end+1) = 2*n-1; end
        if soportes(j,3) == 1, gdl_d(end+1) = 2*n;   end
    end
    gdl_p = setdiff(1:Ngdl, gdl_d);

    DNL = D;            % punto de partida: solución lineal
    maxIter = 50;

    for iter = 1:maxIter

        SNL = zeros(Ngdl);
        f   = zeros(Ngdl,1);
        tensionesNL = zeros(1,size(elementos,1));

        for i = 1:size(elementos,1)

            nodo_i = elementos(i,1);
            nodo_j = elementos(i,2);
            gdl = [nodo_i*2-1, nodo_i*2, nodo_j*2-1, nodo_j*2];

            % Geometría inicial
            xi = nodos(nodo_i,1);  yi = nodos(nodo_i,2);
            xj = nodos(nodo_j,1);  yj = nodos(nodo_j,2);
            L_i = sqrt((xj-xi)^2 + (yj-yi)^2);

            % Geometría deformada
            xiNL = xi + DNL(gdl(1));  yiNL = yi + DNL(gdl(2));
            xjNL = xj + DNL(gdl(3));  yjNL = yj + DNL(gdl(4));
            L_f = sqrt((xjNL-xiNL)^2 + (yjNL-yiNL)^2);

            % Cosenos directores en la posición deformada
            cX = (xjNL-xiNL)/L_f;
            cY = (yjNL-yiNL)/L_f;

            E = materiales(elementos(i,3));
            A = areas(elementos(i,4));

            % Acortamiento y axil (positivo a compresión, como en el capítulo 6)
            u = L_i - L_f;
            Q = (E*A/L_i) * u;
            tensionesNL(i) = -Q/A;   % tensión con el mismo criterio que el lineal (+ tracción)

            % Fuerzas internas en coordenadas globales: F = T' * Q
            f(gdl) = f(gdl) + [cX; cY; -cX; -cY] * Q;

            % Matriz de rigidez tangente de la barra y ensamblaje
            SNL(gdl,gdl) = SNL(gdl,gdl) + Kt(E, A, L_i, Q, cX, cY, L_f);
        end

        % Desequilibrio y corrección en los grados de libertad libres
        AU = P - f;
        Ad = SNL(gdl_p,gdl_p) \ AU(gdl_p);
        DNL(gdl_p) = DNL(gdl_p) + Ad;

        tol_result = norm(Ad) / norm(DNL(gdl_p));
        if tol_result < tolerancia
            break
        end
    end

    if tol_result >= tolerancia
        warning('NoLineal: no ha convergido en %d iteraciones (error %.2e)', maxIter, tol_result);
    end
end %FUNCION




%% APENDICE

% Matriz de rigidez tangencial

function Ktangente = Kt (E, A, L, Q, cX, cY, L_f)
    % Kt = (EA/L) T'T + Q g,  con g dividido entre la longitud deformada L_f
    
    Ktangente=E*A/L*[cX^2 cX*cY -cX^2 -cX*cY;
                    cX*cY cY^2 -cX*cY -cY^2;
                    -cX^2 -cX*cY cX^2 cX*cY;
                    -cX*cY -cY^2 cX*cY cY^2]+ ...
            Q/L_f * [-cY^2 cX*cY cY^2 -cX*cY;
                    cX*cY -cX^2 -cX*cY cX^2;
                    cY^2 -cX*cY -cY^2 cX*cY;
                    -cX*cY cX^2 cX*cY -cX^2];

end