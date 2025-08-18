use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_avaluo_terreno;
drop procedure if exists avaluo30.calcula_avaluo_terreno_pais;
drop procedure if exists avaluo30.calcula_avaluo_terreno_todo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_terreno_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call calcula_avaluo_terreno(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_avaluo_terreno(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_terreno') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_terreno');

    -- TODO: sacar la inflacion a un query separado,
    --       como se hace en la construccion
    insert into av30_simulacion.linea_terreno(
           id_proceso,
           rol,
           num_linea,

           -- factores terreno
           factor_ah,
           factor_altura,
           factor_corrector_terreno,
           factor_excepcion,
           factor_frente_fondo,
           factor_guia_terreno,
           factor_superficie,
           
           -- avaluo
           valor_unitario)

    select s.id,
           lin.rol,
           lin.num_linea,

           -- aho.factor as factor_ah,
           1 as factor_ah, -- pendiente reponer factores AH
           lin.factor_altura,
           case when coalesce(lin.factor_excepcion, 1) > 1 
                then coalesce(lin.factor_altura, 1) * coalesce(lin.factor_excepcion, 1)
                -- peticion de Maria Jose el 11/08/2025
                when coalesce(fsu.factor, 1) > 1
                then coalesce(lin.factor_altura, 1) * coalesce(lin.factor_excepcion, 1) * coalesce(fff.factor, 1) * coalesce(fsu.factor, 1)
                -- hasta aqui el caso nuevo, 11/08/2025
                else coalesce(lin.factor_altura, 1) * least(coalesce(lin.factor_excepcion, 1), 
                                                            coalesce(fff.factor, 1) 
                                                            * coalesce(fsu.factor, 1))
           end as factor_corrector_terreno,
           lin.factor_excepcion,
           fff.factor as factor_frente_fondo,
           lin.factor_guia_terreno,
           fsu.factor as factor_superficie,

           -- solo soportamos montos en $
           -- case when s.tipo_moneda_terreno = 'UF' then aho.valor_uf * s.monto_uf else aho.valor_pesos end
           -- aho.valor_pesos
           round(
               coalesce(case when pp.es_simulacion0 = 0 or pp.usa_valores_indicados = 1 then vah.valor else vs0.valor end, 0)
                   -- * coalesce(aho.factor, 1) -- pendiente reponer factor AH
                   * coalesce(pp.factor_terreno, 1)
                   * coalesce(cam.factor_actualizacion, 1)   -- ajuste hacia adelante
                   / coalesce(camd.factor_actualizacion, 1)  -- ajuste hacia atras
             ) as valor_unitario

      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.tipo <> 'RP'
           and pre.cod_comuna = p_cod_comuna 
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = pre.rol
           and lic.tipo_terreno = 1
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.rol = pre.rol
           and lin.tipo = lic.tipo
           and lin.num_linea = lic.num_linea
      /*
      join av30_param_terreno.area_homogenea aho
            on aho.id_proceso = s.id
           and aho.cod_comuna = pre.cod_comuna 
           and aho.cod_ah = lin.cod_ah
      */
      join av30_proceso.param_compuesto vte
            on vte.id = s.id_param_valor_terreno
      left join av30_param_terreno.valor_terreno vah
            on vah.id_param = s.id_param_valor_terreno
           and vah.cod_comuna = p_cod_comuna
           and vah.cod_ah = lin.cod_ah
      -- se incorpora lo siguiente para simulacion 0,
      -- en duro, para no afectar estructura de datos
      -- por caso particular
      -- TODO: lo que habria que hacer, tanto en terreno como en construccion,
      --       es tomar los datos de tablas definitivas, en caso de sim 0
      --       (a la manera de las tasas)
      left join av30_proceso.valor_terreno_eac vs0
            on vs0.eac = pre.eac_base
           and vs0.cod_comuna = p_cod_comuna
           and vs0.cod_ah = lin.cod_ah
      join av30_proceso.eac e
            on e.eac = case when pp.es_simulacion0 = 0 or pp.usa_valores_indicados = 1
                            then s.eac
                            else pre.eac_base
                       end
      left join av30_simulacion.linea_factor fff
            on fff.id_proceso = s.id
           and fff.rol = pre.rol
           and fff.tipo = lic.tipo
           and fff.num_linea = lic.num_linea
           and fff.cod_factor = 'FREFO'
      left join av30_simulacion.linea_factor fsu
            on fsu.id_proceso = s.id
           and fsu.rol = pre.rol
           and fsu.tipo = lic.tipo
           and fsu.num_linea = lic.num_linea
           and fsu.cod_factor = 'SUPER'
      -- actualizacion valor a moneda EAC
      left join av30_general.cambio_moneda cam
            -- on cam.moneda1 = s.moneda_terreno
            on cam.moneda1 = vte.moneda_montos
           and cam.moneda2 = e.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = e.moneda
           -- and camd.moneda2 = s.moneda_terreno
           and camd.moneda2 = vte.moneda_montos
     where s.id = p_id_proceso;

    insert into av30_simulacion.linea_avaluo(
           id_proceso,
           rol,
           tipo,
           num_linea,
           superficie,

           -- avaluo
           valor_unitario,
           -- avaluo_calc,
           factor_actualizacion,
           avaluo)

    select s.id,
           lin.rol,
           lin.tipo,
           lin.num_linea,
           lic.superficie,

           -- avaluo
           lit.valor_unitario,
           coalesce(cam.factor_actualizacion, 1)     -- ajuste hacia adelante
           / coalesce(camd.factor_actualizacion, 1), -- ajuste hacia atras
           round(
               lit.valor_unitario
               -- solo soportamos montos en $
               -- * case when s.tipo_moneda_terreno = 'UF' then s.monto_uf else 1 end
               * lic.superficie 
               * coalesce(lit.factor_guia_terreno, 1)
               * coalesce(lit.factor_corrector_terreno, 1)
               )

      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.cod_comuna = p_cod_comuna 
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = pre.rol
           and lic.tipo_terreno = 1
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.rol = pre.rol
           and lin.tipo = lic.tipo
           and lin.num_linea = lic.num_linea
      join av30_simulacion.linea_terreno lit
            on lit.id_proceso = s.id
           and lit.rol = pre.rol
           and lit.num_linea = lic.num_linea

      -- actualizacion valor a moneda EAC
      join av30_proceso.param_compuesto vte
            on vte.id = s.id_param_valor_terreno
      join av30_proceso.eac e
            on e.eac = case when pp.es_simulacion0 = 0
                            then s.eac
                            else pre.eac_base
                       end
      left join av30_general.cambio_moneda cam
            -- on cam.moneda1 = s.moneda_terreno
            on cam.moneda1 = vte.moneda_montos
           and cam.moneda2 = e.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = e.moneda
           -- and camd.moneda2 = s.moneda_terreno
           and camd.moneda2 = vte.moneda_montos
           
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_terreno');
end;
//

create 
-- definer = jnavarro 
procedure calcula_avaluo_terreno_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    -- TODO: sacar la inflacion a un query separado,
    --       como se hace en la construccion
    insert into av30_simulacion.linea_terreno(
           id_proceso,
           rol,
           num_linea,

           -- factores terreno
           factor_ah,
           factor_altura,
           factor_corrector_terreno,
           factor_excepcion,
           factor_frente_fondo,
           factor_guia_terreno,
           factor_superficie,
           
           -- avaluo
           valor_unitario)

    select s.id,
           lin.rol,
           lin.num_linea,

           -- aho.factor as factor_ah,
           1 as factor_ah, -- pendiente reponer factores AH
           lin.factor_altura,
           case when coalesce(lin.factor_excepcion, 1) > 1 
                then coalesce(lin.factor_altura, 1) * coalesce(lin.factor_excepcion, 1)
                else coalesce(lin.factor_altura, 1) * least(coalesce(lin.factor_excepcion, 1), 
                                                            coalesce(fff.factor, 1) 
                                                            * coalesce(fsu.factor, 1))
           end as factor_corrector_terreno,
           lin.factor_excepcion,
           fff.factor as factor_frente_fondo,
           lin.factor_guia_terreno,
           fsu.factor as factor_superficie,

           -- solo soportamos montos en $
           -- case when s.tipo_moneda_terreno = 'UF' then aho.valor_uf * s.monto_uf else aho.valor_pesos end
           -- aho.valor_pesos
           round(
               coalesce(case when pp.es_simulacion0 = 0 or pp.usa_valores_indicados = 1 then vah.valor else vs0.valor end, 0)
                   -- * coalesce(aho.factor, 1) -- pendiente reponer factor AH
                   * coalesce(pp.factor_terreno, 1)
                   * coalesce(cam.factor_actualizacion, 1)   -- ajuste hacia adelante
                   / coalesce(camd.factor_actualizacion, 1)  -- ajuste hacia atras
             ) as valor_unitario

      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.tipo <> 'RP'
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = pre.rol
           and lic.tipo_terreno = 1
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.rol = pre.rol
           and lin.tipo = lic.tipo
           and lin.num_linea = lic.num_linea
      join av30_proceso.param_compuesto vte
            on vte.id = s.id_param_valor_terreno
      left join av30_param_terreno.valor_terreno vah
            on vah.id_param = s.id_param_valor_terreno
           and vah.cod_comuna = pre.cod_comuna
           and vah.cod_ah = lin.cod_ah
      -- se incorpora lo siguiente para simulacion 0,
      -- en duro, para no afectar estructura de datos
      -- por caso particular
      -- TODO: lo que habria que hacer, tanto en terreno como en construccion,
      --       es tomar los datos de tablas definitivas, en caso de sim 0
      --       (a la manera de las tasas)
      left join av30_proceso.valor_terreno_eac vs0
            on vs0.eac = pre.eac_base
           and vs0.cod_comuna = pre.cod_comuna
           and vs0.cod_ah = lin.cod_ah
      join av30_proceso.eac e
            on e.eac = case when pp.es_simulacion0 = 0 or pp.usa_valores_indicados = 1
                            then s.eac
                            else pre.eac_base
                       end
      left join av30_simulacion.linea_factor fff
            on fff.id_proceso = s.id
           and fff.rol = pre.rol
           and fff.tipo = lic.tipo
           and fff.num_linea = lic.num_linea
           and fff.cod_factor = 'FREFO'
      left join av30_simulacion.linea_factor fsu
            on fsu.id_proceso = s.id
           and fsu.rol = pre.rol
           and fsu.tipo = lic.tipo
           and fsu.num_linea = lic.num_linea
           and fsu.cod_factor = 'SUPER'
      -- actualizacion valor a moneda EAC
      left join av30_general.cambio_moneda cam
            -- on cam.moneda1 = s.moneda_terreno
            on cam.moneda1 = vte.moneda_montos
           and cam.moneda2 = e.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = e.moneda
           -- and camd.moneda2 = s.moneda_terreno
           and camd.moneda2 = vte.moneda_montos
     where s.id = p_id_proceso;

    insert into av30_simulacion.linea_avaluo(
           id_proceso,
           rol,
           tipo,
           num_linea,
           superficie,

           -- avaluo
           valor_unitario,
           -- avaluo_calc,
           factor_actualizacion,
           avaluo)

    select s.id,
           lin.rol,
           lin.tipo,
           lin.num_linea,
           lic.superficie,

           -- avaluo
           lit.valor_unitario,
           coalesce(cam.factor_actualizacion, 1)     -- ajuste hacia adelante
           / coalesce(camd.factor_actualizacion, 1), -- ajuste hacia atras
           round(
               lit.valor_unitario
               -- solo soportamos montos en $
               -- * case when s.tipo_moneda_terreno = 'UF' then s.monto_uf else 1 end
               * lic.superficie 
               * coalesce(lit.factor_guia_terreno, 1)
               * coalesce(lit.factor_corrector_terreno, 1)
               )

      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = pre.rol
           and lic.tipo_terreno = 1
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.rol = pre.rol
           and lin.tipo = lic.tipo
           and lin.num_linea = lic.num_linea
      join av30_simulacion.linea_terreno lit
            on lit.id_proceso = s.id
           and lit.rol = pre.rol
           and lit.num_linea = lic.num_linea

      -- actualizacion valor a moneda EAC
      join av30_proceso.param_compuesto vte
            on vte.id = s.id_param_valor_terreno
      join av30_proceso.eac e
            on e.eac = case when pp.es_simulacion0 = 0
                            then s.eac
                            else pre.eac_base
                       end
      left join av30_general.cambio_moneda cam
            on cam.moneda1 = vte.moneda_montos
           and cam.moneda2 = e.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = e.moneda
           and camd.moneda2 = vte.moneda_montos
           
     where s.id = p_id_proceso;
end;
//

delimiter ;
