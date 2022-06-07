-- lineas:

-- valores globales
select *
  from (
select 10 version,
       p.cod_comuna_actual cod_comuna,
       sum(case when l.tipo_terreno = 0 then l.avaluo else 0 end) avaluo_construccion,
       sum(case when l.tipo_terreno = 1 then l.avaluo else 0 end) avaluo_terreno
  from avaluo.sim_predio p
  join avaluo.sim_linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol 
 where p.id_simulacion = 101
   and p.cod_comuna_actual in ('01201',   -- Iquique
                               '01211',   -- Alto Hospicio
                               '03201',   -- Copiapo
                               '05301',   -- Valparaiso
                               '14505')   -- Padre Hurtado)
 group by p.cod_comuna_actual) x10
 join (
select 20 version,
       l.cod_comuna,
       sum(case when l.tipo_terreno = 0 then l.avaluo else 0 end) avaluo_construccion,
       sum(case when l.tipo_terreno = 1 then l.avaluo else 0 end) avaluo_terreno
  from avaluo20.linea l
 where l.id_simulacion = 8
 group by l.cod_comuna) x20
    on x20.cod_comuna = x10.cod_comuna
   and (x20.avaluo_terreno != x10.avaluo_terreno or
        x20.avaluo_construccion != x10.avaluo_construccion);

-- diferencias destino
select x10.cod_comuna,
       x10.count_cod_destino_predio,
       x20.count_cod_destino_predio
  from (
select 10 version,
       p.cod_comuna_actual cod_comuna,
       sum(case when l.cod_destino_predio is not null then 1 else 0 end) count_cod_destino_predio
  from avaluo.sim_predio p
  join avaluo.sim_linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol
 where p.id_simulacion = 101
   and p.cod_comuna_actual in ('01201',   -- Iquique
                               '01211',   -- Alto Hospicio
                               '03201',   -- Copiapo
                               '05301',   -- Valparaiso
                               '14505')   -- Padre Hurtado)
 group by p.cod_comuna_actual) x10
 join (
select 20 version,
       l.cod_comuna,
       sum(case when l.cod_destino_predio is not null then 1 else 0 end) count_cod_destino_predio
  from avaluo20.linea l
 where l.id_simulacion = 8
 group by l.cod_comuna) x20
    on x20.cod_comuna = x10.cod_comuna
   and x20.count_cod_destino_predio != x10.count_cod_destino_predio
 order by 1;

-- diferencias en factor_altura, cod_excepcion, factor_excepcion
select p.cod_comuna_actual cod_comuna,
       count(*)
  from avaluo.sim_predio p
  join avaluo20.predio p20
        on p20.id_simulacion = 8
       and p20.rol = p.rol 
       and (coalesce(p20.factor_altura, -2) != coalesce(p.factor_altura, -2) or
            coalesce(p20.cod_excepcion, '-') != coalesce(p.cod_excepcion, '-') or
            coalesce(p20.factor_excepcion, -2) != coalesce(p.factor_excepcion, -2))
 where p.id_simulacion = 101
   and p.cod_comuna_actual in ('01201',   -- Iquique
                               '01211',   -- Alto Hospicio
                               '03201',   -- Copiapo
                               '05301',   -- Valparaiso
                               '14505')   -- Padre Hurtado)
 group by p.cod_comuna_actual
 order by 1;

-- diferencias en cod_exencion, factor_exencion
select p.cod_comuna_actual cod_comuna,
       count(*)
  from avaluo.sim_predio p
  join avaluo20.predio p20
        on p20.id_simulacion = 8
       and p20.rol = p.rol 
       and (coalesce(p20.cod_exencion, '-') != coalesce(p.cod_exencion, '-') or
            coalesce(p20.factor_exencion, -2) != coalesce(p.factor_exencion, -2))
 where p.id_simulacion = 101
   and p.cod_comuna_actual in ('01201',   -- Iquique
                               '01211',   -- Alto Hospicio
                               '03201',   -- Copiapo
                               '05301',   -- Valparaiso
                               '14505')   -- Padre Hurtado)
 group by p.cod_comuna_actual
 order by 1;

-- diferencias en cod_ah
select p.cod_comuna_actual cod_comuna,
       count(*)
  from avaluo.sim_predio p
  join avaluo20.predio p20
        on p20.id_simulacion = 8
       and p20.rol = p.rol 
       and coalesce(p20.cod_ah, '-') != coalesce(p.cod_ah, '-')
 where p.id_simulacion = 101
   and p.cod_comuna_actual in ('01201',   -- Iquique
                               '01211',   -- Alto Hospicio
                               '03201',   -- Copiapo
                               '05301',   -- Valparaiso
                               '14505')   -- Padre Hurtado)
 group by p.cod_comuna_actual
 order by 1;

-- diferencias en bien_comun
select p.cod_comuna_actual cod_comuna,
       count(*)
  from avaluo.sim_predio p
  join avaluo20.predio p20
        on p20.id_simulacion = 8
       and p20.rol = p.rol 
       and (coalesce(p20.rol_bc, '-') != coalesce(p.rol_bc, '-') or
            coalesce(p20.factor_prorrateo_bc, -2) != coalesce(p.factor_prorrateo_bc, -2) or
            coalesce(p20.avaluo_bc, -2) != coalesce(p.avaluo_bc, -2) or
            coalesce(p20.avaluo_bc_prorrateado, -2) != coalesce(p.avaluo_bc_prorrateado, -2))
 where p.id_simulacion = 101
   and p.cod_comuna_actual in ('01201',   -- Iquique
                               '01211',   -- Alto Hospicio
                               '03201',   -- Copiapo
                               '05301',   -- Valparaiso
                               '14505')   -- Padre Hurtado)
 group by p.cod_comuna_actual
 order by 1;

-- diferencias en cod_ah, cod_excepcion_ext, factor_excepcion_ext, factor_guia_terreno (datos_linea_terreno)
select l20.cod_comuna cod_comuna,
       count(*)
  from avaluo20.linea l20
  join avaluo.sim_linea l
        on l.id_simulacion = 101
       and l.rol = l20.rol 
       and l.tipo = l20.tipo
       and l.num_linea = l20.num_linea
       and (coalesce(l20.cod_ah, '-') != coalesce(l.cod_ah, '-') or
            coalesce(l20.cod_excepcion_ext, '-') != coalesce(l.cod_excepcion_particular, '-') or
            coalesce(l20.factor_excepcion_ext, -2) != coalesce(l.factor_excepcion_particular, -2) or
            coalesce(l20.factor_guia_terreno, -2) != coalesce(l.factor_guia_terreno, -2))
 where l20.id_simulacion = 20
   and l20.cod_comuna in ('01201',   -- Iquique
                          '01211',   -- Alto Hospicio
                          '03201',   -- Copiapo
                          '05301',   -- Valparaiso
                          '14505')   -- Padre Hurtado)
 group by l20.cod_comuna
 order by 1;

-- diferencias en factor_altura
select l20.cod_comuna cod_comuna,
       count(*)
  from avaluo20.linea l20
  join avaluo.sim_linea l
        on l.id_simulacion = 101
       and l.rol = l20.rol 
       and l.tipo = l20.tipo
       and l.num_linea = l20.num_linea
       and coalesce(l20.factor_altura, -1) != coalesce(l.factor_altura, -1)
 where l20.id_simulacion = 20
   and l20.cod_comuna in ('01201',   -- Iquique
                          '01211',   -- Alto Hospicio
                          '03201',   -- Copiapo
                          '05301',   -- Valparaiso
                          '14505')   -- Padre Hurtado)
   and l20.tipo_terreno = 1
 group by l20.cod_comuna
 order by 1;

-- diferencias en factor_frente_fondo
select l20.cod_comuna cod_comuna,
       count(*)
  from avaluo20.linea l20
  join avaluo.sim_linea l
        on l.id_simulacion = 101
       and l.rol = l20.rol 
       and l.tipo = l20.tipo
       and l.num_linea = l20.num_linea
       and coalesce(l20.factor_frente_fondo, -1) != coalesce(l.factor_frente_fondo, -1)
 where l20.id_simulacion = 20
   and l20.cod_comuna in ('01201',   -- Iquique
                          '01211',   -- Alto Hospicio
                          '03201',   -- Copiapo
                          '05301',   -- Valparaiso
                          '14505')   -- Padre Hurtado)
   and l20.tipo_terreno = 1
 group by l20.cod_comuna
 order by 1;

-- diferencias en factor_superficie
select l20.cod_comuna cod_comuna,
       count(*)
  from avaluo20.linea l20
  join avaluo.sim_linea l
        on l.id_simulacion = 101
       and l.rol = l20.rol 
       and l.tipo = l20.tipo
       and l.num_linea = l20.num_linea
       and coalesce(l20.factor_superficie, -1) != coalesce(l.factor_superficie, -1)
 where l20.id_simulacion = 20
   and l20.cod_comuna in ('01201',   -- Iquique
                          '01211',   -- Alto Hospicio
                          '03201',   -- Copiapo
                          '05301',   -- Valparaiso
                          '14505')   -- Padre Hurtado)
   and l20.tipo_terreno = 1
 group by l20.cod_comuna
 order by 1;

-- diferencias en factor_comuna_ah
select l20.cod_comuna cod_comuna,
       count(*)
  from avaluo20.linea l20
  join avaluo.sim_linea l
        on l.id_simulacion = 101
       and l.rol = l20.rol 
       and l.tipo = l20.tipo
       and l.num_linea = l20.num_linea
       and coalesce(l20.factor_comuna_ah, -1) != coalesce(l.factor_comuna_ah, -1)
 where l20.id_simulacion = 20
   and l20.cod_comuna in ('01201',   -- Iquique
                          '01211',   -- Alto Hospicio
                          '03201',   -- Copiapo
                          '05301',   -- Valparaiso
                          '14505')   -- Padre Hurtado)
   and l20.tipo_terreno = 1
 group by l20.cod_comuna
 order by 1;

-- diferencias en valor_unitario
select l20.cod_comuna cod_comuna,
       count(*)
  from avaluo20.linea l20
  join avaluo.sim_linea l
        on l.id_simulacion = 101
       and l.rol = l20.rol 
       and l.tipo = l20.tipo
       and l.num_linea = l20.num_linea
       and coalesce(l20.valor_unitario, -1) != coalesce(l.valor_unitario, -1)
 where l20.id_simulacion = 20
   and l20.cod_comuna in ('01201',   -- Iquique
                          '01211',   -- Alto Hospicio
                          '03201',   -- Copiapo
                          '05301',   -- Valparaiso
                          '14505')   -- Padre Hurtado)
   and l20.tipo_terreno = 1
 group by l20.cod_comuna
 order by 1;

-- diferencias en factor_superficie
select l20.cod_comuna cod_comuna,
       count(*)
  from avaluo20.linea l20
  join avaluo.sim_linea l
        on l.id_simulacion = 101
       and l.rol = l20.rol 
       and l.tipo = l20.tipo
       and l.num_linea = l20.num_linea
       and coalesce(l20.factor_superficie, -1) != coalesce(l.factor_superficie, -1)
 where l20.id_simulacion = 20
   and l20.cod_comuna in ('01201',   -- Iquique
                          '01211',   -- Alto Hospicio
                          '03201',   -- Copiapo
                          '05301',   -- Valparaiso
                          '14505')   -- Padre Hurtado)
   and l20.tipo_terreno = 1
 group by l20.cod_comuna
 order by 1;

-- ayuda para encontrar diferencias ****************************

-- valores globales, version 1.0 y 2.0
select 10 version,
       p.cod_comuna_actual cod_comuna,
       sum(p.avaluo_lineas_terreno) avaluo_terreno,
       sum(p.avaluo_lineas_construccion) avaluo_construccion,
       sum(p.avaluo_total) avaluo_total,
       sum(p.avaluo_exento) avaluo_exento
  from avaluo.sim_predio p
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
 where id_simulacion = 8
 group by cod_comuna
 order by 2, 1;

-- diferencias en factor_altura, cod_excepcion, factor_excepcion, a nivel de predios
select p.rol,
       p.factor_altura, p20.factor_altura, 
       p.cod_excepcion, p20.cod_excepcion,
       p.factor_excepcion, p20.factor_excepcion
  from avaluo.sim_predio p
  join avaluo20.predio p20
        on p20.id_simulacion = 8
       and p20.rol = p.rol 
       and (coalesce(p20.factor_altura, -2) != coalesce(p.factor_altura, -2) or
            coalesce(p20.cod_excepcion, '-') != coalesce(p.cod_excepcion, '-') or
            coalesce(p20.factor_excepcion, -2) != coalesce(p.factor_excepcion, -2))
 where p.id_simulacion = 101
   and p.cod_comuna_actual = '01201'
 limit 20;

-- factor_altura, cod_excepcion, factor_excepcion para predio puntual
select lt.rol,
       lt.num_linea,
       lt.factor_altura,
       lt.cod_excepcion,
       lt.factor_excepcion
  from avaluo20.linea lt
 where lt.id_simulacion = 8
   and lt.rol = '012010008500001'
   and lt.tipo_terreno = 1;

select lt.rol,
       lt.num_linea,
       lt.factor_altura,
       lt.cod_excepcion,
       lt.factor_excepcion
  from avaluo20_stage.stg_sim_linea lt
 where lt.dec_cmn_cnp = '01201'
   and lt.dec_mnz_cnp = '00085'
   and lt.dec_prd_cnp = '00001';

-- diferencias en cod_exencion, factor_exencion, a nivel de predios
select p.rol,
       p.cod_exencion, p20.cod_exencion,
       p.factor_exencion, p20.factor_exencion
  from avaluo.sim_predio p
  join avaluo20.predio p20
        on p20.id_simulacion = 8
       and p20.rol = p.rol 
       and (coalesce(p20.cod_exencion, '-') != coalesce(p.cod_exencion, '-') or
            coalesce(p20.factor_exencion, -2) != coalesce(p.factor_exencion, -2))
 where p.id_simulacion = 101
   and p.cod_comuna_actual = '01201'
 limit 20;


-- diferencias en cod_ah, a nivel de predios
select p.rol,
       p.cod_ah, 
       p20.cod_ah
  from avaluo.sim_predio p
  join avaluo20.predio p20
        on p20.id_simulacion = 8
       and p20.rol = p.rol 
       and coalesce(p20.cod_ah, '-') != coalesce(p.cod_ah, '-')
 where p.id_simulacion = 101
   and p.cod_comuna_actual = '03201'
 limit 20;

select de_cmn_cnp,
       de_mnz_cnp,
       de_prd_cnp,
       de_area_homogenea
  from avaluo20_stage.stg_sim_predio
 where de_cmn_cnp = '03201'
   and ((de_mnz_cnp = '00127' and de_prd_cnp = '00021') or
        (de_mnz_cnp = '00102' and de_prd_cnp = '00001'));

-- diferencias en rol_bc, a nivel de predios
select p.rol,
       p.rol_bc, p20.rol_bc,
       p.factor_prorrateo_bc, p20.factor_prorrateo_bc,
       p.avaluo_bc, p20.avaluo_bc,
       p.avaluo_bc_prorrateado, p20.avaluo_bc_prorrateado
  from avaluo.sim_predio p
  join avaluo20.predio p20
        on p20.id_simulacion = 8
       and p20.rol = p.rol 
       and (coalesce(p20.rol_bc, '-') != coalesce(p.rol_bc, '-') or
            coalesce(p20.factor_prorrateo_bc, -2) != coalesce(p.factor_prorrateo_bc, -2) or
            coalesce(p20.avaluo_bc, -2) != coalesce(p.avaluo_bc, -2) or
            coalesce(p20.avaluo_bc_prorrateado, -2) != coalesce(p.avaluo_bc_prorrateado, -2))
 where p.id_simulacion = 101
   and p.cod_comuna_actual = '05301'
 limit 20;

-- diferencias en factor superficie
select l20.cod_comuna cod_comuna,
       l20.rol,
       l.factor_superficie   sup0,
       l20.factor_superficie sup1
  from avaluo20.linea l20
  join avaluo.sim_linea l
        on l.id_simulacion = 101
       and l.rol = l20.rol 
       and l.tipo = l20.tipo
       and l.num_linea = l20.num_linea
       and coalesce(l20.factor_superficie, -1) != coalesce(l.factor_superficie, -1)
 where l20.id_simulacion = 20
   and l20.cod_comuna in ('01201',   -- Iquique
                          '01211',   -- Alto Hospicio
                          '03201',   -- Copiapo
                          '05301',   -- Valparaiso
                          '14505')   -- Padre Hurtado)
   and l20.tipo_terreno = 1
 order by 1;
