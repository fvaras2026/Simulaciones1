use qa;

/* drop views */

drop view if exists qa.v_avaluo_construccion_ok cascade;
drop view if exists qa.v_dif_avaluo_construccion cascade;
drop view if exists qa.v_dif_coef_depreciacion cascade;


-- lineas construccion

create view qa.v_avaluo_construccion_ok as
select count(*)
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
       and coalesce(lc.avaluo, 0) = coalesce(l.avaluo, 0);

create view qa.v_dif_avaluo_construccion as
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
       p.cod_destino,
       l.num_linea,
       l.superficie,
       l.factor_depreciacion,
       l.factor_guia_comercial,
       l.factor_corrector_comercial,
       l.factor_comunal,
       l.factor_otros,
       l.cod_condicion,
       l.factor_condicion,
       l.cod_clase,
       l.calidad,
       cal.valor_uf,
       s.factor_linea_construccion,
       s.uf,
       s.ipc_desde_creacion,
       l.valor_unitario,
       lc.avaluo avaluo_catastro,
       l.avaluo avaluo_simulacion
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
       and coalesce(lc.avaluo, 0) != coalesce(l.avaluo, 0)
  join avaluo20.comuna c
        on c.cod_comuna = l.cod_comuna
  left join avaluo20.calidad cal
        on cal.id_proceso = s.id
       and cal.cod_clase = l.cod_clase
       and cal.calidad = l.calidad
  left join (select rol, max(situacion) situacion 
               from qa.diferencia 
              group by rol) d
        on d.rol = p.rol
 order by p.rol,
       l.num_linea;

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
