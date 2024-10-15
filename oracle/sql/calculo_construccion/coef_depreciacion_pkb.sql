create or replace package body avl_calculo.coef_depreciacion_pkg as

function usa_coeficiente_depreciacion(
    p_id_calculo integer 
) return integer is
    l_usa_coeficiente integer;
begin
    l_usa_coeficiente := avl_calculo.calculo_pkg.usa_coeficiente(
                            p_id_calculo,
                            'C',
                            'depreciacion');
    return l_usa_coeficiente;
end usa_coeficiente_depreciacion;

procedure calcula_coeficiente_depreciacion(
    p_id_calculo integer
) is 
begin
    if usa_coeficiente_depreciacion(p_id_calculo) > 0 then
        do_calcula_coeficiente_depreciacion(p_id_calculo);
    end if;
end calcula_coeficiente_depreciacion;

procedure do_calcula_coeficiente_depreciacion(
    p_id_calculo integer
) is 
begin
    insert into avl_calculo.linea_coeficiente (
           id_calculo,
           rol_cnp,
           tipo_linea,
           linea,
           cod_coeficiente,
           coeficiente)
    select c.id,
           l.rol_cnp,
           l.tipo_linea,
           l.linea,
           avl_calculo.calculo_construccion_pkg.COD_COEF_DEPRECIACION, -- 'DEPRE'
           1 - least(cdp.max_depreciacion / 100, 
                     (r.ano - l.ano_construccion) * cdp.depreciacion / 100
                    )
      from avl_calculo.calculo c
      join avl_param.parametros parm 
            on parm.id = c.id_parametros
      join avl_proceso.proceso pr 
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r
            on r.id = pr.id_reavaluo
      join avl_proceso.linea l
            on l.id_proceso = c.id_proceso
           and l.tipo_construccion = 1
           and l.ano_construccion between 1 and r.ano - 1
           -- clases P y W (piscinas y pavimento) no se deprecian, segun anexo 3
           and l.clase_construccion not in ('P', 'W')
      join avl_param_construccion.clase_construccion cla
            on cla.codigo = l.clase_construccion
           and not cla.descripcion like 'FALT%'
      join avl_param_construccion.coef_depreciacion cdp
            on cdp.id_param = parm.id_param_coef_depreciacion
           and cdp.cod_clase = l.clase_construccion 
     where c.id = p_id_calculo;

end do_calcula_coeficiente_depreciacion;

end coef_depreciacion_pkg;
/

/*
-- comparacion resultados

-- oracle:
select p.cod_comuna_cnp,
       f.cod_coeficiente,
       count(*),
       sum(f.coeficiente)
  from avl_calculo.calculo c
  join avl_proceso.predio p
        on p.id_proceso = c.id_proceso
  join avl_calculo.linea_coeficiente f
        on f.id_calculo = c.id
       and f.rol_cnp = p.rol_cnp
 where c.id = 31
 group by p.cod_comuna_cnp,
       f.cod_coeficiente
 order by 1, 2;

-- mysql:
select c.cod_comuna,
       count(*),
       sum(l.factor_depreciacion) depreciacion,
       sum(l.factor_comuna) factor_comuna,
       sum(l.valor_unitario) valor_unitario
  from comunas c
  join av30_proceso.proceso s
        on s.id = 451
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.cod_comuna = c.cod_comuna 
  join av30_simulacion.linea_construccion l
        on l.id_proceso = s.id
       and l.rol = p.rol
 group by c.cod_comuna 
 order by 1; 
*/