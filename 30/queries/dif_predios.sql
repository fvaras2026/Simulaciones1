-- diferencias en predios: falta BC
select c.nombre as comuna,
       p.manzana,
       p.num_predio,
       p.rol as rol_cnp,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.avaluo_terreno av_terreno_catastro,
       a.avaluo_terreno av_terreno_simulacion,
       p.avaluo_construccion av_construccion_catastro,
       a.avaluo_construccion av_construccion_simulacion,
       a.avaluo_bienes_comunes av_bbcc_simulacion,
       p.avaluo av_total_catastro,
       a.avaluo av_total_simulacion
  from avaluo30.dif d
  join av30_proceso.proceso s
        on s.eac = '18' 
       and s.simulacion = 0
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.rol = d.rol
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = d.rol 
 where d.diferencia = 'avaluo predio'
   and d.comentario = 'falta avaluo BC'
 order by 1, 2, 3;

-- diferencias en predios: otros
select c.nombre as comuna,
       p.manzana,
       p.num_predio,
       p.rol as rol_cnp,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.avaluo_terreno av_terreno_catastro,
       a.avaluo_terreno av_terreno_simulacion,
       p.avaluo_construccion av_construccion_catastro,
       a.avaluo_construccion av_construccion_simulacion,
       a.avaluo_bienes_comunes av_bbcc_simulacion,
       p.avaluo av_total_catastro,
       a.avaluo av_total_simulacion
  from avaluo30.dif d
  join av30_proceso.proceso s
        on s.eac = '18' 
       and s.simulacion = 0
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.rol = d.rol
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = d.rol 
 where d.diferencia = 'avaluo predio'
   and d.comentario is null
 order by 1, 2, 3;

-- avaluo exento
select c.nombre as comuna,
       p.manzana,
       p.num_predio,
       p.rol as rol_cnp,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.avaluo,
       p.avaluo_exento_dw,
       e.avaluo_exento,
       case when e.tipo_avaluo_exento = 'PLEDE' then 'plenos derechos'
            else 'otro'
       end as tipo_avaluo_exento
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol 
       and a.avaluo = p.avaluo
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo 
       and e.rol = p.rol 
 where s.eac = '18' 
   and s.simulacion = 0
   and abs(p.avaluo_exento_dw - coalesce(e.avaluo_exento, 0)) > 1
 order by 1, 2, 3;

-- contribuciones
select cm.nombre as comuna,
       p.manzana,
       p.num_predio,
       p.rol as rol_cnp,
       case 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.avaluo,
       e.avaluo_exento,
       coalesce(c.neta, 0) neta1_catastro,
       coalesce(cs.neta, 0) neta1_simulacion,
       coalesce(c.sobretasa, 0) sobretasa1_catastro,
       coalesce(cs.sobretasa, 0) sobretasa1_simulacion,
       coalesce(c.adicional, 0) adicional1_catastro,
       coalesce(cs.adicional, 0) adicional1_simulacion,
       coalesce(c.total, 0) cuota1_catastro,
       coalesce(cs.total, 0) cuota1_simulacion 
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_general.comuna cm
        on cm.codigo = p.cod_comuna 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol 
       and a.avaluo = p.avaluo
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = s.id_catastro 
       and cc.activo = 1
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo 
       and e.rol = p.rol 
  left join av30_catastro.cuota c
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol 
       and c.num_cuota = 1
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id
       and cs.rol = p.rol 
       and cs.cuota = 1
 where s.eac = '18' 
   and s.simulacion = 0
   and coalesce(c.total, 0) <> coalesce(cs.total, 0)
 order by 1, 2, 3;
