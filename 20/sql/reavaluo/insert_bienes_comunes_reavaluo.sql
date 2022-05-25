use avaluo20;

delimiter ;
drop procedure if exists insert_bienes_comunes_reavaluo;

delimiter //
create 
-- definer = jnavarro 
procedure insert_bienes_comunes_reavaluo(
    p_id_simulacion int
)
modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        /*
        -- considera la definicion mas nueva, entre 11 y 12
        insert into sim_participacion_bien_comun(
               id_simulacion,
               rol_predio,
               rol_bien_comun,
               factor_prorrateo
               )
        select p_id_simulacion,
               concat(bc.comuna, bc.manzana, bc.predio),
               concat(bc.comuna_bc, bc.manzana_bc, bc.predio_bc),
               bc.factor_prorrateo
          from stg_sim_bien_comun bc
          left join stg_sim_bien_comun bc2
                on bc2.comuna = bc.comuna
               and bc2.manzana = bc.manzana
               and bc2.predio = bc.predio 
               -- and bc2.comuna_bc = bc.comuna_bc
               -- and bc2.manzana_bc = bc.manzana_bc
               -- and bc2.predio_bc = bc.predio_bc
               and bc2.eac > bc.eac
         where bc.comuna = l_cod_comuna
           and bc2.comuna is null
           and bc.eac = '14'; -- TODO: generalizar!
        */

        insert into bien_comun(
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
          join avaluo20_stage.stg_sim_bien_comun bc
                on bc.comuna = substr(p.rol, 1, 5)
               and bc.manzana = substr(p.rol, 6, 5)
               and bc.predio = substr(p.rol, 11, 5)
                -- JCN, 23/03/2022: antes venian datos con EAC antiguos, ahora ya no
                -- and bc.eac = p.eac_base
         where p.id_simulacion = p_id_simulacion
           and p.cod_comuna = l_cod_comuna;

        insert into avaluo20.log(texto) values(concat('insert into bien_comun realizado, comuna ', l_cod_comuna));
        commit;

    end loop;

    close l_cur_comuna;
end;
//

delimiter ;
