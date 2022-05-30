-- predios:

-- diferencias valores globales, version 1.0 y 2.0
select *
  from (
select 10 version,
       p.cod_comuna_actual cod_comuna,
       sum(pe.avaluo_terreno) avaluo_terreno,
       sum(pe.avaluo_construccion) avaluo_construccion,
       sum(pe.avaluo_total_anterior) avaluo_total,
       sum(pe.avaluo_exento_anterior) avaluo_exento
  from avaluo.sim_predio p
  join avaluo.predio_eac pe
        on pe.eac = '14'
       and pe.rol = p.rol 
 where p.id_simulacion = 101
   and p.cod_comuna_actual in ('01201',   -- Iquique
                               '01211',   -- Alto Hospicio
                               '03201',   -- Copiapo
                               '05301',   -- Valparaiso
                               '14505')   -- Padre Hurtado)
 group by p.cod_comuna_actual) x10
 join (
select 20 version,
       cod_comuna,
       sum(avaluo_terreno) avaluo_terreno,
       sum(avaluo_construccion) avaluo_construccion,
       sum(avaluo_total) avaluo_total,
       sum(avaluo_exento) avaluo_exento
  from avaluo20.predio
 where id_simulacion = 7
 group by cod_comuna) x20
    on x20.cod_comuna = x10.cod_comuna
   and (x20.avaluo_terreno != x10.avaluo_terreno or
        x20.avaluo_construccion != x10.avaluo_construccion or
        x20.avaluo_total != x10.avaluo_total or
        x20.avaluo_exento != x10.avaluo_exento);

-- ayuda para encontrar diferencias ****************************

-- valores globales, version 1.0 y 2.0
select 10 version,
       p.cod_comuna_actual cod_comuna,
       sum(pe.avaluo_terreno) avaluo_terreno,
       sum(pe.avaluo_construccion) avaluo_construccion,
       sum(pe.avaluo_total_anterior) avaluo_total,
       sum(pe.avaluo_exento_anterior) avaluo_exento
  from avaluo.sim_predio p
  join avaluo.predio_eac pe
        on pe.eac = '14'
       and pe.rol = p.rol 
 where p.id_simulacion = 101
   and p.cod_comuna_actual in ('01201',   -- Iquique
                               '01211',   -- Alto Hospicio
                               '03201',   -- Copiapo
                               '05301',   -- Valparaiso
                               '14505')   -- Padre Hurtado)
 group by p.cod_comuna_actual
 union
select 20 version,
       cod_comuna,
       sum(avaluo_terreno) avaluo_terreno,
       sum(avaluo_construccion) avaluo_construccion,
       sum(avaluo_total) avaluo_total,
       sum(avaluo_exento) avaluo_exento
  from avaluo20.predio
 where id_simulacion = 7
 group by cod_comuna
 order by 2, 1;
