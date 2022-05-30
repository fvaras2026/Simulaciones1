use avaluo20;

delimiter ;
drop procedure if exists insert_catastro;

delimiter //
create 
-- definer = jnavarro 
procedure insert_catastro(
    p_simulacion int -- id simulacion informatica
)
modifies sql data
begin
    declare l_id_simulacion int;

    call insert_simulacion(
            p_simulacion,
            'C', -- origen: catastro
            'P', -- tipo: poblamiento
            concat('catastro simulacion ', convert(p_simulacion, char)),
            l_id_simulacion);
    insert into log(texto) values('simulacion insertada');
    commit;
    
    call insert_parametros(l_id_simulacion);
    insert into log(texto) values('parametros insertados');
    commit;

    call insert_predios(l_id_simulacion);
    insert into log(texto) values('predios insertados');
    commit;

    call insert_bienes_comunes(l_id_simulacion);
    insert into log(texto) values('bienes comunes insertados');
    commit;

    call insert_lineas(l_id_simulacion);
    insert into log(texto) values('lineas insertadas');
    commit;

    call registra_factores_predios(l_id_simulacion);
    insert into log(texto) values('factores asociados a predios');
    commit;

    call calcula_factor_exencion(l_id_simulacion);
    insert into log(texto) values('factores exencion registrados');
    commit;

    call registra_ah_predios(l_id_simulacion);
    insert into log(texto) values('area homogenea registrada');
    commit;

    call registra_bien_comun_predios(l_id_simulacion);
    insert into log(texto) values('bien comun principal registrado');
    commit;

    call registra_destino_predio_lineas(l_id_simulacion);
    insert into log(texto) values('destino predio lineas registrado');
    commit;
        
    -- insert into catastro
    insert into log(texto) values('catastro insertado');
    commit;
end;
//

delimiter ;
