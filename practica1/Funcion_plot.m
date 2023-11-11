function Funcion_plot (nodos, elementos, D, tensiones)

colormap("autumn")

lista_colores = colormap;

Nele = size(elementos,1);
colores = zeros(size(tensiones,1),3);

tens_min = min(tensiones);
tens_max = max(tensiones);
valor_T = linspace(tens_min, tens_max, size(lista_colores,1));

for i = 1:Nele
    
    valor = tensiones(i);
    
    valor_R = interp1(valor_T,lista_colores(:,1),valor);
    valor_G = interp1(valor_T,lista_colores(:,2),valor);
    valor_B = interp1(valor_T,lista_colores(:,3),valor);

    colores(i,:) = [valor_R, valor_G, valor_B ];

end



figure(1),clf
hold all
d_mod = D * 0.9e-6;

for e = 1: size(elementos,1)

    nodo1 = elementos(e,1);
    nodo2 = elementos(e,2);

    xi = nodos(nodo1, 1);
    yi = nodos(nodo1, 2);
    xj = nodos(nodo2, 1);
    yj = nodos(nodo2, 2);

    plot([xi,xj],[yi,yj],'ko--','MarkerFaceColor', 'w', 'LineWidth',1)


    % % % Deformafa

   gdl_nodoi_x = nodo1 * 2-1;
   gdl_nodoi_y = nodo1 * 2;


    xi_def = nodos(nodo1, 1) + d_mod(gdl_nodoi_x);
    yi_def = nodos(nodo1, 2) + d_mod(gdl_nodoi_y);

    gdl_nodoj_x = nodo2 *2-1;
    gdl_nodoj_y = nodo2 *2;

    xj_def = nodos(nodo2, 1)  +  d_mod(gdl_nodoj_x);
    yj_def = nodos(nodo2, 2)  +  d_mod(gdl_nodoj_y);

    tension_color = colores(e, :);

    plot([xi_def,xj_def], [yi_def,yj_def], 'ko-', 'Color', tension_color, 'MarkerFaceColor', 'w', 'LineWidth', 2);

end

box on
axis equal
axis padded
grid on

xlabel('Coordenada X ')
ylabel('Coordenada Y ')