use avaluo20;

delimiter ;
drop procedure if exists cat_ins_bienes_comunes;

delimiter //
create 
-- definer = jnavarro 
procedure cat_ins_bienes_comunes(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, p_cod_comuna, 'cat_ins_bienes_comunes') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'cat_ins_bienes_comunes');

    insert into avaluo20.bien_comun(
           id_simulacion,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo
           )
    select p_id_simulacion,
           p.rol,
           concat(bc.comuna_bc, bc.manzana_bc, bc.predio_bc),
           bc.factor_prorrateo
      from avaluo20.predio p
      join avaluo20_stage.stg_bien_comun bc
            on bc.comuna = substr(p.rol, 1, 5)
           and bc.manzana = substr(p.rol, 6, 5)
           and bc.predio = substr(p.rol, 11, 5)
           and bc.eac = p.eac_base
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna;

    insert into avaluo20.log(id_simulacion, texto) 
    values(p_id_simulacion, concat('insert into avaluo20.bien_comun realizado, comuna ', p_cod_comuna));

    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'cat_ins_bienes_comunes');
end;
//

delimiter ;
