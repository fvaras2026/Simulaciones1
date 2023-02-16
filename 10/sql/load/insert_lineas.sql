delimiter ;
drop procedure if exists insert_lineas;

delimiter //
create 
-- definer = jnavarro 
procedure insert_lineas(
    p_eac varchar(10)
)
modifies sql data
begin
    declare c_cod_comuna varchar(5);
    declare done int default false;
    declare cur_comuna cursor for
     select cod_comuna
       from comuna
    /*   
      where cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505');  -- Padre Hurtado
    */
     order by cod_comuna;

    declare continue handler for not found set done = true;
    
    open cur_comuna;
    read_loop: 
    loop
        
        fetch cur_comuna into c_cod_comuna;
        if done then
            leave read_loop;
        end if;

        insert into linea(
               eac,
               rol,
               eac_base,
               tipo,
               num_linea,
               ano_construccion,
               superficie,
               frente,
               fondo,
               numero_piso,
               cod_ah, -- revisar si corresponde poblar esta columna aqui
               cod_destino,
               cod_excepcion,
               factor_excepcion,
               factor_otros,
               cod_clase,
               calidad,
               cod_condicion,
               avaluo)
        select p_eac,
               concat(dec_cmn_cnp, dec_mnz_cnp, dec_prd_cnp) as rol,
               dec_cod_eac,
               case when dec_tipo_lin = 'C' then 'CO' else 'TN' end as tipo,
               dec_nro,
               dec_ano_cons,
               case when dec_tipo_lin = 'C' then if((dec_sup_vol regexp '^[0-9,.]+$') = 0, 0, dec_sup_vol) else des_sup end as superficie,
               det_frn,
               convert(det_fondo, decimal(9,0)) fondo,
               convert(dec_nro_piso, decimal(3,0)) numero_piso,
               det_cod_ah,
               dec_cod_dst,
               det_aj_cod_excep,
               det_aj_fac_excep,
               dec_cfc_otro,
               dec_cod_cls_cons,
               convert(dec_cod_cld_cons, decimal(2,0)) calidad,
               dec_cod_cnd_esp,
               dec_avaluo
          from stg_linea
         where dec_cmn_cnp = c_cod_comuna;
 
        insert into log(texto) values(concat('insert into linea realizado para comuna ', c_cod_comuna));
        commit;

    end loop;
    
    close cur_comuna;
    
    -- correcciones a archivos de entrada
    update linea set superficie = 10 where eac = '14' and rol = '053020120300131' and tipo = 'CO' and num_linea = 1;
    update linea set superficie = 15 where eac = '14' and rol = '082060007600027' and tipo = 'CO' and num_linea = 1;
    update linea set superficie = 10 where eac = '14' and rol = '151050511600482' and tipo = 'CO' and num_linea = 1;

end;
//

delimiter ;
