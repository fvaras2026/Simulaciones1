create or replace package body avl_calculo.calculo_avaluo_terreno_pkg as

-- TODO: agregar version especial para simulacion 0,
--       tomando valores desde catastro y no desde parametros
procedure junta_coeficientes_terreno(
    p_id_calculo integer 
) is
begin
    insert into avl_calculo.linea_terreno(
           id_calculo,
           rol_cnp,
           linea,
           -- coeficientes terreno
           coef_altura,
           coef_area_homogenea,
           coef_corrector_terreno,
           coef_caso_excepcional,
           coef_frente_fondo,
           coef_guia_terreno,
           coef_superficie,
           -- avaluo
           valor_unitario)
    select c.id,
           l.rol_cnp,
           l.linea,
           cal.coeficiente,
           1 as coef_area_homogenea, -- TODO: pendiente reponer coef AH
           case when coalesce(dtl.coef_caso_excepcional, dtp.coef_caso_excepcional, 1) > 1 
                then coalesce(cal.coeficiente, 1) * coalesce(dtl.coef_caso_excepcional, dtp.coef_caso_excepcional, 1)
                else coalesce(cal.coeficiente, 1) * least(coalesce(dtl.coef_caso_excepcional, dtp.coef_caso_excepcional, 1), 
                                                          coalesce(cff.coeficiente, 1) * coalesce(csu.coeficiente, 1))
           end as coef_corrector_terreno,
           coalesce(dtl.coef_caso_excepcional, dtp.coef_caso_excepcional, 1),
           cff.coeficiente as coef_frente_fondo,
           coalesce(dtl.coef_guia_terreno, dtp.coef_guia_terreno, 1),
           csu.coeficiente as coef_superficie,
           vt.valor
               -- * coalesce(aho.factor, 1) -- TODO: pendiente reponer coef AH
               * coalesce(parm.factor_terreno, 1)
             as valor_unitario
      from avl_calculo.calculo c
      left join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.es_predio_padre = 0
      join avl_proceso.linea l
            on l.id_proceso = c.id_proceso
           and l.rol_cnp = p.rol_cnp
           and l.tipo_terreno = 1
      left join avl_param_terreno.datos_terreno_predio dtp
            on dtp.id_param = parm.id_param_datos_terreno_predio
           and dtp.rol_cnp = p.rol_cnp
      left join avl_param_terreno.datos_terreno_linea dtl
            on dtl.id_param = parm.id_param_datos_terreno_linea
           and dtl.rol_cnp = p.rol_cnp
           and dtl.linea = l.linea
      join avl_param_terreno.valor_terreno vt
            on vt.id_param = parm.id_param_valor_terreno
           and vt.cod_comuna = p.cod_comuna_actual -- TODO: confirmar uso comuna actual y no cnp
           and vt.area_homogenea = coalesce(dtl.area_homogenea, dtp.area_homogenea)
      left join avl_param_terreno.coef_altura cal -- coef altura configurado a nivel de area homogenea
            on cal.id_param = parm.id_param_coef_altura
           and cal.cod_comuna = p.cod_comuna_actual -- TODO: confirmar uso comuna actual y no cnp
           and cal.area_homogenea = coalesce(dtl.area_homogenea, dtp.area_homogenea)
           and cal.piso_desde <= coalesce(p.piso_maximo, 0) 
           and (cal.piso_hasta is null or coalesce(p.piso_maximo, 0) <= cal.piso_hasta)
      left join avl_calculo.coeficiente_linea cff
            on cff.id_calculo = c.id
           and cff.rol_cnp = l.rol_cnp
           and cff.tipo_linea = l.tipo_linea
           and cff.linea = l.linea
           and cff.cod_coeficiente = avl_calculo.calculo_terreno_pkg.COD_COEF_FRENTE_FONDO -- 'FREFO'
      left join avl_calculo.coeficiente_linea csu
            on csu.id_calculo = c.id
           and csu.rol_cnp = l.rol_cnp
           and csu.tipo_linea = l.tipo_linea
           and csu.linea = l.linea
           and csu.cod_coeficiente = avl_calculo.calculo_terreno_pkg.COD_COEF_SUPERFICIE -- 'SUPER'
     where c.id = p_id_calculo;
end junta_coeficientes_terreno;

procedure calcula_avaluo_terreno(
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
               * coalesce(t.coef_guia_terreno, 1)
               * coalesce(t.coef_corrector_terreno, 1)
               )
      from avl_calculo.calculo c
      join avl_proceso.linea l
            on l.id_proceso = c.id_proceso
           and l.tipo_terreno = 1
      join avl_calculo.linea_terreno t
            on t.id_calculo = c.id
           and t.rol_cnp = l.rol_cnp
           and t.linea = l.linea
     where c.id = p_id_calculo;
end calcula_avaluo_terreno;

end calculo_avaluo_terreno_pkg;
/

/*
-- orcl:
select p.cod_comuna_cnp,
       count(*),
       sum(l.coef_altura) altura,
       sum(l.coef_area_homogenea) ah,
       sum(l.coef_corrector_terreno) corrector_terreno,
       sum(l.coef_caso_excepcional) caso_excepcional,
       sum(l.coef_frente_fondo) ff,
       sum(l.coef_guia_terreno) guia_terreno,
       sum(l.coef_superficie) coef_superficie
  from avl_calculo.calculo c
  join avl_proceso.predio p
        on p.id_proceso = c.id_proceso
  join avl_calculo.linea_terreno l
        on l.id_calculo = c.id
       and l.rol_cnp = p.rol_cnp
 where c.id = 31
 group by p.cod_comuna_cnp
 order by 1;

-- mysql:
select c.cod_comuna,
       count(*),
       sum(l.factor_altura) altura,
       sum(l.factor_ah) ah,
       sum(l.factor_corrector_terreno) corrector_terreno,
       sum(l.factor_excepcion) caso_excepcional,
       sum(l.factor_frente_fondo) ff,
       sum(l.factor_guia_terreno) guia_terreno,
       sum(l.factor_superficie) coef_superficie
  from comunas c
  join av30_proceso.proceso s
        on s.id = 451
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.cod_comuna = c.cod_comuna 
  join av30_simulacion.linea_terreno l
        on l.id_proceso = s.id
       and l.rol = p.rol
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
       and l.tipo_terreno = 1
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
       and l.tipo_terreno = 1
 group by c.cod_comuna
 order by 1; 
*/