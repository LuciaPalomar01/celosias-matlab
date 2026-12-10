clc
clear all
          
%%%%%%%%%     DATOS

betha = 30;
soportes = [1 1 1; 9 1 1]; % 1 1 porque ambos son fijos en los dos ejes

materiales = [2.1e11]; % acero, E = 210 GPa (antes ponía [2,1e11] y las barras usaban E = 2 Pa)
areas = [5.5e-3, 6e-3];

Fuerza = 1000;
elementos = [1 10 1 1 ; 10 11 1 1; 11 12 1 1 ; 12 13 1 1; 13 14 1 1; 14 15 1 1; 15 16 1 1; 16 9 1 1;
             9 8 1 1; 8 7 1 1; 7 6 1 1; 6 5 1 1; 5 4 1 1; 4 3 1 1; 3 2 1 1; 2 1 1 1;
             2 10 1 2; 2 11 1 2; 2 12 1 2; 3 12 1 2; 4 12 1 2; 4 13 1 2; 13 5 1 2; 
             6 13 1 2; 6 14 1 2; 7 14 1 2; 8 14 1 2; 8 15 1 2; 8 16 1 2];

cargas = [6 0 -Fuerza; 2 Fuerza*-sind(betha) Fuerza*cosd(betha)]; % Nodo fuerza en x fuerza en y

%material = [2.1e11 5.5e-3, 2.1e11 6e-3];
% area = material();
% materiales = material(1,1);
radio = 8;
altura = 4.5;
diametro = 16;
tolerancia = 1e-10; % error relativo del incremento de desplazamientos en Newton-Raphson

%%%%%%%%% Llamada a las funciones

% Llamo a la funcion que sirve para obtener los nodos
    nodos = SacarNodos(radio, altura);

% Llamo funcion estructural y hago la estructura de datos
    [P, D,tensiones] = structure_solver(nodos, soportes, materiales,areas, elementos, cargas);

% Llamo funcion no lineal.
    [DNL, tensionesNL, iter] = NoLineal(nodos, soportes, materiales, areas, elementos, cargas, D, P, tolerancia);

% Nodo con mayor desplazamiento
    a1 = 1:2:size(D,1);
    a2 = 2:2:size(D,1);
    [maximoDesp, ElementoMayorDesp] = max(sqrt(D(a1).^2+D(a2).^2));

    fprintf('El nodo con mayor desplazamiento es el %d, con un desplazamiento de %d \n', ElementoMayorDesp,maximoDesp);
    fprintf('\n');

% Elemento con mayor tensión
    [maxTension, ElemMaxTension] = max(tensiones);
    fprintf('El elemento con mayor tensión es el %d, con una tensión de %d \n', ElemMaxTension, maxTension);
    fprintf('\n');

% Comparación lineal / no lineal
    [maxDespNL, nodoNL] = max(sqrt(DNL(a1).^2+DNL(a2).^2));
    fprintf('Análisis no lineal: converge en %d iteraciones\n', iter);
    fprintf('El nodo con mayor desplazamiento es el %d, con un desplazamiento de %d \n', nodoNL, maxDespNL);
    fprintf('Diferencia relativa entre desplazamientos lineales y no lineales: %.2e\n', norm(DNL-D)/norm(D));
    fprintf('\n');

% Llamo a la funcion de plot (deformada no lineal)
    Funcion_plot(nodos, elementos, DNL, tensionesNL);
