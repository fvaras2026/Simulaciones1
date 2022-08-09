use qa;

/* drop views */

drop view if exists qa.v_dif_coef_altura cascade;
drop view if exists qa.v_dif_coef_corrector_terreno cascade;
drop view if exists qa.v_dif_coef_depreciacion cascade;
drop view if exists qa.v_dif_coef_excepcion cascade;
drop view if exists qa.v_dif_coef_frente_fondo cascade;
drop view if exists qa.v_dif_coef_superficie cascade;
drop view if exists qa.v_ultima_simulacion cascade;


/* create views */

create view qa.v_ultima_simulacion as
select * 
  from avaluo20.proceso s 
 where binary s.tipo = 'simulacion' 
 order by s.id desc 
 limit 1;

create view qa.v_dif_coef_altura as
select 'diferente' as nombre,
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
       p.piso_maximo,
       l.num_linea,
       l.cod_ah,
       f.piso_desde,
       f.piso_hasta,
       f.factor,
       lc.factor_altura factor_altura_catastro,
       l.factor_altura factor_altura_simulacion
  from qa.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
  join avaluo20.linea l
        on l.id_proceso = s.id
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join avaluo20.linea lc
        on lc.id_proceso = s.id_catastro
       and lc.rol = p.rol 
       and lc.tipo_terreno = 1
       and lc.num_linea = l.num_linea
       and lc.factor_altura != l.factor_altura
  join avaluo20.comuna c
        on c.cod_comuna = l.cod_comuna
  left join avaluo20.factor_altura f 
        on f.id_proceso = s.id
       and f.cod_comuna = l.cod_comuna
       and f.cod_ah = l.cod_ah
       and f.piso_desde <= coalesce(p.piso_maximo, 0) 
       and (f.piso_hasta is null or coalesce(p.piso_maximo, 0) <= f.piso_hasta)
 order by p.rol,
       l.num_linea;

/*
    case when factor_excepcion > 1 then factor_excepcion * factor_altura 
         else least(factor_excepcion, factor_frente_fondo_sup) * factor_altura 
    end
*/

create view qa.v_dif_coef_corrector_terreno as
select 'diferente' as nombre,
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
       l.num_linea,
       coalesce(l.factor_altura, 1) - coalesce(lc.factor_altura, 1) dif_factor_altura,
       coalesce(l.factor_excepcion, 1) - coalesce(lc.factor_excepcion, 1) dif_factor_excepcion,
       coalesce(l.factor_frente_fondo, 1) - coalesce(lc.factor_frente_fondo, 1) dif_factor_frente_fondo,
       lc.factor_corrector_terreno factor_corrector_terreno_catastro,
       l.factor_corrector_terreno factor_corrector_terreno_simulacion
  from qa.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
  join avaluo20.linea l
        on l.id_proceso = s.id
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join avaluo20.linea lc
        on lc.id_proceso = s.id_catastro
       and lc.rol = p.rol 
       and lc.tipo_terreno = 1
       and lc.num_linea = l.num_linea
       and coalesce(lc.factor_corrector_terreno, -1) != coalesce(l.factor_corrector_terreno, -1)
  join avaluo20.comuna c
        on c.cod_comuna = l.cod_comuna;

create view qa.v_dif_coef_excepcion as
select 'diferente' as nombre,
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
       l.num_linea,
       lc.cod_excepcion excepcion_catastro,
       lc.factor_excepcion factor_excepcion_catastro,
       l.cod_excepcion excepcion_simulacion,
       l.factor_excepcion factor_excepcion_simulacion
  from qa.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
  join avaluo20.linea l
        on l.id_proceso = s.id
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join avaluo20.linea lc
        on lc.id_proceso = s.id_catastro
       and lc.rol = p.rol 
       and lc.tipo_terreno = 1
       and lc.num_linea = l.num_linea
       and coalesce(lc.factor_excepcion, -1) != coalesce(l.factor_excepcion, -1)
  join avaluo20.comuna c
        on c.cod_comuna = l.cod_comuna;

create view qa.v_dif_coef_frente_fondo as
select 'diferente' as nombre,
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
       p.superficie superficie_predio,
       l.num_linea,
       l.superficie superficie_linea,
       l.frente,
       l.fondo,
       l.cuoc_frente_fondo,
       ah.cod_ah,
       ah.superficie_maxima,
       f.inicio_cuo,
       f.fin_cuo,
       f.factor,
       lc.factor_frente_fondo factor_ff_catastro,
       l.factor_frente_fondo factor_ff_simulacion
  from qa.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
  join avaluo20.linea l
        on l.id_proceso = s.id
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join avaluo20.linea lc
        on lc.id_proceso = s.id_catastro
       and lc.rol = p.rol 
       and lc.tipo_terreno = 1
       and lc.num_linea = l.num_linea
       and lc.factor_frente_fondo != l.factor_frente_fondo
  join avaluo20.comuna c
        on c.cod_comuna = l.cod_comuna
  join avaluo20.area_homogenea ah
        on ah.id_proceso = s.id
       and ah.cod_comuna = l.cod_comuna 
       and ah.cod_ah = l.cod_ah
  join avaluo20.factor_frente_fondo f
        on f.id_proceso = s.id
       and f.inicio_cuo <= l.cuoc_frente_fondo
       and (l.cuoc_frente_fondo < f.fin_cuo or f.fin_cuo is null) 
 order by p.rol,
       l.num_linea,
       f.inicio_cuo;

create view qa.v_dif_coef_superficie as
select 'diferente' as nombre,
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
       l.num_linea,
       l.superficie,
       p.superficie_agregada,
       ah.cod_ah,
       ah.superficie_maxima,
       f.superficie_desde,
       f.superficie_hasta,
       f.factor,
       lc.factor_superficie factor_superficie_catastro,
       l.factor_superficie factor_superficie_simulacion
  from qa.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
  join avaluo20.linea l
        on l.id_proceso = s.id
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join avaluo20.linea lc
        on lc.id_proceso = s.id_catastro
       and lc.rol = p.rol 
       and lc.tipo_terreno = 1
       and lc.num_linea = l.num_linea
       and lc.factor_superficie != l.factor_superficie
  join avaluo20.comuna c
        on c.cod_comuna = l.cod_comuna
  join avaluo20.area_homogenea ah
        on ah.id_proceso = s.id
       and ah.cod_comuna = l.cod_comuna 
       and ah.cod_ah = l.cod_ah
  join avaluo20.factor_superficie f
        on f.id_proceso = s.id
       and f.cod_comuna = l.cod_comuna
       and f.cod_ah = l.cod_ah
       and f.superficie_desde <= p.superficie_agregada
 order by p.rol,
       l.num_linea,
       f.superficie_desde;

create view qa.v_dif_coef_depreciacion as
select 'diferente' as nombre,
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
       l.num_linea,
       l.ano_construccion,
       l.cod_clase,
       cl.descripcion,
       ca.calidad,
       cl.depreciacion,
       cl.max_depreciacion,
       lc.factor_depreciacion depreciacion_catastro,
       l.factor_depreciacion depreciacion_simulacion
  from qa.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
  join avaluo20.linea l
        on l.id_proceso = s.id
       and l.rol = p.rol 
       and l.tipo_construccion = 1
  join avaluo20.linea lc
        on lc.id_proceso = s.id_catastro
       and lc.rol = p.rol 
       and lc.tipo_construccion = 1
       and lc.num_linea = l.num_linea
       and lc.factor_depreciacion != l.factor_depreciacion
  join avaluo20.comuna c
        on c.cod_comuna = l.cod_comuna
  left join avaluo20.clase cl
        on cl.id_proceso = s.id
       and cl.cod_clase = l.cod_clase
  left join avaluo20.calidad ca
        on ca.id_proceso = s.id
       and ca.cod_clase = l.cod_clase
       and ca.calidad = l.calidad;
