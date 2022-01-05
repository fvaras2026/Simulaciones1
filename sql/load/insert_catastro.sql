delimiter ;
drop procedure if exists inesrt_catastro;

delimiter //
create 
-- definer = jnavarro 
procedure insert_catastro(
    p_eac varchar(10)
)
modifies sql data
begin
    -- delete from linea;
    truncate table linea;
    insert into log(texto) values('tabla ''linea'' reinicializada');
    commit;

    -- delete from participacion_bien_comun;
    truncate table participacion_bien_comun;
    insert into log(texto) values('tabla ''participacion_bien_comun'' reinicializada');
    commit;

    -- delete from predio_compuesto;
    truncate table predio_compuesto;
    insert into log(texto) values('tabla ''predio_compuesto'' reinicializada');
    commit;

    -- delete from propiedad;
    truncate table propiedad;
    insert into log(texto) values('tabla ''propiedad'' reinicializada');
    commit;

    delete from predio_eac;
    insert into log(texto) values('tabla ''predio_eac'' reinicializada');
    commit;

    delete from predio;
    insert into log(texto) values('tabla ''predio'' reinicializada');
    insert into log(texto) values('catastro eliminado');
    commit;

    call insert_predios(p_eac);
    insert into log(texto) values('predios insertados');
    commit;

    call insert_bienes_comunes(p_eac);
    insert into log(texto) values('bienes comunes insertados');
    commit;

    call update_predios(p_eac);
    insert into log(texto) values('predios actualizados');
    commit;

    call insert_lineas(p_eac);
    insert into log(texto) values('lineas insertadas');
    commit;

    -- insert into catastro
    insert into log(texto) values('catastro cargado');
    commit;
end;
//

delimiter ;
