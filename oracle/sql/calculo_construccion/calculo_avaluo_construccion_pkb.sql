create or replace package body avl_calculo.calculo_avaluo_construccion_pkg as

-- TODO: agregar version especial para simulacion 0,
--       tomando valores desde catastro y no desde parametros
procedure junta_coeficientes_construccion(
    p_id_calculo integer 
) is
begin
    insert into avl_calculo.linea_construccion(
           id_calculo,
           rol_cnp,
           linea,
           -- coeficientes construccion
           coef_condicion_especial,
           coef_corrector_comercial,
           coef_depreciacion,
           coef_guia_comercial,
           coef_otros,
           factor_comuna,
           -- avaluo
           valor_unitario)
    select c.id,
           l.rol_cnp,
           l.linea,
           ces.coeficiente as coef_condicion_especial,
           null, -- lin.factor_corrector_comercial,
           cdp.coeficiente as coef_depreciacion,
           null, -- lin.factor_guia_comercial,
           l.coef_otros,
           fco.factor,
           vc.valor * coalesce(parm.factor_construccion, 1) as valor_unitario
      from avl_calculo.calculo c
      left join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.es_predio_padre = 0
      join avl_proceso.linea l
            on l.id_proceso = c.id_proceso
           and l.rol_cnp = p.rol_cnp
           and l.tipo_construccion = 1
      join avl_param_construccion.valor_construccion vc
            on vc.id_param = parm.id_param_valor_construccion
           and vc.cod_clase = l.clase_construccion
           and vc.calidad = l.calidad_construccion
      left join avl_param_construccion.condicion_especial ces
            on ces.codigo = l.cod_condicion_especial
      left join avl_param_construccion.factor_construccion_grupo_comunas fgc
            on fgc.id_param = parm.id_param_factor_construccion
           and fgc.cod_comuna = p.cod_comuna_actual
      left join avl_param_construccion.factor_construccion fco
            on l.tipo_construccion = 1
           and fco.id_param = parm.id_param_factor_construccion
           and fco.cod_grupo_comunas = fgc.cod_grupo_comunas
      left join avl_calculo.coeficiente_linea cdp
            on cdp.id_calculo = c.id
           and cdp.rol_cnp = l.rol_cnp
           and cdp.tipo_linea = l.tipo_linea
           and cdp.linea = l.linea
           and cdp.cod_coeficiente = avl_calculo.calculo_construccion_pkg.COD_COEF_DEPRECIACION
     where c.id = p_id_calculo;
end junta_coeficientes_construccion;

procedure calcula_avaluo_construccion(
    p_id_calculo integer 
) is
begin
    insert into avl_calculo.linea(
           id_calculo,
           rol_cnp,
           tipo_linea,
           linea,
           superficie,
           -- avaluo
           valor_unitario,
           avaluo)
    select c.id,
           l.rol_cnp,
           l.tipo_linea,
           l.linea,
           l.superficie,
           -- avaluo
           t.valor_unitario,
           round(
               t.valor_unitario
               * l.superficie 
               * coalesce(t.factor_comuna, 1)
               * coalesce(t.coef_condicion_especial, 1)
               * coalesce(t.coef_corrector_comercial, 1)
               * coalesce(t.coef_depreciacion, 1)
               * coalesce(t.coef_guia_comercial, 1)
               * coalesce(t.coef_otros, 1)
               )
      from avl_calculo.calculo c
      join avl_proceso.linea l
            on l.id_proceso = c.id_proceso
           and l.tipo_construccion = 1
      join avl_calculo.linea_construccion t
            on t.id_calculo = c.id
           and t.rol_cnp = l.rol_cnp
           and t.linea = l.linea
     where c.id = p_id_calculo;
end calcula_avaluo_construccion;

end calculo_avaluo_construccion_pkg;
/

/*
-- orcl:
select p.cod_comuna_cnp,
       count(*),
       sum(l.factor_comuna) factor_comuna,
       sum(l.coef_condicion_especial) condicion_especial,
       sum(l.coef_depreciacion) depreciacion,
       sum(l.coef_otros) otros,
       sum(l.valor_unitario) valor_unitario
  from avl_calculo.calculo c
  join avl_proceso.predio p
        on p.id_proceso = c.id_proceso
  join avl_calculo.linea_construccion l
        on l.id_calculo = c.id
       and l.rol_cnp = p.rol_cnp
 where c.id = 41
 group by p.cod_comuna_cnp
 order by 1;

-- mysql:
select c.cod_comuna,
       count(*),
       sum(l.factor_comuna) factor_comuna,
       sum(l.factor_condicion) condicion_especial,
       sum(l.factor_depreciacion) depreciacion,
       sum(l.factor_otros) otros,
       sum(l.valor_unitario) valor_unitario
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join comunas c
        on c.cod_comuna = p.cod_comuna_cnp
  join av30_simulacion.linea_construccion l
        on l.id_proceso = s.id
       and l.rol = p.rol
 where s.eac = '18'
   and s.simulacion = 4
 group by c.cod_comuna
 order by 1;

-- orcl:
select p.cod_comuna_cnp,
       count(*),
       sum(l.valor_unitario),
       sum(l.avaluo)
  from avl_calculo.calculo c
  join avl_proceso.predio p
        on p.id_proceso = c.id_proceso
  join avl_calculo.linea l
        on l.id_calculo = c.id
       and l.rol_cnp = p.rol_cnp
       and l.tipo_construccion = 1
 where c.id = 31
 group by p.cod_comuna_cnp
 order by 1;

-- mysql:
select c.cod_comuna,
       count(*),
       sum(l.valor_unitario),
       sum(l.avaluo)
  from comunas c
  join av30_proceso.proceso s
        on s.id = 451
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.cod_comuna = c.cod_comuna 
  join av30_simulacion.linea_avaluo l
        on l.id_proceso = s.id
       and l.rol = p.rol
       and l.tipo_construccion = 1
 group by c.cod_comuna
 order by 1; 
*/