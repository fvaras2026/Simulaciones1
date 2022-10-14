use qa;

/* drop views */

drop view if exists qa.v_avaluo_ok cascade;
drop view if exists qa.v_dif_avaluo cascade;
drop view if exists qa.v_dif_avaluo_exento cascade;
drop view if exists qa.v_no_sne cascade;


create view qa.v_avaluo_ok as
select coalesce(d.situacion, 'ok') as nombre,
       c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.rol_padre,
       p.cod_destino,
       p.cod_ubicacion,
       p.tipo_abandono,
       p.fin_periodo,
       p.anulacion_sobretasa,
       p.tipo_sne,
       p1.rol rol_bc1,
       bc1.factor_prorrateo prorrateo_bc1,
       p1.avaluo_total avaluo_bc1,
       p2.rol rol_bc2,
       bc2.factor_prorrateo prorrateo_bc2,
       p2.avaluo_total avaluo_bc2,
       p.avaluo_terreno,
       p.avaluo_construccion,
       p.avaluo_global,
       p.factor_avaluo_global,
       p.avaluo_partes,
       p.avaluo_bienes_comunes,
       -- pc.avaluo_total avaluo_catastro,
       p.avaluo_total avaluo_simulacion
  from qa.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2023 -- eac.ano
  join avaluo20.predio pc
        on pc.id_proceso = s.id_catastro
       and pc.rol = p.rol
       and coalesce(pc.avaluo_total, 0) = coalesce(p.avaluo_total, 0)
  left join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
  left join avaluo20.bien_comun bc1
        on bc1.id_proceso = p.id_proceso
       and bc1.rol_predio = p.rol
  left join avaluo20.predio p1
        on p1.id_proceso = p.id_proceso
       and p1.rol = bc1.rol_bien_comun
       and p1.tipo = 'BC'
  left join avaluo20.bien_comun bc2
        on bc2.id_proceso = p.id_proceso
       and bc2.rol_predio = p.rol
       and bc2.rol_bien_comun > bc1.rol_bien_comun
  left join avaluo20.predio p2
        on p2.id_proceso = p.id_proceso
       and p2.rol = bc2.rol_bien_comun
       and p2.tipo = 'BC'
  left join avaluo20.bien_comun bc0
        on bc0.id_proceso = p.id_proceso
       and bc0.rol_predio = p.rol
       and bc0.rol_bien_comun < bc1.rol_bien_comun
  left join (select rol, max(situacion) situacion 
               from qa.diferencia 
              group by rol) d
        on d.rol = p.rol
 where bc0.id_proceso is null
 order by p.rol;

create view qa.v_dif_avaluo as
select coalesce(d.situacion, 'diferente') as nombre,
       c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.rol_padre,
       p.cod_destino,
       p.cod_ubicacion,
       p.tipo_abandono,
       p.fin_periodo,
       p.anulacion_sobretasa,
       p.tipo_sne,
       p1.rol rol_bc1,
       bc1.factor_prorrateo prorrateo_bc1,
       p1.avaluo_total avaluo_bc1,
       p2.rol rol_bc2,
       bc2.factor_prorrateo prorrateo_bc2,
       p2.avaluo_total avaluo_bc2,
       pc.avaluo_terreno av_terreno_catastro,
       p.avaluo_terreno av_terreno_simulacion,
       pc.avaluo_construccion av_construccion_catastro,
       p.avaluo_construccion av_construccion_simulacion,
       pc.avaluo_global av_global_catastro,
       p.avaluo_global av_global_simulacion,
       pc.factor_avaluo_global factor_av_global_catastro,
       p.factor_avaluo_global factor_av_global_simulacion,
       pc.avaluo_partes av_partes_catastro,
       p.avaluo_partes av_partes_simulacion,
       pc.avaluo_bienes_comunes av_bc_catastro,
       p.avaluo_bienes_comunes av_bc_simulacion,
       pc.avaluo_total avaluo_catastro,
       p.avaluo_total avaluo_simulacion
  from qa.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2023 -- eac.ano
  join avaluo20.predio pc
        on pc.id_proceso = s.id_catastro
       and pc.rol = p.rol
       and coalesce(pc.avaluo_total, 0) != coalesce(p.avaluo_total, 0)
  left join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
  left join avaluo20.bien_comun bc1
        on bc1.id_proceso = p.id_proceso
       and bc1.rol_predio = p.rol
  left join avaluo20.predio p1
        on p1.id_proceso = p.id_proceso
       and p1.rol = bc1.rol_bien_comun
       and p1.tipo = 'BC'
  left join avaluo20.bien_comun bc2
        on bc2.id_proceso = p.id_proceso
       and bc2.rol_predio = p.rol
       and bc2.rol_bien_comun > bc1.rol_bien_comun
  left join avaluo20.predio p2
        on p2.id_proceso = p.id_proceso
       and p2.rol = bc2.rol_bien_comun
       and p2.tipo = 'BC'
  left join avaluo20.bien_comun bc0
        on bc0.id_proceso = p.id_proceso
       and bc0.rol_predio = p.rol
       and bc0.rol_bien_comun < bc1.rol_bien_comun
  left join (select rol, max(situacion) situacion 
               from qa.diferencia 
              group by rol) d
        on d.rol = p.rol
 where bc0.id_proceso is null
   and d.rol is null
 order by p.rol;

create view qa.v_no_sne as
select case when p.tipo = 'PA' and pa.rol is null then 'padre no existe'
            when p.tipo = 'PA' and pa.tipo != 'RP' then 'hijo no reconocido'
            else 'no SNE'
       end as nombre,
       c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.rol_padre,
       p.cod_destino,
       p.cod_ubicacion,
       (select count(*)
          from avaluo20.linea lt
         where lt.id_proceso = s.id
           and lt.rol = p.rol
           and lt.tipo_terreno = 1) num_lineas_terreno,
       (select count(*)
          from avaluo20.linea lc
         where lc.id_proceso = s.id
           and lc.rol = p.rol
           and lc.tipo_construccion = 1
           and coalesce(lc.cod_clase, '_') != 'P') num_lineas_construccion,
       (select count(*)
          from avaluo20.predio h
         where p.tipo = 'RP'
           and h.id_proceso = s.id
           and h.rol_padre = p.rol
           and h.tipo = 'PA'
           and exists (select 1
                         from avaluo20.linea l
                        where l.id_proceso = s.id
                          and l.rol = h.rol
                          and l.tipo_construccion = 1
                          and coalesce(l.cod_clase, '_') != 'P')) num_hijos_construccion,  
       p.tipo_abandono,
       p.fin_periodo,
       p.anulacion_sobretasa,
       p.tipo_sne
  from qa.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2023 -- eac.ano
  left join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
  left join avaluo20.predio pa
        on pa.id_proceso = s.id
       and pa.rol = p.rol_padre
 where coalesce(p.tipo_sne, '-') not in ('PA', 'PL', 'SNE')
 order by p.rol;

create view qa.v_dif_avaluo_exento as
select -- s.id_catastro,
       -- s.id,
       coalesce(d.situacion, 'diferente') as nombre,
       c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.rol_padre,
       p.cod_destino,
       pc.avaluo_total avaluo_catastro,
       p.avaluo_total avaluo_simulacion,
       pc.avaluo_exento avaluo_exento_catastro,
       p.avaluo_exento avaluo_exento_simulacion,
       p.cod_exencion1,
       p.ano_exencion1,
       p.factor_exencion1,
       p.cod_exencion2,
       p.ano_exencion2,
       p.factor_exencion2, 
       p.avaluo_exento_comuna,
       p.avaluo_exento_partes,
       p.avaluo_exento_factor,
       p.avaluo_exento_total
  from qa.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2023 -- eac.ano
  join avaluo20.predio pc
        on pc.id_proceso = s.id_catastro
       and pc.rol = p.rol
       and coalesce(pc.avaluo_exento, 0) != coalesce(p.avaluo_exento, 0)
  left join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
  left join avaluo20.bien_comun bc1
        on bc1.id_proceso = p.id_proceso
       and bc1.rol_predio = p.rol
  left join avaluo20.predio p1
        on p1.id_proceso = p.id_proceso
       and p1.rol = bc1.rol_bien_comun
       and p1.tipo = 'BC'
  left join avaluo20.bien_comun bc2
        on bc2.id_proceso = p.id_proceso
       and bc2.rol_predio = p.rol
       and bc2.rol_bien_comun > bc1.rol_bien_comun
  left join avaluo20.predio p2
        on p2.id_proceso = p.id_proceso
       and p2.rol = bc2.rol_bien_comun
       and p2.tipo = 'BC'
  left join avaluo20.bien_comun bc0
        on bc0.id_proceso = p.id_proceso
       and bc0.rol_predio = p.rol
       and bc0.rol_bien_comun < bc1.rol_bien_comun
  left join (select rol, max(situacion) situacion 
               from qa.diferencia 
              group by rol) d
        on d.rol = p.rol
  left join qa.v_dif_avaluo da
        on da.rol = p.rol
 where bc0.id_proceso is null
   and d.rol is null
   and da.rol is null
 order by p.rol;
