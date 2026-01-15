-- 29/12/2025

select 'comuna CNP',
       'manzana CNP',
       'predio CNP',
       'año inicio vigencia',
       'vigencia',
       'linea',
       'area homogenea'
 union all 
select *
  from (
select p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp,
       p.ano_vigencia_desde,
       case when p.ano_vigencia_desde < e.ano then 'vigente' else 'futuro' end vigencia,
       l.num_linea,
       coalesce(ls.cod_ah, '') cod_ah
  from av30_proceso.proceso s
  join av30_proceso.eac e 
        on e.eac = s.eac
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo <> 'RP' 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol 
       and l.tipo_terreno = 1
       and l.superficie > 0
  join av30_simulacion.linea ls 
        on ls.id_proceso = s.id_avaluo 
       and ls.rol = p.rol
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea
  left join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.eac = '19'
   and s.simulacion = 44
   and coalesce(a.avaluo, 0) = 0
 order by 1, 2) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/lineas_terreno_sin_avaluo.csv' 
fields terminated by ';' 
lines terminated by '\n';

select 'clase',
       'calidad',
       'valor'
 union all
select *
  from (
select v.cod_clase,
       v.calidad,
       round(v.valor)
  from av30_proceso.proceso s
  join av30_param_construccion.valor_construccion v
        on v.id_param = s.id_param_valor_construccion
 where s.eac = '19'
   and s.simulacion = 44
 order by 1, 2) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/valores_construccion.csv' 
fields terminated by ';' 
lines terminated by '\n';

-- 09/01/2026

select v.rol,
       l.num_linea,
       l.cod_ah,
       ls.cod_ah
  from avaluo30.predios_varias_lin_terreno v
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 54
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = v.rol
       and l.tipo_terreno = 1
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo
       and ls.rol = v.rol
       and ls.tipo = l.tipo 
       and ls.num_linea = l.num_linea
 order by 1, 2
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/dobles_lineas_terreno_54.csv' 
fields terminated by ';' 
lines terminated by '\n';

-- 12/01/2026

update av30_catastro.bien_comun bc 
   set factor_prorrateo_cbl = factor_prorrateo,
       factor_prorrateo = factor_prorrateo_dw
 where bc.id_catastro = 26
   and bc.factor_prorrateo_dw is not null;

insert into av30_catastro.bien_comun(
       id_catastro,
       rol_predio,
       rol_bien_comun,
       factor_prorrateo,
       factor_prorrateo_cbl
)
select p.id_catastro,
       bcc.rol,
       bcc.rol_bc,
       bcc.factor_prorrateo,
       bcc.factor_prorrateo
  from av30_stage.bc_correcciones bcc
  join av30_catastro.predio p
        on p.id_catastro = 26
       and p.rol = bcc.rol 
       and p.eac_base = bcc.eac
  join av30_catastro.predio b
        on b.id_catastro = 26
       and b.rol = bcc.rol_bc 
       and b.eac_base = bcc.eac
  left join av30_catastro.bien_comun bc 
        on bc.id_catastro = 26
       and bc.rol_predio = bcc.rol
       and bc.rol_bien_comun = bcc.rol_bc
 where bcc.eac in ('14', '15')
   and bc.id_catastro is null;

-- 16/01

create table avaluo30.dif_avaluo_exento as
select p.rol,
       e.tipo_avaluo_exento,
       eacp.eac,
       eacp.ano,
       ipc.factor_actualizacion ipc,
       ipc_ex.factor_actualizacion ipc_av_exento,
       p.avaluo,
       p.avaluo_exento_dw,
       p.moneda_avaluo_exento_dw,
       e.avaluo_exento,
       round(p.avaluo * coalesce(ipc.factor_actualizacion, 1.0)) av_act,
       round(p.avaluo_exento_dw * coalesce(ipc_ex.factor_actualizacion, 1.0)) av_ex_act,
       round(coalesce(e.avaluo_exento, 0) * coalesce(ipc.factor_actualizacion, 1.0)) av_ex_recalc_act
  from av30_proceso.proceso s
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_proceso.eac eacp 
        on eacp.eac = p.eac_base
  left join av30_catastro_ext.predio_avaluo_exento e
        on e.id_catastro = s.id_catastro
       and e.rol = p.rol
  left join av30_proceso.eac eab
        on eab.eac = p.eac_base
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac destino
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_ex 
        on ipc_ex.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda)
       and ipc_ex.moneda2 = eac.moneda
 where s.eac = '19'
   and s.simulacion = 59
   and abs(p.avaluo_exento_dw * coalesce(ipc_ex.factor_actualizacion, 1.0) -
           coalesce(e.avaluo_exento, 0) * coalesce(ipc.factor_actualizacion, 1.0))
       > 1000;

alter table avaluo30.dif_avaluo_exento add primary key(rol);
alter table avaluo30.dif_avaluo_exento add situacion varchar(500);

update avaluo30.dif_avaluo_exento d
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = 26
       and cc.activo = 1
  join av30_catastro.cuota c
        on c.id_catastro_cuota = cc.id 
       and c.rol = d.rol
   set d.situacion = 'ok, cuota vigente = 0'
 where d.tipo_avaluo_exento in ('COMNA', 'PLEDE')
   and c.total = 0;

insert into av30_catastro_ext.predio_avaluo_exento(
       id_catastro,
       rol,
       avaluo_exento,
       avaluo_exento_linea,
       avaluo_exento_comuna,
       avaluo_exento_destino,
       avaluo_exento_factor,
       avaluo_exento_partes,
       avaluo_exento_plenos_derechos
)
select e.id_catastro,
       e.rol,
       e.avaluo_exento,
       e.avaluo_exento_linea,
       e.avaluo_exento_comuna,
       e.avaluo_exento_destino,
       e.avaluo_exento_factor,
       e.avaluo_exento_partes,
       e.avaluo_exento_plenos_derechos
  from av30_proceso.proceso s
  join av30_catastro_ext.predio_avaluo_exento_bak e
        on e.id_catastro = s.id_catastro
 where s.eac = '19'
   and s.simulacion = 59
   and exists (select 1
                 from av30_catastro.predio_exencion pe
                where pe.id_catastro = 26
                  and pe.rol = e.rol
                  and pe.ano_exencion = 2025);
