create or replace package body avl_calculo.calculo_terreno_pkg as

function usa_avaluo_terreno(
    p_id_calculo integer 
) return integer is
    l_procesa_terreno integer;
begin
    select s.procesa_terreno
      into l_procesa_terreno
      from avl_calculo.calculo c
      join avl_proceso.proceso p
            on p.id = c.id_proceso
      join avl_eac.reavaluo r
            on r.id = p.id_reavaluo
      join avl_eac.serie s 
            on s.codigo = r.cod_serie
     where c.id = p_id_calculo;
    
    return l_procesa_terreno;
end usa_avaluo_terreno;

procedure calcula_avaluo_terreno(
    p_id_calculo integer 
) is
begin
    if usa_avaluo_terreno(p_id_calculo) > 0 then
        do_calcula_avaluo_terreno(p_id_calculo);
    end if;
end calcula_avaluo_terreno;

procedure do_calcula_avaluo_terreno(
    p_id_calculo integer 
) is
begin
    coef_superficie_pkg.calcula_coeficiente_superficie(p_id_calculo);
    avl_calculo.calculo_avaluo_terreno_pkg.junta_coeficientes_terreno(p_id_calculo);
    avl_calculo.calculo_avaluo_terreno_pkg.calcula_avaluo_terreno(p_id_calculo);
end do_calcula_avaluo_terreno;

end calculo_terreno_pkg;
/
