delimiter ;
drop procedure if exists carga_catastro;

delimiter //
create 
-- definer = jnavarro 
procedure carga_catastro()
modifies sql data
begin
    delete from linea;
    insert into log(texto) values('tabla ''linea'' reinicializada');
    commit;

    delete from participacion_bien_comun;
    insert into log(texto) values('tabla ''participacion_bien_comun'' reinicializada');
    commit;

    delete from predio_compuesto;
    insert into log(texto) values('tabla ''predio_compuesto'' reinicializada');
    commit;

    delete from propiedad;
    insert into log(texto) values('tabla ''propiedad'' reinicializada');
    commit;

    delete from predio_eac;
    insert into log(texto) values('tabla ''predio_eac'' reinicializada');
    commit;

    delete from predio;
    insert into log(texto) values('tabla ''predio'' reinicializada');
    insert into log(texto) values('catastro eliminado');
    commit;

    call insert_predios;

    -- insert into catastro
    insert into log(texto) values('catastro cargado');
    commit;
end;
//

delimiter ;
