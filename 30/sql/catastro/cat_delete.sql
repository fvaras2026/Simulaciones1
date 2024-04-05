use avaluo30;

delimiter ;
drop procedure if exists avaluo30.cat_delete;

delimiter //
create 
-- definer = jnavarro
procedure cat_delete(
    p_id_catastro int
) modifies sql data
begin
    delete from av30_catastro.cuota 
     where id_catastro_cuota in 
               (select id
                  from av30_catastro.catastro_cuota
                 where id_catastro = p_id_catastro);

    delete from av30_catastro.cuota_sag
     where id_catastro_cuota_sag in 
               (select id
                  from av30_catastro.catastro_cuota_sag
                 where id_catastro = p_id_catastro);

    delete from av30_catastro.catastro_cuota     where id_catastro = p_id_catastro;
    delete from av30_catastro.catastro_cuota_sag where id_catastro = p_id_catastro;
    delete from av30_catastro.bien_comun         where id_catastro = p_id_catastro;
    delete from av30_catastro.linea              where id_catastro = p_id_catastro;
    delete from av30_catastro.predio_exencion    where id_catastro = p_id_catastro;
    delete from av30_catastro_ext.predio         where id_catastro = p_id_catastro;
    delete from av30_catastro.predio             where id_catastro = p_id_catastro;
    delete from av30_catastro.catastro           where id          = p_id_catastro;

    commit;
end;
//

delimiter ;
