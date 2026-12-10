function [P,D,tensiones] = structure_solver(nodos,soportes, materiales, areas, elementos, cargas)



    % Matriz de rigidez estructural
        s1=size(nodos,1)*2;
        S = zeros(s1);
    
        Ngdl = size(nodos,1)*2;
    
    for i=1 : length(elementos)
    
        nodo_i = elementos(i,1);
        nodo_j = elementos(i,2);
    
        xi = nodos(nodo_i,1);
        yi = nodos(nodo_i,2);
        xj = nodos(nodo_j,1);
        yj = nodos(nodo_j,2);
        %fprintf('Posición nodos del elemento %.i: Nodo %d (%d,%d) - Nodo %d (%d,%d) \n', i, nodo_i, xi, yi, nodo_j, xj, yj);
    
        % Saco la longitud del elemento
        L = sqrt(((xj-xi)^2)+((yj-yi)^2));
        
        % Saco el ángulo 
        th = atan2d(yj-yi, xj-xi); % atan2d conserva el signo del ángulo (acosd solo da 0-180º)
        
        % Matriz de rigidez local
        material = elementos(i,3);
        area = elementos(i,4);
        k(:,:,i) = materiales(material)*areas(area)/L*[ 1 0 -1 0; 0 0  0 0; -1 0  1 0; 0 0  0 0 ];
    
        % Matriz de giro
         T0 =  [ cosd(th) sind(th); 
           -sind(th) cosd(th) ];
         T = [T0 zeros(2); zeros(2) T0];
        % disp(T);
    
        % Matriz de rigidez global
        K(:,:,i) = T'*k(:,:,i)*T;
    
        S([elementos(i,1)*2-1, elementos(i,1)*2, elementos(i,2)*2-1, elementos(i,2)*2], [elementos(i,1)*2-1, elementos(i,1)*2, elementos(i,2)*2-1, elementos(i,2)*2]) = S([elementos(i,1)*2-1, elementos(i,1)*2, elementos(i,2)*2-1, elementos(i,2)*2], [elementos(i,1)*2-1, elementos(i,1)*2, elementos(i,2)*2-1, elementos(i,2)*2]) + K(:,:,i);
    
    end
    
    fprintf('\n')
    %disp(S);
    
    % Sistema final
    % P = S * d
    
    gdl_p = [];
    gdl_d = [];
    d=1;
    p=1;
    
    for i=1 : size(nodos,1)
        es_soporte = 1; % Si es soporte entra directamente en el if de abajo para meter sus valores en el vector de fuerzas (p)
    
        for j=1 : size(soportes,1)
    
            if(i==soportes(j,1)) 
    
                es_soporte = 0; % cambio el valor para que no entre luego en el if ya que este nodo no es un soporte 
    
                if(soportes(j,2)==1)
                    gdl_d(d) = (i*2)-1;
                    d=d+1;
                elseif (soportes(j,2)==0)
                    gdl_p(p) = (i*2)-1;
                    p=p+1;
                end
    
                if(soportes(j,3)==1)
                    gdl_d(d) = i*2;
                    d=d+1;
    
                elseif(soportes(j,3)==0)
                    gdl_p(p) = i*2;
                    p=p+1;
                    
                end
    
            end
    
        end
        
        if(es_soporte == 1) %Esto se hace para los que sabemos que tienen un punto fijo, si tiene punto fijo van siempre a vector de fuerzas
            gdl_p(p) = (i*2)-1 ;
            p=p+1;
            gdl_p(p) = i*2;
            p= p+1;
        end
    end
    
    %disp (gdl_p);
    %disp (gdl_d);
    
    Sdd = S(gdl_d,gdl_d);
    Sdp = S(gdl_d,gdl_p);
    Spd = S(gdl_p,gdl_d);
    Spp = S(gdl_p,gdl_p);
    
    %disp (Sdd);
    %disp (Sdp);
    %disp (Spd);
    %disp (Spp);
    
    % Saco Pp ya que conozco las fuerzas ejercidas en algunos puntos
    
    Pp = [];
    a=1;
    
    %cargas = [12 0 -1000; 16 1000*-sind(betha) 1000*cosd(betha)]
    
    P = zeros(Ngdl,1);
    for i = 1 :size(cargas,1)
        % gdlx = cargas(i,1)*2-1;
        % Px   = cargas(i,2);
        % P(gdlx) = Px;
        % gdly = cargas(i,1)*2;
        % Py   = cargas(i,3);
        % P(gdly) = Py;
        P(cargas(i,1)*2-1) = cargas(i,2);
        P(cargas(i,1)*2) = cargas(i,3);
    end
    Pp = P(gdl_p);
    %disp (Pp);
    
    % Saco Dd ya que conzco los desplazamientos de los soportes.       
    Dd = []; 
    
    for i=1 : size(gdl_d,2)
        Dd(i) = 0;
    end
    %disp(Dd);
    
    Dp = [];
    Pd = [];
    
    %%%%%%%%%%% FUNCIONES
    %Pp = Spp * Dp + Spd * Dd;
    %Dp = inv(Spp)* Pp ;
    %%%%%%%
    
    Dp= Spp\(Pp-Spd*Dd');
    %disp (Dp);
    
    Pd = Sdp * Dp + Sdd* Dd';
    %disp (Pd);
    
    D = zeros(Ngdl,1);
    
    D(gdl_p)= Dp;
    D(gdl_d)= Dd;
    %disp(D);

    tensiones = [];
    
    for i=1 : length(elementos)
    
        nodo_i = elementos(i,1);
        nodo_j = elementos(i,2);
        xi = nodos(nodo_i,1);
        yi = nodos(nodo_i,2);
        xj = nodos(nodo_j,1);
        yj = nodos(nodo_j,2);
        % Saco la longitud del elemento
        L = sqrt(((xj-xi)^2)+((yj-yi)^2));
        % Saco el ángulo 
        th = atan2d(yj-yi, xj-xi);
        % Matriz de giro
        T0 =  [ cosd(th) sind(th); 
           -sind(th) cosd(th) ];
        T = [T0 zeros(2); zeros(2) T0];
    
        %Saco V
            pos1 = nodo_i*2;
            pos2 = nodo_i*2-1;
            pos3 = nodo_j*2;
            pos4 = nodo_j*2-1;
            v1 = D(pos1);
            v2 = D(pos2);
            v3 = D(pos4);
            v4 = D(pos3);

        V = [v2,v1,v3,v4]'; % [ux_i uy_i ux_j uy_j]
        u = T * V;
        Q = k(:,:,i)*u;
        tension = Q(3)/areas(elementos(i,4));

        tensiones(i) = tension;    
    
    end

    


    data = struct;

    data.nodos = nodos;
    data.soportes = soportes;
    data.materiales = materiales;
    data.areas = areas;
    data.elementos = elementos;
    data.cargas = cargas;


end
