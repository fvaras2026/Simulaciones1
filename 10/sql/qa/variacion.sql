select count(*),
       sum(avaluo_total) avaluo
  from sim_predio p
  join comuna c 
        on c.cod_comuna = p.cod_comuna
  join direccion_regional r
        on r.cod_direccion_regional = c.cod_direccion_regional
       and r.nombre_direccion_regional = 'STGO ORIENTE' 
 where p.id_simulacion = 34
   and p.ano_vigencia_desde < 2022 -- eac.ano
   and p.num_predio < '70000';

select count(pe.rol),
       sum(avaluo_total_anterior * e.factor_actualizacion) avaluo
  from predio_eac pe
  join predio p on p.rol = pe.rol
  join comuna c 
        on c.cod_comuna = p.cod_comuna
  join direccion_regional r
        on r.cod_direccion_regional = c.cod_direccion_regional
       and r.nombre_direccion_regional = 'STGO ORIENTE' 
  join eac_base e
        on e.eac_base = pe.eac_base
 where pe.ano_vigencia_desde < 2022 -- eac.ano
   and substr(pe.rol, 11, 5) < '70000';
