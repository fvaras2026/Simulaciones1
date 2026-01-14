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
