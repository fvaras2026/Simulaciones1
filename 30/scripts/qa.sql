-- correccion en codigos de exencion: 20 -> 020
update av30_catastro.predio_exencion
   set cod_exencion = concat('0', cod_exencion)
 where length(cod_exencion) = 2;

-- dif catastro v/s simulacion, agrupadas
select l.tipo,
       round(case when l.tipo_terreno = 1 then a._avaluo_base else a.avaluo end / l.avaluo, 4) d,
       abs(case when l.tipo_terreno = 1 then a._avaluo_base else a.avaluo end - l.avaluo) r,
       count(*)
  from v_ultima_simulacion s
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id 
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = a.rol
       and l.tipo = a.tipo
       and l.num_linea = a.num_linea
 group by 1, 2, 3
 order by 4 desc, 2 desc, 3 desc, 1;
 
-- diferencias en avaluo suelo, agrupadas
select round(a._avaluo_base / l.avaluo, 4) d,
       p.cod_comuna,
       l.sector,
       l.cod_clase,
       count(*)
  from v_ultima_simulacion s
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id 
	   and a.tipo_terreno = 1
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = a.rol
       and l.tipo = a.tipo
       and l.num_linea = a.num_linea
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
       and p.rol = a.rol
 where round(a._avaluo_base / l.avaluo, 4) <> 1
 group by 1, 2, 3, 4
 order by 1 desc, 2, 3, 4;

-- diferencias por valor suelo
insert into avaluo30.diferencia(
    id_proceso,
    rol,
    tipo,
    cod_comuna,
    tipo_linea,
    num_linea,
    sector,
    cod_clase,
    monto_diferencia,
    situacion)
select s.id,
       p.rol,
       p.tipo,
       p.cod_comuna,
       l.tipo,
       l.num_linea,
       l.sector,
       l.cod_clase,
       a._avaluo_base - l.avaluo,
       'diferencia debida presumiblemente a valor_suelo'
  from v_ultima_simulacion s
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id 
	   and a.tipo_suelo = 1
  join av30_simulacion.linea_terreno c
        on c.id_proceso = s.id 
	   and c.rol = a.rol
       and c.num_linea = a.num_linea
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = a.rol
       and l.tipo = a.tipo
       and l.num_linea = a.num_linea
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
       and p.rol = a.rol
 where coalesce(a._avaluo_base, 0) <> coalesce(l.avaluo, 0);

-- diferencias en terreno:
select p.rol,
       l.num_linea,
       p.cod_comuna,
       cmn.nombre comuna,
       l.sector,
       l.cod_clase,
       c.valor_unitario,
       coalesce(ipc1.factor_actualizacion, 1) / coalesce(ipc2.factor_actualizacion, 1) as ipc,
       l.superficie,
       l.avaluo,
       a._avaluo_base
  from v_ultima_simulacion s
  join av30_proceso.eac e
        on e.eac = s.eac
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id 
	   and a.tipo_suelo = 1
  join av30_simulacion.linea_terreno c
        on c.id_proceso = s.id 
	   and c.rol = a.rol
       and c.num_linea = a.num_linea
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = a.rol
       and l.tipo = a.tipo
       and l.num_linea = a.num_linea
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
       and p.rol = a.rol
  join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_param_suelo.valor_suelo ps
        on ps.id_proceso = s.id_avaluo
       and ps.cod_comuna = p.cod_comuna 
       and ps.sector = l.sector
       and ps.clase = l.cod_clase
  left join av30_general.cambio_moneda ipc1
        on ipc1.moneda1 = s.moneda_terreno
       and ipc1.moneda2 = e.moneda
  left join av30_general.cambio_moneda ipc2 -- ajuste hacia atras
        on ipc2.moneda1 = e.moneda
       and ipc2.moneda2 = s.moneda_terreno
 where coalesce(l.avaluo, 0) <> coalesce(a._avaluo_base, 0)
 order by abs(l.avaluo - a._avaluo_base) desc, 1;
 -- where coalesce(round(a._avaluo_base / l.avaluo, 4), 0) <> 1;

-- diferencias en construccion:
-- falta insertar, omitimos por ahora porque las diferencias son menores (redondeo)
select l.rol,
       l.num_linea,
       c.superficie,
       cal.valor_pesos,
       coalesce(cam.factor_actualizacion, 1) / coalesce(camd.factor_actualizacion, 1) as ipc,
       l.factor_condicion,
       l.factor_depreciacion,
       c.avaluo av_cat,
       a.avaluo av_sim
  from v_ultima_simulacion s
  join av30_proceso.eac e
        on e.eac = s.eac  
  join av30_simulacion.linea_construccion l
        on l.id_proceso = s.id
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id
       and a.rol = l.rol
       and a.tipo_construccion = 1
       and a.num_linea = l.num_linea
  join av30_catastro.linea c
        on c.id_proceso = s.id_catastro
       and c.rol = l.rol
       and c.tipo = a.tipo
       and c.num_linea = l.num_linea
  join av30_param_construccion.calidad cal
        on cal.id_proceso = s.id
       and cal.cod_clase = c.cod_clase
       and cal.calidad = c.calidad
  left join av30_general.cambio_moneda cam
        on cam.moneda1 = s.moneda_construccion
       and cam.moneda2 = e.moneda
  left join av30_general.cambio_moneda camd -- ajuste hacia atras
        on camd.moneda1 = e.moneda
       and camd.moneda2 = s.moneda_construccion
 where coalesce(c.avaluo, 0) <> coalesce(a.avaluo, 0)
 order by abs(c.avaluo - a.avaluo) desc, 1;

-- diferencias en avaluo predio:
select round(a.avaluo / c.avaluo, 4),
       count(*)
  from v_ultima_simulacion s
  join av30_catastro.predio c
        on c.id_proceso = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = c.rol
 -- where not round(a.avaluo / c.avaluo, 4) between 0.9 and 1.1
 group by 1, abs(1 - round(a.avaluo / c.avaluo, 4))
 order by 2 desc, abs(1 - round(a.avaluo / c.avaluo, 4)) desc;

-- diferencias en avaluo predio:
select round(a.avaluo / c.avaluo, 4),
       c.rol,
       c.avaluo_construccion,
       a.avaluo_construccion,
       c.avaluo_terreno,
       a.avaluo_terreno,
       c.avaluo,
       a.avaluo
  from v_ultima_simulacion s
  join av30_catastro.predio c
        on c.id_proceso = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = c.rol
 -- where not round(a.avaluo / c.avaluo, 4) between 0.9 and 1.1
 where a.avaluo <> c.avaluo
 order by abs(1 - round(a.avaluo / c.avaluo, 4)) desc;

select a.avaluo - c.avaluo,
       count(*)
  from v_ultima_simulacion s
  join av30_catastro.predio c
        on c.id_proceso = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = c.rol
 -- where not round(a.avaluo / c.avaluo, 4) between 0.9 and 1.1
 group by 1, abs(a.avaluo - c.avaluo)
 order by abs(a.avaluo - c.avaluo) desc;

select p.rol,
       p.avaluo_terreno,
       a.avaluo_terreno,
       p.avaluo_construccion,
       a.avaluo_construccion,
       p.avaluo,
       a.avaluo
  from v_ultima_simulacion s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = p.rol
 where abs(a.avaluo - p.avaluo) > 1000
 order by abs(a.avaluo - p.avaluo) desc, 1;

-- unica diferencia relevante encontrada
insert into avaluo30.diferencia(
    id_proceso,
    rol,
    tipo,
    cod_comuna,
    monto_diferencia,
    situacion)
select s.id,
       p.rol,
       p.tipo,
       p.cod_comuna,
       a.avaluo - p.avaluo,
       'diferencia en avaluo predio'
  from v_ultima_simulacion s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
       and p.rol = '092150030600771'
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = p.rol;

-- diferencias en avaluo exento:
select tipo_avaluo_exento,
       round(avaluo_exento_sim / avaluo_exento_vig, 4) d,
       count(*)
  from (
select p.rol,
       p.cod_exencion,
       p.ano_exencion,
       p.factor_exencion,
       p.avaluo avaluo_vig,
       a.avaluo avaluo_sim,
       -- a.avaluo - p.avaluo as dif_avaluo,
       p.avaluo_exento as avaluo_exento_vig,
       e.avaluo_exento as avaluo_exento_sim,
       -- e.avaluo_exento - p.avaluo_exento as dif_avaluo_exento,
       case e.tipo_avaluo_exento
           when 'DESTN' then 'exención agrícola'
           when 'FACTR' then 'coeficiente exención predio'
           when 'LINEA' then 'coeficiente exención línea'
           when 'COMNA' then 'exención comuna'
           else e.tipo_avaluo_exento
       end tipo_avaluo_exento
  from v_ultima_simulacion s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
       and abs(a.avaluo - p.avaluo) < 1000
  join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
       -- and abs(e.avaluo_exento - p.avaluo_exento) < 1000
       -- and abs(e.avaluo_exento - p.avaluo_exento) > 0
       -- and abs(e.avaluo_exento - a.avaluo) > 0
       -- and e.tipo_avaluo_exento = 'LINEA'
) t
 group by 1, 2, abs(round(avaluo_exento_sim / avaluo_exento_vig, 4))
 order by abs(round(avaluo_exento_sim / avaluo_exento_vig, 4)) desc, 3 desc;

select p.rol,
       p.cod_exencion,
       p.ano_exencion,
       p.factor_exencion,
       p.avaluo avaluo_vig,
       a.avaluo avaluo_sim,
       -- a.avaluo - p.avaluo as dif_avaluo,
       p.avaluo_exento as avaluo_exento_vig,
       e.avaluo_exento as avaluo_exento_sim,
       -- e.avaluo_exento - p.avaluo_exento as dif_avaluo_exento,
       case e.tipo_avaluo_exento
           when 'DESTN' then 'exención agrícola'
           when 'FACTR' then 'coeficiente exención predio'
           when 'LINEA' then 'coeficiente exención línea'
           when 'COMNA' then 'exención comuna'
           else e.tipo_avaluo_exento
       end tipo_avaluo_exento
  from v_ultima_simulacion s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
       and abs(a.avaluo - p.avaluo) < 1000
  join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
 order by abs(avaluo_exento_sim - avaluo_exento_vig) desc, 1;

select e.avaluo_exento - p.avaluo_exento,
       count(*)
  from v_ultima_simulacion s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
       and abs(a.avaluo - p.avaluo) < 1000
  join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
 group by 1, abs(e.avaluo_exento - p.avaluo_exento)
 order by abs(e.avaluo_exento - p.avaluo_exento) desc, 2 desc;

select p.*
  from (
select p.rol,
       p.avaluo av_catastro,
       a.avaluo av_simulacion,
       p.avaluo_exento av_ex_catastro,
       e.avaluo_exento av_ex_simulacion,
       round(e.avaluo_exento / p.avaluo_exento, 4) r
  from v_ultima_simulacion s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = p.rol
  join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id
       and e.rol = p.rol
  left join avaluo30.diferencia d
        on d.rol = p.rol
 where d.rol is null
   and round(e.avaluo_exento / p.avaluo_exento, 4) not between 0.9 and 1.1
) p
 order by p.rol;

-- giro

select cb.cuota_comparacion / g.cuota_sin_alza_gradual dif,
       count(*)
  from v_ultima_simulacion s
  join av30_catastro.giro g
        on g.id_proceso = s.id_catastro
  join av30_simulacion.cuota_base cb
        on cb.id_proceso = s.id
       and cb.rol = g.rol
 group by 1
 order by 1 desc;

select round(cs.neta / c.neta, 4) r,
       count(*)
  from v_ultima_simulacion s
  join av30_catastro.cuota c
        on c.id_proceso = s.id_catastro
       and c.num_cuota = 1
  join av30_simulacion.cuota_semestral cs
        on cs.id_proceso = s.id
       and cs.rol = c.rol
       and cs.cuota = c.num_cuota
 group by 1
 order by 2 desc;

select round(cs.total / c.total, 4) r,
       count(*)
  from v_ultima_simulacion s
  join av30_catastro.cuota c
        on c.id_proceso = s.id_catastro
       and c.num_cuota = 1
  join av30_simulacion.cuota_semestral cs
        on cs.id_proceso = s.id
       and cs.rol = c.rol
       and cs.cuota = c.num_cuota
 group by 1
 order by 2 desc;

select p.rol,
       cb.avaluo_anterior avaluo_vigente,
       cb.avaluo avaluo_simulado,
       cb.avaluo_exento_anterior avaluo_exento_vigente,
       cb.avaluo_exento avaluo_exento_simulado,
       cb.cuota_comparacion,
       cb.cuota_base,
       sag.cuota_semestral as cuota_sin_alza_gradual,
       c1.total as cuota_vig,
       cs1.total as cuota_sim,
       t.tasa1
  from v_ultima_simulacion s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_catastro.cuota c1
        on c1.id_proceso = s.id_catastro
       and c1.rol = p.rol
       and c1.num_cuota = 1
  join av30_param_giro.tasas t
        on t.id_proceso = s.id
       and t.cod_comuna = p.cod_comuna
       and t.cod_destino = p.cod_destino
  left join av30_simulacion.cuota_base cb
        on cb.id_proceso = s.id
       and cb.rol = p.rol
  left join av30_simulacion.cuota_sag sag
        on sag.id_proceso = s.id
       and sag.rol = p.rol
  left join av30_simulacion.cuota_semestral cs1
        on cs1.id_proceso = s.id
       and cs1.rol = p.rol
       and cs1.cuota = c1.num_cuota
 order by 1
 -- order by abs(cs1.total - c1.total) desc, 1
 ;

select s.simulacion,
       s.descripcion,
       sum(case when coalesce(c.cuota, 1) = 1 then 1 else 0 end) cnt,
       sum(case when coalesce(c.cuota, 1) = 1 then a.avaluo else 0 end) avaluo,
       sum(case when coalesce(c.cuota, 1) = 1 then e.avaluo_exento else 0 end) avaluo_exento,
       sum(c.total) giro
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = a.rol
  left join av30_simulacion.cuota_semestral c
        on c.id_proceso = s.id
       and c.rol = a.rol
 where s.id >= 261
 group by s.simulacion,
       s.descripcion
 order by s.simulacion; 
 
select s.simulacion,
       s.descripcion,
       sum(case when coalesce(c.cuota, 1) = 1 then 1 else 0 end) cnt,
       sum(case when coalesce(c.cuota, 1) = 1 then a.avaluo else 0 end) avaluo,
       sum(case when coalesce(c.cuota, 1) = 1 then e.avaluo_exento else 0 end) avaluo_exento,
       sum(c.total) giro
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = a.rol
  left join av30_simulacion.cuota_semestral c
        on c.id_proceso = s.id
       and c.rol = a.rol
 where s.id >= 240
 group by s.simulacion,
       s.descripcion
 order by s.simulacion;  
 