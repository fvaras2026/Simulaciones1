delimiter ;
drop procedure if exists insert_sim_predios_parte;

delimiter //
create 
-- definer = jnavarro 
procedure insert_sim_predios_parte(
    p_id_simulacion int
)
modifies sql data
begin
    insert into sim_predio_compuesto(id_simulacion, rol_predio, rol_parte)
    select p_id_simulacion,
           s.de_rol_cnp_padre,
           concat(s.de_cmn_cnp, s.de_mnz_cnp, s.de_prd_cnp)
      from stg_predio s
     where s.de_rol_cnp_padre != '000000000000000';

    insert into log(texto) values(concat('insert into sim_predios_parte realizado'));
    commit;
end;
//

delimiter ;
