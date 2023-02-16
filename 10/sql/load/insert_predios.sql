delimiter ;
drop procedure if exists insert_predios;

delimiter //
create 
-- definer = jnavarro 
procedure insert_predios(
    p_eac varchar(10)
)
modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      /* where cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505')   -- Padre Hurtado */
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
    open l_cur_comuna;
    read_loop: loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        -- insert into predio
        insert into predio(
               rol,
               cod_comuna,
               manzana,
               num_predio) -- pendiente direccion
        select concat(de_cmn_cnp, de_mnz_cnp, de_prd_cnp) as rol,
               de_cmn_cnp,
               de_mnz_cnp,
               de_prd_cnp
          from stg_predio
         where de_cmn_cnp = l_cod_comuna;
 
        insert into log(texto) values(concat('insert into predio realizado para comuna ', l_cod_comuna));
        commit;

        -- insert into predio_eac
        insert into predio_eac(
               eac,
               rol,

               tipo,
               tiene_bien_comun,

               eac_base,
               cod_destino,
               cod_ubicacion,
               superficie,
               -- anulacion_sobretasa, -- pendiente
               -- esta_abandonado,
               
               anulacion_sobretasa,
               tipo_abandono,
               inicio_sobretasa,
               fin_sobretasa,

               ano_vigencia_desde,
               ano_vigencia_hasta,
               piso_maximo,
               cod_exencion1,
               ano_exencion1,
               cod_exencion2,
               ano_exencion2,
               otro,
               avaluo_terreno,
               avaluo_construccion,
               avaluo_total_anterior,
               avaluo_exento_anterior,
               avaluo_global)
        select p_eac,
               -- concat(de_cmn_cnp, de_mnz_cnp, de_prd_cnp) as rol,
               rol,

               case when de_ind_es_bcm    = 'S' then 'BC'
                    when de_ind_prd_padre = 'S' then 'RP'
                    when de_eac_padre <> '00'   then 'PA'
                    else 'RI' 
               end,
               case when de_ind_tiene_bcm = 'S' then 1 
                    else null 
               end,

               de_cod_eac,
               de_cod_dst,
               de_ubc,
               de_sup_terreno,
               
               de_tip_anul_sobret,
               de_ind_abandono,
               de_per_ini_stasa,
               de_ia_per_term,
               
               nullif(ano_vigencia_desde, 0),
               nullif(ano_vigencia_hasta, 0),
               de_piso_max,
               nullif(de_cod_exen_1, '000') de_cod_exen_1,
               nullif(de_ano_ter_exen_1, 0) de_ano_ter_exen_1,
               nullif(de_cod_exen_2, '000') de_cod_exen_2,
               nullif(de_ano_ter_exen_2, 0) de_ano_ter_exen_2,
               de_otro,
               coalesce(de_mon_avl_ter, 0),
               coalesce(de_mon_avl_con, 0),
               coalesce(de_mon_avl_tot, 0),
               coalesce(de_mon_avl_exe, 0),
               coalesce(de_mon_avl_glo, 0)
          from stg_predio
         where de_cmn_cnp = l_cod_comuna;

        insert into log(texto) values(concat('insert into predio_eac realizado ', l_cod_comuna));
        commit;

        insert into predio_compuesto(eac, rol_predio, rol_parte)
        select p.eac,
               s.de_rol_cnp_padre,
               p.rol
          from predio_eac p
          join stg_predio s
                on p.rol = concat(s.de_cmn_cnp, s.de_mnz_cnp, s.de_prd_cnp)
         where s.de_rol_cnp_padre != '000000000000000'
               and s.de_cmn_cnp = l_cod_comuna;

        insert into log(texto) values(concat('insert into predio_compuesto realizado ', l_cod_comuna));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(texto) values('insert_predios() realizado');
    commit;
end;
//

delimiter ;
