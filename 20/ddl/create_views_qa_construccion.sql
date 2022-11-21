use qa;

/* drop views */

drop view if exists qa.v_avaluo_construccion_ok cascade;
drop view if exists qa.v_dif_avaluo_construccion cascade;
drop view if exists qa.v_dif_coef_depreciacion cascade;


-- lineas construccion

create view qa.v_avaluo_construccion_ok as
select count(*)
  from avaluo20.v_ultima_simulacion s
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
select c.nombre_comuna,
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
       lc.factor_depreciacion factor_depreciacion_0,
       l.factor_depreciacion,
       lc.factor_guia_comercial factor_guia_comercial_0,
       l.factor_guia_comercial,
       lc.factor_corrector_comercial factor_corrector_comercial_0,
       l.factor_corrector_comercial,
       lc.factor_comunal factor_comunal_0,
       l.factor_comunal,
       lc.factor_otros factor_otros_0,
       l.factor_otros,
       coalesce(lc.cod_condicion, '') cod_condicion_0,
       coalesce(l.cod_condicion, '') cod_condicion,
       lc.factor_condicion factor_condicion_0,
       l.factor_condicion,
       l.cod_clase,
       l.calidad,
       cal.valor_uf,
       s.factor_linea_construccion,
       s.uf,
       coalesce(cam.factor_actualizacion, 1) factor_actualizacion,
       coalesce(l.valor_unitario, '') valor_unitario,
       coalesce(lc.avaluo, '') avaluo_catastro,
       coalesce(l.avaluo, '') avaluo_simulacion
  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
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
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = s.semestre_uf
       and cam.moneda2 = eac.moneda
  -- left join (select rol, max(situacion) situacion 
  --              from qa.diferencia 
  --             group by rol) d
  --       on d.rol = p.rol
 order by p.rol,
       l.num_linea;

create view qa.v_dif_coef_depreciacion as
select c.nombre_comuna,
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
       cl.depreciacion / 100,
       cl.max_depreciacion / 100,
       lc.factor_depreciacion depreciacion_catastro,
       l.factor_depreciacion depreciacion_simulacion
  from avaluo20.v_ultima_simulacion s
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
