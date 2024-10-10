create or replace package body avl_calculo.calculo_construccion_pkg as

function usa_avaluo_construccion(
    p_id_calculo integer 
) return integer is
    l_procesa_construccion integer;
begin
    select s.procesa_construccion
      into l_procesa_construccion
      from avl_calculo.calculo c
      join avl_proceso.proceso p
            on p.id = c.id_proceso
      join avl_eac.reavaluo r
            on r.id = p.id_reavaluo
      join avl_eac.serie s 
            on s.codigo = r.cod_serie
     where c.id = p_id_calculo;
    
    return l_procesa_construccion;
end usa_avaluo_construccion;

procedure calcula_avaluo_construccion(
    p_id_calculo integer 
) is
begin
    if usa_avaluo_construccion(p_id_calculo) > 0 then
        do_calcula_avaluo_construccion(p_id_calculo);
    end if;
end calcula_avaluo_construccion;

procedure do_calcula_avaluo_construccion(
    p_id_calculo integer 
) is
begin
    coef_depreciacion_pkg.calcula_coeficiente_depreciacion(p_id_calculo);
    -- avl_calculo.calculo_avaluo_construccion_pkg.junta_coeficientes_construccion(p_id_calculo);
    -- avl_calculo.calculo_avaluo_construccion_pkg.calcula_avaluo_construccion(p_id_calculo);
end do_calcula_avaluo_construccion;

end calculo_construccion_pkg;
/
