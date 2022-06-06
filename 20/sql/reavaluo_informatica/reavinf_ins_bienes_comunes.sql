-- reavinf_ins_bienes_comunes: insert bienes comunes (reavaluo informatica)

use avaluo20;

delimiter ;
drop procedure if exists reavinf_ins_bienes_comunes;

delimiter //
create 
-- definer = jnavarro 
procedure reavinf_ins_bienes_comunes(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, p_cod_comuna, 'reavinf_ins_bienes_comunes') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'reavinf_ins_bienes_comunes');

    insert into bien_comun(
           id_simulacion,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo
           )
    select p_id_simulacion,
           concat(bc.comuna, bc.manzana, bc.predio),
           concat(bc.comuna_bc, bc.manzana_bc, bc.predio_bc),
           bc.factor_prorrateo
      from avaluo20_stage.stg_sim_bien_comun bc
     where bc.comuna = p_cod_comuna;

    insert into avaluo20.log(texto) values(concat('insert into avaluo20.bien_comun realizado, comuna ', p_cod_comuna));

    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'reavinf_ins_bienes_comunes');
end;
//

delimiter ;
