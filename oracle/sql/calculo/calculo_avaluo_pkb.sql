create or replace package body avl_calculo.calculo_avaluo_pkg as

procedure calcula_avaluo(
    p_id_calculo integer 
) is
begin
    calculo_terreno_pkg.calcula_avaluo_terreno(p_id_calculo);
    commit;
    calculo_construccion_pkg.calcula_avaluo_construccion(p_id_calculo);
    commit;
    calcula_avaluo_lineas(p_id_calculo);
    commit;
    calcula_avaluo_bienes_comunes(p_id_calculo);
    commit;
    calcula_avaluo_hijos(p_id_calculo);
    commit;
    calcula_avaluo_total(p_id_calculo);
    commit;
end calcula_avaluo;

procedure calcula_avaluo_lineas(
    p_id_calculo integer 
) is
begin
    -- se calcula avaluo de lineas (terreno y construccion)
    insert into avl_calculo.avaluo_lineas(
           id_calculo,
           rol_cnp,
           avaluo_terreno,
           avaluo_construccion_casa_patronal,
           avaluo_construccion_general)
    select t.id_calculo,
           t.rol_cnp,
           -- TODO: revisar, factor rebaja camino se aplica sobre el total de las lineas,
           --       y las exenciones a las lineas se aplican sobre cada linea (eso esta
           --       bien, las lineas podrian tener exenciones diferentes), lo que se traduce
           --       en posibles incompatibilidades por aproximacion: en predio 164040013400015,
           --       el avaluo exento resulto mayor (en $ 2) que el avaluo total.
           --       Por ahora corregire haciendo que el avaluo exento no pueda superar el total,
           --       pero esto no corrige el posible error al reves (que el exento resulte inferior
           --       al total en $ 2).
           --       El ideal seria que el factor de rebaja de camino se aplicara sobre cada linea
           --       y se redondeara sobre cada linea, de modo que el avaluo exento sobre la linea
           --       se aplicara correctamente.
           t.av_terreno * coalesce(rdc.coeficiente, 1),
           t.av_construccion_casa_patronal,
           t.av_construccion_general
      from (
    select c.id as id_calculo,
           p.rol_cnp,
           coalesce(sum(case when l.tipo_terreno = 1 then a.avaluo else 0 end), 0) av_terreno,
           coalesce(sum(case when l.tipo_construccion = 1 and coalesce(l.cod_destino, '-') = 'P' 
                             then a.avaluo 
                             else 0 
                        end), 0) as av_construccion_casa_patronal,
           coalesce(sum(case when l.tipo_construccion = 1 and coalesce(l.cod_destino, '-') <> 'P' 
                             then a.avaluo 
                             else 0 
                        end), 0) as av_construccion_general
      from avl_calculo.calculo c
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.es_predio_padre = 0
      join avl_proceso.linea l
            on l.id_proceso = c.id_proceso
           and l.rol_cnp = p.rol_cnp
      join avl_calculo.linea a
            on a.id_calculo = c.id
           and a.rol_cnp = p.rol_cnp
           and a.tipo_linea = l.tipo_linea
           and a.linea = l.linea
     where c.id = p_id_calculo
     group by c.id,
           p.rol_cnp) t
      left join avl_calculo.coeficiente_predio rdc
            on rdc.id_calculo = t.id_calculo
           and rdc.rol_cnp = t.rol_cnp
           and rdc.cod_coeficiente = 
                   avl_calculo.calculo_construccion_pkg.COD_COEF_DISTANCIA_CAMINO;
end calcula_avaluo_lineas;

procedure calcula_avaluo_bienes_comunes(
    p_id_calculo integer 
) is
begin
    -- se calcula avaluo de bienes comunes
    insert into avl_calculo.avaluo_bienes_comunes(
           id_calculo,
           rol_cnp,
           avaluo)
    select c.id,
           p.rol_cnp,
           sum(trunc(b.coef_prorrateo *
                     (coalesce(l.avaluo_terreno, 0)
                      + coalesce(l.avaluo_construccion_general, 0)
                      + greatest(coalesce(l.avaluo_construccion_casa_patronal, 0)
                                 - coalesce(parm.beneficio_casa_patronal, 0),
                                 0))
                     ))
      from avl_calculo.calculo c
      left join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.tiene_bien_comun = 1
           and p.es_bien_comun = 0 -- para evitar errores en catastro (un bien comun no tiene bienes comunes)
      join avl_proceso.bien_comun b
            on b.id_proceso = c.id_proceso
           and b.rol_cnp_predio = p.rol_cnp
      join avl_calculo.avaluo_lineas l
            on l.id_calculo = c.id
           and l.rol_cnp = b.rol_cnp_bien_comun
     where c.id = p_id_calculo
     group by c.id,
           p.rol_cnp;
end calcula_avaluo_bienes_comunes;

procedure calcula_avaluo_hijos(
    p_id_calculo integer 
) is
begin
    -- se calcula avaluo de predios compuestos 
    -- TODO: revisar manejo de beneficio casa patronal en predios compuestos, 
    --       es posible que primero haya que agregar totales a nivel del predio compuesto, 
    --       y luego aplicar el beneficio; es decir, no aplicar el beneficio en partes 
    --       como esta programado actualmente
    insert into avl_calculo.avaluo_hijos(
           id_calculo,
           rol_cnp,
           avaluo_terreno,
           avaluo_construccion)
    select c.id,
           p.rol_cnp,
           sum(a.avaluo_terreno),
           sum(coalesce(a.avaluo_construccion_general, 0)
               + greatest(coalesce(a.avaluo_construccion_casa_patronal, 0)
                          - coalesce(parm.beneficio_casa_patronal, 0),
                          0))
      from avl_calculo.calculo c
      join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.es_predio_padre = 1
      join avl_proceso.predio h
            on h.id_proceso = c.id_proceso
           and h.rol_cnp_padre = p.rol_cnp
           and h.es_predio_hijo = 1
      join avl_calculo.avaluo_lineas a
            on a.id_calculo = c.id
           and a.rol_cnp = h.rol_cnp
     where c.id = p_id_calculo
     group by c.id,
           p.rol_cnp;
end calcula_avaluo_hijos;

procedure calcula_avaluo_total(
    p_id_calculo integer 
) is
begin
    insert into avl_calculo.avaluo_total(
           id_calculo,
           rol_cnp,
           avaluo_lineas_terreno,
           avaluo_lineas_construccion,
           avaluo_hijos_terreno,
           avaluo_hijos_construccion,
           avaluo_bienes_comunes,
           factor_avaluo_global,
           avaluo_global)
    select c.id,
           p.rol_cnp,
           coalesce(avl.avaluo_terreno, 0),
           coalesce(avl.avaluo_construccion_general, 0)
           + greatest(coalesce(avl.avaluo_construccion_casa_patronal, 0)
                      - coalesce(parm.beneficio_casa_patronal, 0),
                      0),
           avh.avaluo_terreno,
           avh.avaluo_construccion,
           avb.avaluo,
           fag.factor,
           p.avaluo_global
      from avl_calculo.calculo c
      join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
      left join avl_param.predio pc
            on pc.id_param = parm.id_param_predio_confirmado
           and pc.rol_cnp = p.rol_cnp
      left join avl_param.factor_avaluo_global fag
            on fag.id_param = parm.id_param_factor_avaluo_global
           and fag.eac_base = p.eac_base
      left join avl_calculo.avaluo_lineas avl
            on avl.id_calculo = c.id
           and avl.rol_cnp = p.rol_cnp
      left join avl_calculo.avaluo_bienes_comunes avb
            on avb.id_calculo = c.id
           and avb.rol_cnp = p.rol_cnp
      left join avl_calculo.avaluo_hijos avh
            on avh.id_calculo = c.id
           and avh.rol_cnp = p.rol_cnp
     where c.id = p_id_calculo
       and (parm.id_param_predio_confirmado is null -- no hay predios confirmados -> todos validos
            or pc.rol_cnp is not null               -- predio esta confirmado
           );
end calcula_avaluo_total;

end calculo_avaluo_pkg;
/

/*
-- avaluo lineas:
-- orcl:
select count(*),
       sum(a.avaluo_terreno),
       sum(a.avaluo_construccion_casa_patronal),
       sum(a.avaluo_construccion_general)
  from avl_calculo.calculo c
  join avl_calculo.avaluo_lineas a 
        on a.id_calculo = c.id
  left join admin.predio_omitido po 
        on po.rol_cnp = a.rol_cnp
       and po.eliminado = 0
 where c.id = 41
   and po.rol_cnp is null;

-- mysql:
select count(*),
       sum(a.avaluo_terreno),
       sum(a.avaluo_construccion_patronal),
       sum(a.avaluo_construccion_no_patronal)
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro
  join av30_param_predio.sne sne on sne.id_param = s.id_param_sne and sne.rol = p.rol
  -- join comunas c on c.cod_comuna = p.cod_comuna
  join av30_simulacion.predio_avaluo_lineas a on a.id_proceso = s.id and a.rol = p.rol
  left join avaluo30.predio_omitido po on po.rol = p.rol and po.eliminado = 0
 where s.eac = '18'
   and s.simulacion = 12
   and po.rol is null;

-- avaluo bienes comunes:
-- orcl:
select count(*),
       sum(a.avaluo)
  from avl_calculo.calculo c
  join avl_calculo.avaluo_bienes_comunes a on a.id_calculo = c.id
 where c.id = 41;

-- mysql:
select count(*),
       sum(a.avaluo)
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro
  join av30_param_predio.sne sne on sne.id_param = s.id_param_sne and sne.rol = p.rol
  -- join comunas c on c.cod_comuna = p.cod_comuna
  join av30_simulacion.predio_avaluo_bc a on a.id_proceso = s.id and a.rol = p.rol
  join av30_simulacion.predio_avaluo pa on pa.id_proceso = s.id and pa.rol = a.rol
  left join avaluo30.predio_omitido po on po.rol = p.rol
 where s.eac = '18'
   and s.simulacion = 12
   and po.rol is null;
 */