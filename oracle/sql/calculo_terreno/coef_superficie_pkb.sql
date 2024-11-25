create or replace package body avl_calculo.coef_superficie_pkg as

function usa_coeficiente_superficie(
    p_id_calculo integer 
) return integer is
    l_usa_coeficiente integer;
begin
    l_usa_coeficiente := avl_calculo.calculo_pkg.usa_coeficiente(
                            p_id_calculo,
                            'T',
                            'superficie');
    return l_usa_coeficiente;
end usa_coeficiente_superficie;

procedure calcula_coeficiente_superficie(
    p_id_calculo integer
) is 
begin
    if usa_coeficiente_superficie(p_id_calculo) > 0 then
        do_calcula_coeficiente_superficie(p_id_calculo);
    end if;
end calcula_coeficiente_superficie;

procedure do_calcula_coeficiente_superficie(
    p_id_calculo integer
) is 
begin
    insert into avl_calculo.coeficiente_linea (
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
           avl_calculo.calculo_terreno_pkg.COD_COEF_SUPERFICIE, -- 'SUPER'
           round(fsu.suma / p.superficie_agregada, 2)
      from avl_calculo.calculo c
      join avl_proceso.linea l
            on l.id_proceso = c.id_proceso
           and l.tipo_terreno = 1
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.rol_cnp = l.rol_cnp
           and p.tipo <> 'BC'
           and coalesce(p.tiene_bien_comun, 0) = 0
      join (select l.rol_cnp,
                   l.linea,
                   sum(f.coeficiente * (least(coalesce(f.superficie_hasta, p.superficie_agregada), p.superficie_agregada) - f.superficie_desde + 1)) suma
              from avl_calculo.calculo c
              join avl_proceso.linea l
                    on l.id_proceso = c.id_proceso
                   and l.tipo_terreno = 1
              join avl_proceso.predio p
                    on p.id_proceso = c.id_proceso
                   and p.rol_cnp = l.rol_cnp
              join avl_param.parametros parm
                    on parm.id = c.id_parametros
              left join avl_param_terreno.datos_terreno_predio dtp
                    on dtp.id_param = parm.id_param_datos_terreno_predio
                   and dtp.rol_cnp = p.rol_cnp 
              left join avl_param_terreno.datos_terreno_linea dtl
                    on dtl.id_param = parm.id_param_datos_terreno_linea
                   and dtl.rol_cnp = p.rol_cnp 
                   and dtl.linea = l.linea
              join avl_param_terreno.coef_superficie f
                    on f.id_param = parm.id_param_coef_superficie
                   and f.cod_comuna = p.cod_comuna_actual
                   and f.area_homogenea = coalesce(dtl.area_homogenea, 
                                                   dtp.area_homogenea,
                                                   l.area_homogenea)
                   and f.superficie_desde <= p.superficie_agregada
             where c.id = p_id_calculo
             group by l.rol_cnp, 
                   l.linea) fsu
            on fsu.rol_cnp = l.rol_cnp
           and fsu.linea = l.linea
     where c.id = p_id_calculo
       and round(fsu.suma / p.superficie_agregada, 2) <> 1;

end do_calcula_coeficiente_superficie;

end coef_superficie_pkg;
/

/*
-- comparacion resultados

-- oracle:
select p.cod_comuna_cnp,
       count(*),
       sum(f.coeficiente)
  from avl_calculo.calculo c
  join avl_proceso.predio p
        on p.id_proceso = c.id_proceso
  join avl_calculo.coeficiente_linea f
        on f.id_calculo = c.id
       and f.rol_cnp = p.rol_cnp
 where c.id = 23
 group by p.cod_comuna_cnp
 order by 1;

-- mysql:
select c.cod_comuna,
       f.cod_factor,
       count(*),
       sum(f.factor)
  from comunas c
  join av30_proceso.proceso s
        on s.id = 451
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.cod_comuna = c.cod_comuna 
  join av30_simulacion.linea_factor f
        on f.id_proceso = s.id
       and f.rol = p.rol
 group by c.cod_comuna, f.cod_factor 
 order by 1, 2; 
*/