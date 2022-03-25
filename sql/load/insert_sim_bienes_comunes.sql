delimiter ;
drop procedure if exists insert_sim_bienes_comunes;

delimiter //
create 
-- definer = jnavarro 
procedure insert_sim_bienes_comunes(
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

    insert into log(texto) values('insert_sim_bienes_comunes() operando...');
    commit;
    
    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        insert into log(texto) values(concat('insert into sim_participacion_bien_comun operando, comuna ', l_cod_comuna));
        commit;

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
          join sim_predio p
                 on p.id_simulacion = p_id_simulacion
                and p.rol = concat(bc.comuna_bc, bc.manzana_bc, bc.predio_bc)
                -- JCN, 23/03/2022: antes venian datos con EAC antiguos, ahora ya no
                -- and p.eac_base = bc.eac 
         where bc.comuna = l_cod_comuna;

        insert into log(texto) values(concat('insert into sim_participacion_bien_comun realizado, comuna ', l_cod_comuna));
        commit;

    end loop;
    
    close l_cur_comuna;
end;
//

delimiter ;
