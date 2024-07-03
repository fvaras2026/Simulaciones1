-- reavinf_ins_bienes_comunes: insert bienes comunes (reavaluo informatica)

insert into av30_catastro.bien_comun (
       id_catastro,
       rol_predio,
       rol_bien_comun,
       factor_prorrateo
)
select r.id_catastro,
       concat(bc.comuna, bc.manzana, bc.predio),
       concat(bc.comuna_bc, bc.manzana_bc, bc.predio_bc),
       bc.factor_prorrateo
  from av30_stage.simparbcm bc
  join av30_proceso.proceso r -- simulacion reavaluo
        on r.id = 360;

/*
use avaluo20;

delimiter ;
drop procedure if exists reavinf_ins_bienes_comunes;

delimiter //
create 
-- definer = jnavarro 
procedure reavinf_ins_bienes_comunes(
    p_id_proceso int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'reavinf_ins_bienes_comunes') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'reavinf_ins_bienes_comunes');

    insert into bien_comun(
           id_proceso,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo
           )
    select p_id_proceso,
           concat(bc.comuna, bc.manzana, bc.predio),
           concat(bc.comuna_bc, bc.manzana_bc, bc.predio_bc),
           bc.factor_prorrateo
      from avaluo20_stage.stg_sim_bien_comun bc
     where bc.comuna = p_cod_comuna;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reavinf_ins_bienes_comunes');
end;
//

delimiter ;
*/