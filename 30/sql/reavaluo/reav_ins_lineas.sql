-- reav_ins_lineas: insert lineas (simulacion reavaluo)

delimiter ;
drop procedure if exists avaluo30.reav_ins_lineas;
drop procedure if exists avaluo30.reav_ins_lineas_todo;

delimiter //

create 
-- definer = jnavarro 
procedure avaluo30.reav_ins_lineas(
    p_id_proceso int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    call avaluo30.detiene_proceso_si_req(p_id_proceso);

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'reav_ins_lineas') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_lineas');

    insert into av30_simulacion.linea(
           id_proceso,
           rol,
           tipo,
           num_linea,
           cod_ah,
           frente,
           
           -- factores terreno
           cod_excepcion,
           factor_altura,
           factor_excepcion,
           factor_guia_terreno,
           
           -- factores construccion
           factor_guia_comercial,
           factor_corrector_comercial,
           factor_comuna,
           factor_condicion)

    select s.id,
           l.rol,
           l.tipo,
           l.num_linea,
           case when pp.usa_datos_catastro = 1 
                then l.cod_ah 
                else coalesce(dlt_lin.cod_ah, dlt_pre.cod_ah)
           end cod_ah,
           coalesce(f.frente, l.frente),
           case when pp.usa_datos_catastro = 1 
                then l.cod_excepcion
                else coalesce(dlt_lin.cod_excepcion, dlt_pre.cod_excepcion)
           end cod_excepcion,
           case when pp.usa_factor_altura = 1
                -- 04/11, cambio para probar con factor de altura que debio ser
                /*
                then case when pp.usa_datos_catastro = 1 
                          then l.factor_altura
                          else fal_aho.factor
                     end
                */
                then fal_aho.factor
                else 1
           end factor_altura,
           case when pp.usa_datos_catastro = 1 
                then case when l.factor_excepcion = 0 then 1 else l.factor_excepcion end
                -- 06/11: se considera factor de excepcion configurado
                -- else coalesce(case when convert(dlt_lin.cod_excepcion, decimal(2)) = 0 and dlt_lin.factor_excepcion = 0 
                --                    then 1 else dlt_lin.factor_excepcion end,
                --               case when convert(dlt_pre.cod_excepcion, decimal(2)) = 0 and dlt_pre.factor_excepcion = 0 
                --                    then 1 else dlt_pre.factor_excepcion end)
                else ce.factor
           end factor_excepcion,
           case when pp.usa_factor_guia_terreno = 1
                then case when pp.usa_datos_catastro = 1 
                          then l.factor_guia_terreno
                          else coalesce(dlt_lin.factor_guia_terreno, dlt_pre.factor_guia_terreno)
                     end
                else 1
           end factor_guia_terreno,
           -- coalesce(fco_lin.factor_guia, fco_pre.factor_guia, fco_man.factor_guia, fco_com.factor_guia),
           case when pp.usa_factor_comercial = 1
                then case when pp.usa_datos_catastro = 1 
                          then l.factor_guia_comercial
                          else coalesce(fco_lin.factor_guia, fco_pre.factor_guia)
                     end
                else 1
           end,
           -- coalesce(fco_lin.factor_corrector, fco_pre.factor_corrector, fco_man.factor_corrector, fco_com.factor_corrector),
           case when pp.usa_factor_comercial = 1
                then case when pp.usa_datos_catastro = 1 
                          then l.factor_corrector_comercial
                          else coalesce(fco_lin.factor_corrector, fco_pre.factor_corrector)
                     end
                else 1
           end,
           -- case when s.usa_datos_catastro = 1 
           --      then l.factor_comuna
           --      else gco.factor
           -- end factor_comuna,
           gco.factor, -- lo tomamos desde parametros, al parecer el dato no esta en el DW
           -- case when s.usa_datos_catastro = 1 
           --      then l.factor_condicion
           --      else coc.factor
           -- end factor_condicion
           case when pp.usa_condicion_especial_construccion = 1
                then coc.factor  -- lo tomamos desde parametros, al parecer el dato no esta en el DW
                else 1
           end
      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_simulacion.predio p
            on p.id_proceso = s.id

           /* parametrizar!
           -- para pruebas
           and p.rol in (
               '061010066000109',
               '101010320300062',
               '042010045300093',
               '011010005700039',
               '012010028390025'
           ) */

      join av30_catastro.predio pc
            on pc.id_catastro = s.id_catastro
           and pc.rol = p.rol
           and pc.cod_comuna = p_cod_comuna
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol

      /*
      left join av30_param_terreno.frente f
            on f.id_proceso = s.id
           and f.rol = pc.rol_actual
           and l.tipo_terreno = 1
           and f.num_linea = l.num_linea
      */
      left join av30_param_terreno.frente f
            on f.id_param = s.id_param_frente
           and f.rol = pc.rol
           and l.tipo_terreno = 1
           and f.num_linea = l.num_linea
      /*
      left join av30_param_terreno.datos_linea dlt_lin -- configurado a nivel de linea
            on l.tipo_terreno = 1
           and dlt_lin.id_proceso = s.id
           and dlt_lin.rol = pc.rol_actual
           and dlt_lin.num_linea = l.num_linea
      left join av30_param_terreno.datos_linea dlt_pre -- configurado a nivel de predio
            on l.tipo_terreno = 1
           and dlt_pre.id_proceso = s.id
           and dlt_pre.rol = pc.rol_actual
           and dlt_pre.num_linea is null
      */
      left join av30_param_terreno.datos_terreno_predio dlt_pre -- configurado a nivel de predio
            on l.tipo_terreno = 1
           and dlt_pre.id_param = s.id_param_datos_terreno_predio
           and dlt_pre.rol = pc.rol
      left join av30_param_terreno.datos_terreno_linea dlt_lin -- configurado a nivel de linea
            on l.tipo_terreno = 1
           and dlt_lin.id_param = s.id_param_datos_terreno_linea
           and dlt_lin.rol = pc.rol
           and dlt_lin.num_linea = l.num_linea
      -- 06/11: se considera factor de excepcion configurado
      left join av30_general.caso_excepcional ce
            on ce.codigo = lpad(coalesce(dlt_lin.cod_excepcion, dlt_pre.cod_excepcion), 2, '0')

      -- 04/11, cambio para probar con factor de altura que debio ser
      left join av30_catastro_ext.piso_maximo pm 
            on pm.id_catastro = s.id_catastro 
           and pm.rol = pc.rol

      left join av30_param_terreno.factor_altura fal_aho -- factor de altura configurado a nivel de area homogenea
            -- on fal_aho.id_proceso = s.id
            on fal_aho.id_param = s.id_param_factor_altura
           and fal_aho.cod_comuna = pc.cod_comuna
           and fal_aho.cod_ah = coalesce(dlt_lin.cod_ah, dlt_pre.cod_ah)
           -- and fal_aho.piso_desde <= coalesce(pc.piso_maximo, 0) 
           and fal_aho.piso_desde <= coalesce(pm.piso_maximo, 0) 
           -- and (fal_aho.piso_hasta is null or coalesce(pc.piso_maximo, 0) <= fal_aho.piso_hasta)
           and (fal_aho.piso_hasta is null or coalesce(pm.piso_maximo, 0) <= fal_aho.piso_hasta)

      /*
      left join av30_param_construccion.factor_comercial fco_lin -- factores comerciales configurados a nivel de linea
            on l.tipo_construccion = 1
           and fco_lin.id_proceso = s.id
           and fco_lin.rol = pc.rol_actual
           and fco_lin.num_linea = l.num_linea
      left join av30_param_construccion.factor_comercial fco_pre -- factores comerciales configurados a nivel de predio
            on l.tipo_construccion = 1
           and fco_pre.id_proceso = s.id
           and fco_pre.rol = pc.rol_actual
           and fco_pre.num_linea is null
      left join av30_param_construccion.factor_comercial fco_man -- factores comerciales configurados a nivel de manzana
            on l.tipo_construccion = 1
           and fco_man.id_proceso = s.id
           and fco_man._cod_comuna = pc.cod_comuna
           and fco_man._manzana = pc.manzana
           and fco_man._rol = '_' -- rol is null
           and fco_man._num_linea = -1 -- num_linea is null
      left join av30_param_construccion.factor_comercial fco_com -- factores comerciales configurados a nivel de comuna
            on l.tipo_construccion = 1
           and fco_com.id_proceso = s.id
           and fco_com._cod_comuna = pc.cod_comuna
           and fco_com._manzana = '_' -- manzana is null
           and fco_com._rol = '_' -- rol is null
           and fco_com._num_linea = -1 -- num_linea is null
      */
      left join av30_param_construccion.factor_comercial_linea fco_lin -- factores comerciales configurados a nivel de linea
            on l.tipo_construccion = 1
           and fco_lin.id_param = s.id_param_factor_comercial
           -- and fco_lin.rol = pc.rol_actual
           and fco_lin.rol = pc.rol
           and fco_lin.num_linea = l.num_linea
      left join av30_param_construccion.factor_comercial_predio fco_pre -- factores comerciales configurados a nivel de predio
            on l.tipo_construccion = 1
           and fco_pre.id_param = s.id_param_factor_comercial
           -- and fco_pre.rol = pc.rol_actual
           and fco_pre.rol = pc.rol

      /*
      left join av30_param_construccion.comuna_grupo_comunas cgc
            on l.tipo_construccion = 1
           and cgc.id_proceso = s.id
           and cgc.cod_comuna = pc.cod_comuna
      left join av30_param_construccion.grupo_comunas gco
            on l.tipo_construccion = 1
           and gco.id_proceso = s.id
           and gco.cod_grupo_comunas = cgc.cod_grupo_comunas
      */
      left join av30_param_construccion.factor_construccion_grupo_comunas cgc
            on l.tipo_construccion = 1
           and cgc.id_param = s.id_param_factor_construccion
           and cgc.cod_comuna = pc.cod_comuna
      left join av30_param_construccion.factor_construccion gco
            on l.tipo_construccion = 1
           and gco.id_param = s.id_param_factor_construccion
           and gco.cod_grupo_comunas = cgc.cod_grupo_comunas

      left join av30_general.condicion_construccion coc
            on l.tipo_construccion = 1
           and coc.codigo = l.cod_condicion

     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_lineas');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.reav_ins_lineas_todo(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    insert into av30_simulacion.linea(
           id_proceso,
           rol,
           tipo,
           num_linea,
           cod_ah,
           frente,
           
           -- factores terreno
           cod_excepcion,
           factor_altura,
           factor_excepcion,
           factor_guia_terreno,
           
           -- factores construccion
           factor_guia_comercial,
           factor_corrector_comercial,
           factor_comuna,
           factor_condicion)

    select s.id,
           l.rol,
           l.tipo,
           l.num_linea,
           case when pp.usa_datos_catastro = 1 
                then l.cod_ah 
                else coalesce(dlt_lin.cod_ah, dlt_pre.cod_ah)
           end cod_ah,
           coalesce(f.frente, l.frente),
           case when pp.usa_datos_catastro = 1 
                then l.cod_excepcion
                else coalesce(dlt_lin.cod_excepcion, dlt_pre.cod_excepcion)
           end cod_excepcion,
           case when pp.usa_factor_altura = 1
                then case when pp.usa_datos_catastro = 1 
                          then l.factor_altura
                          else fal_aho.factor
                     end
                else 1
           end factor_altura,
           case when pp.usa_datos_catastro = 1 
                then case when l.factor_excepcion = 0 then 1 else l.factor_excepcion end
                else coalesce(case when convert(dlt_lin.cod_excepcion, decimal(2)) = 0 and dlt_lin.factor_excepcion = 0 
                                   then 1 else dlt_lin.factor_excepcion end,
                              case when convert(dlt_pre.cod_excepcion, decimal(2)) = 0 and dlt_pre.factor_excepcion = 0 
                                   then 1 else dlt_pre.factor_excepcion end)
           end factor_excepcion,
           case when pp.usa_factor_guia_terreno = 1
                then case when pp.usa_datos_catastro = 1 
                          then l.factor_guia_terreno
                          else coalesce(dlt_lin.factor_guia_terreno, dlt_pre.factor_guia_terreno)
                     end
                else 1
           end factor_guia_terreno,
           -- coalesce(fco_lin.factor_guia, fco_pre.factor_guia, fco_man.factor_guia, fco_com.factor_guia),
           case when pp.usa_factor_comercial = 1
                then case when pp.usa_datos_catastro = 1 
                          then l.factor_guia_comercial
                          else coalesce(fco_lin.factor_guia, fco_pre.factor_guia)
                     end
                else 1
           end,
           -- coalesce(fco_lin.factor_corrector, fco_pre.factor_corrector, fco_man.factor_corrector, fco_com.factor_corrector),
           case when pp.usa_factor_comercial = 1
                then case when pp.usa_datos_catastro = 1 
                          then l.factor_corrector_comercial
                          else coalesce(fco_lin.factor_corrector, fco_pre.factor_corrector)
                     end
                else 1
           end,
           -- case when s.usa_datos_catastro = 1 
           --      then l.factor_comuna
           --      else gco.factor
           -- end factor_comuna,
           gco.factor, -- lo tomamos desde parametros, al parecer el dato no esta en el DW
           -- case when s.usa_datos_catastro = 1 
           --      then l.factor_condicion
           --      else coc.factor
           -- end factor_condicion
           case when pp.usa_condicion_especial_construccion = 1
                then coc.factor  -- lo tomamos desde parametros, al parecer el dato no esta en el DW
                else 1
           end
      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_simulacion.predio p
            on p.id_proceso = s.id
      join av30_catastro.predio pc
            on pc.id_catastro = s.id_catastro
           and pc.rol = p.rol
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol
      left join av30_param_terreno.frente f
            on f.id_param = s.id_param_frente
           and f.rol = pc.rol
           and l.tipo_terreno = 1
           and f.num_linea = l.num_linea
      left join av30_param_terreno.datos_terreno_predio dlt_pre -- configurado a nivel de predio
            on l.tipo_terreno = 1
           and dlt_pre.id_param = s.id_param_datos_terreno_predio
           and dlt_pre.rol = pc.rol
      left join av30_param_terreno.datos_terreno_linea dlt_lin -- configurado a nivel de linea
            on l.tipo_terreno = 1
           and dlt_lin.id_param = s.id_param_datos_terreno_linea
           and dlt_lin.rol = pc.rol
           and dlt_lin.num_linea = l.num_linea

      -- 22/10, cambio para probar con factor de altura que debio ser
      left join av30_catastro_ext.piso_maximo pm 
            on pm.id_catastro = s.id_catastro 
           and pm.rol = pc.rol

      left join av30_param_terreno.factor_altura fal_aho -- factor de altura configurado a nivel de area homogenea
            -- on fal_aho.id_proceso = s.id
            on fal_aho.id_param = s.id_param_factor_altura
           and fal_aho.cod_comuna = pc.cod_comuna
           and fal_aho.cod_ah = coalesce(dlt_lin.cod_ah, dlt_pre.cod_ah)
           -- 22/10, cambio para probar con factor de altura que debio ser
           -- and fal_aho.piso_desde <= coalesce(pc.piso_maximo, 0) 
           and fal_aho.piso_desde <= coalesce(pm.piso_maximo, 0) 
           -- and (fal_aho.piso_hasta is null or coalesce(pc.piso_maximo, 0) <= fal_aho.piso_hasta)
           and (fal_aho.piso_hasta is null or coalesce(pm.piso_maximo, 0) <= fal_aho.piso_hasta)

      left join av30_param_construccion.factor_comercial_linea fco_lin -- factores comerciales configurados a nivel de linea
            on l.tipo_construccion = 1
           and fco_lin.id_param = s.id_param_factor_comercial
           -- and fco_lin.rol = pc.rol_actual
           and fco_lin.rol = pc.rol
           and fco_lin.num_linea = l.num_linea
      left join av30_param_construccion.factor_comercial_predio fco_pre -- factores comerciales configurados a nivel de predio
            on l.tipo_construccion = 1
           and fco_pre.id_param = s.id_param_factor_comercial
           -- and fco_pre.rol = pc.rol_actual
           and fco_pre.rol = pc.rol
      left join av30_param_construccion.factor_construccion_grupo_comunas cgc
            on l.tipo_construccion = 1
           and cgc.id_param = s.id_param_factor_construccion
           and cgc.cod_comuna = pc.cod_comuna
      left join av30_param_construccion.factor_construccion gco
            on l.tipo_construccion = 1
           and gco.id_param = s.id_param_factor_construccion
           and gco.cod_grupo_comunas = cgc.cod_grupo_comunas
      left join av30_general.condicion_construccion coc
            on l.tipo_construccion = 1
           and coc.codigo = l.cod_condicion
     where s.id = p_id_proceso;
end;
//

delimiter ;
