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

RENAME TABLE av30_catastro_ext.predio_avaluo_exento TO av30_catastro_ext.predio_avaluo_exento_bak;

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

-- los que tienen avaluo ajustado 0 tienen que registrarse!
-- esto deberia hacerse de otra forma, hay que dejar de omitir los 
-- que tienen avaluo exento ajustado = 0 en la primera insercion
-- (porque despues identificamos si hubo variacion a partir de la existencia
-- del registro)
insert into av30_catastro_ext.predio_avaluo_exento(
       id_catastro,
       rol,
       avaluo_exento
)
select 26, t.rol, 0
  from (
select distinct pe.rol
  from av30_catastro.predio_exencion pe
 where pe.id_catastro = 26
   and pe.ano_exencion = 2025) t
  left join av30_catastro_ext.predio_avaluo_exento pae
        on pae.id_catastro = 26
       and pae.rol = t.rol
 where pae.rol is null; 

insert into av30_catastro.bien_comun (
    id_catastro,
    rol_predio,
    rol_bien_comun,
    factor_prorrateo
)
select
    id_catastro,
    rol_predio,
    rol_bien_comun,
    factor_prorrateo
  from av30_catastro.bien_comun_bak
 where id_catastro <= 22;

    insert into av30_catastro.bien_comun(
           id_catastro,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo
           )
    select distinct
           p.id_catastro,
           p.rol,
           bc.rol_bc,
           bc.factor_prorrateo
      from av30_catastro.predio p
      join av30_stage.bien_comun bc
            on bc.rol = p.rol
           and bc.eac = p.eac_base
     where p.id_catastro = 26;

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/60/sne.csv'
into table av30_param_predio.sne
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @rol_actual,
    @cmn_actual,
    @mnz_actual,
    @prd_actual,
    @cmn_cnp,
    @mnz_cnp,
    @prd_cnp,
    @sobretasa
)
set id_param = 578,
    rol = concat(lpad(@cmn_cnp, 5, '0'),
                 lpad(@mnz_cnp, 5, '0'),
                 lpad(@prd_cnp, 5, '0')),
    tiene_sobretasa = case when @sobretasa = 'SI' then 1 else 0 end;

-- 16/01/2026:
select s.simulacion,
       s.descripcion,
       pp.moneda_simulacion,
       t1.avaluo_desde exencion_habitacional,
       t2.avaluo_desde cambio_tasa,
       t1.tasa tasa1,
       t2.tasa tasa2,
       count(*),
       sum(round(p.avaluo * ipc.factor_actualizacion)) avaluo_vig,
       sum(case when pae.rol is not null 
                then round(pae.avaluo_exento * ipc.factor_actualizacion)
                else round(p.avaluo_exento_dw * ipc_ex.factor_actualizacion)
           end) avaluo_exento_vig,
       sum(cs.cuota_sin_alza_gradual) cuota_neta_sin_beneficio_vig,
       sum(c.neta) cuota_neta_con_beneficio_vig,
       sum(c.total) cuota_vig,
       sum(a.avaluo) avaluo_sim,
       sum(e.avaluo_exento) avaluo_exento_sim,
       sum(cs2.cuota_semestral) cuota_neta_sin_beneficio_sim,
       sum(c2.neta) cuota_neta_con_beneficio_sim,
       sum(c2.total) cuota_sim
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_simulacion.tasas t1 
        on t1.id_proceso = s.id
       and t1.cod_destino = 'H'
       and t1.avaluo_hasta is not null
  join av30_simulacion.tasas t2
        on t2.id_proceso = s.id
       and t2.cod_destino = 'H'
       and t2.avaluo_hasta is null
  join av30_catastro.catastro_cuota_sag ccs 
        on ccs.id_catastro = s.id_catastro
       and ccs.activo = 1
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
       and cc.activo = 1
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo in ('RI', 'RP')
       and p.ano_vigencia_desde < eac.ano
       -- and p.cod_comuna = '01101'
       -- and p.manzana = '00001'
  left join av30_proceso.eac eab
        on eab.eac = p.eac_base
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  left join av30_catastro_ext.predio_avaluo_exento pae
        on pae.id_catastro = s.id_catastro
       and pae.rol = p.rol
  left join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo 
       and e.rol = p.rol
  left join av30_catastro.cuota_sag cs 
        on cs.id_catastro_cuota_sag = ccs.id
       and cs.rol = p.rol
  left join av30_catastro.cuota c
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol
       and c.num_cuota = 1
  left join av30_simulacion.cuota_sag cs2
        on cs2.id_proceso = s.id
       and cs2.rol = p.rol
  left join av30_simulacion.cuota_semestral c2
        on c2.id_proceso = s.id
       and c2.rol = p.rol
       and c2.cuota = 1
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac destino
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_ex 
        on ipc_ex.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda)
       and ipc_ex.moneda2 = eac.moneda
 where s.eac = '19'
   and s.simulacion between 57 and 58
 group by 1, 2, 3, 4, 5, 6, 7
 order by 1;

-- 19/01/2026

update av30_proceso.param_proceso
   set nombre = 'sim 64',
       ano_proceso = 2026,
       moneda_simulacion = 20261,
       exencion_plenos_derechos = 266341,
       moneda_exencion_plenos_derechos = 20261,
       cuota_base_minima = 19094,
       moneda_cuota_base_minima = 20261,
       cuota_vigente_minima = round(cuota_vigente_minima * 1.015),
       moneda_cuota_vigente_minima = 20261
 where id = 74;

create table avaluo30.predios_afectos as
select distinct
       p.rol,
       p.tipo,
       p.rol_padre,
       p.cod_comuna,
       cm.nombre as comuna,
       p.cod_destino,
       -- l.num_linea,
       l.cod_ah,
       round(p.avaluo * ipc.factor_actualizacion) avaluo_total,
       round(p.avaluo_exento_dw * ipc_ex.factor_actualizacion) avaluo_exento,
       coalesce(cu.total, 0) contribucion
  from av30_catastro.catastro c
  join av30_proceso.eac eac
        on eac.eac = c.eac
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = c.id
       and cc.activo = 1
  join av30_catastro.predio p
        on p.id_catastro = c.id
  left join av30_proceso.eac eab
        on eab.eac = p.eac_base
  join av30_general.comuna cm 
        on cm.codigo = p.cod_comuna
  join av30_catastro.linea l
        on l.id_catastro = c.id
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join avaluo30.ah_afectada aa 
        on aa.comuna = cm.nombre
       and aa.cod_ah = l.cod_ah
  left join av30_catastro.cuota cu 
        on cu.id_catastro_cuota = cc.id
       and cu.rol = p.rol
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac destino
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_ex 
        on ipc_ex.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda)
       and ipc_ex.moneda2 = eac.moneda
 where c.id = 26;

alter table avaluo30.predios_afectos add primary key (rol, cod_ah);

alter table avaluo30.predios_afectos add tiene_bien_comun int;

insert into avaluo30.predios_afectos(
       rol,
       tipo,
       tiene_bien_comun,
       rol_padre,
       cod_comuna,
       comuna,
       cod_destino,
       cod_ah,
       avaluo_total,
       avaluo_exento,
       contribucion
)
select distinct
       p.rol,
       p.tipo,
       1,
       p.rol_padre,
       p.cod_comuna,
       cm.nombre as comuna,
       p.cod_destino,
       -- l.num_linea,
       pa.cod_ah,
       round(p.avaluo * ipc.factor_actualizacion) avaluo_total,
       round(p.avaluo_exento_dw * ipc_ex.factor_actualizacion) avaluo_exento,
       coalesce(cu.total, 0) contribucion
  from av30_catastro.catastro c
  join av30_proceso.eac eac
        on eac.eac = c.eac
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = c.id
       and cc.activo = 1
  join avaluo30.predios_afectos pa
        on pa.tipo = 'BC' 
  join av30_catastro.bien_comun bc
        on bc.id_catastro = c.id 
       and bc.rol_bien_comun = pa.rol
  join av30_catastro.predio p
        on p.id_catastro = c.id
       and p.rol = bc.rol_predio
       and p.tiene_bien_comun = 1
  left join av30_proceso.eac eab
        on eab.eac = p.eac_base
  join av30_general.comuna cm 
        on cm.codigo = p.cod_comuna
  left join av30_catastro.cuota cu 
        on cu.id_catastro_cuota = cc.id
       and cu.rol = p.rol
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac destino
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_ex 
        on ipc_ex.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda)
       and ipc_ex.moneda2 = eac.moneda
  left join avaluo30.predios_afectos pa0
        on pa0.rol = p.rol
       and pa0.cod_ah = pa.cod_ah 
 where c.id = 26
   and pa0.rol is null;

insert into avaluo30.predios_afectos(
       rol,
       tipo,
       rol_padre,
       cod_comuna,
       comuna,
       cod_destino,
       cod_ah,
       avaluo_total,
       avaluo_exento,
       contribucion
)
select distinct
       p.rol,
       p.tipo,
       p.rol_padre,
       p.cod_comuna,
       cm.nombre as comuna,
       p.cod_destino,
       -- l.num_linea,
       pa.cod_ah,
       round(p.avaluo * ipc.factor_actualizacion) avaluo_total,
       round(p.avaluo_exento_dw * ipc_ex.factor_actualizacion) avaluo_exento,
       coalesce(cu.total, 0) contribucion
  from av30_catastro.catastro c
  join av30_proceso.eac eac
        on eac.eac = c.eac
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = c.id
       and cc.activo = 1
  join av30_catastro.predio h
        on h.id_catastro = c.id 
       and h.tipo = 'PA'
  join avaluo30.predios_afectos pa
        on pa.rol = h.rol
       and pa.tipo = 'PA' 
  join av30_catastro.predio p
        on p.id_catastro = c.id
       and p.rol = h.rol_padre
  left join av30_proceso.eac eab
        on eab.eac = p.eac_base
  join av30_general.comuna cm 
        on cm.codigo = p.cod_comuna
  left join av30_catastro.cuota cu 
        on cu.id_catastro_cuota = cc.id
       and cu.rol = p.rol
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac destino
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_ex 
        on ipc_ex.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda)
       and ipc_ex.moneda2 = eac.moneda
 where c.id = 26;

select pa.rol,
       case pa.tipo 
            when 'RI' then 'individual'
            when 'BC' then 'padre'
            when 'RP' then 'padre'
            when 'PA' then 'hijo'
            else '-'
       end tipo,
       pa.cod_comuna,
       pa.comuna,
       pa.cod_destino,
       pa.cod_ah,
       pa.avaluo_total,
       pa.avaluo_exento,
       pa.contribucion
  from avaluo30.predios_afectos pa
 order by pa.rol, pa.cod_ah
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/predios_afectados.csv' 
fields terminated by ';' 
 lines terminated by '\n';

RENAME TABLE av30_catastro.bien_comun TO av30_catastro.bien_comun_bak2;

create table av30_catastro.bien_comun (
    id_catastro mediumint not null,
    rol_predio varchar(15) not null,
    rol_bien_comun varchar(15) not null,
    factor_prorrateo decimal(8,6) not null,
    primary key (id_catastro, rol_predio, rol_bien_comun)
);

alter table av30_catastro.bien_comun add index idx_biecmn_predio(id_catastro, rol_predio);
alter table av30_catastro.bien_comun add index idx_biecmn_biecmn(id_catastro, rol_bien_comun);

-- IPC BAM
insert into av30_param_giro.bam(
       id_param,
       rol,
       contribucion_neta,
       contribucion_adicional,
       contribucion_sobretasa
)
select 579 id_param,
       b.rol,
       round(ipc.factor_actualizacion * b.contribucion_neta) contribucion_neta,
       round(ipc.factor_actualizacion * b.contribucion_adicional) contribucion_adicional,
       round(ipc.factor_actualizacion * b.contribucion_sobretasa) contribucion_sobretasa
  from av30_param_giro.bam b 
  join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20252
       and ipc.moneda2 = 20261
 where b.id_param = 510;

-- IPC valores construccion
insert into av30_param_construccion.valor_construccion (
       id_param,
       cod_clase,
       calidad,
       valor
)
select 580 id_param,
       v.cod_clase,
       v.calidad,
       round(ipc.factor_actualizacion * v.valor)
  from av30_param_construccion.valor_construccion v
  join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20252
       and ipc.moneda2 = 20261
 where v.id_param = 443;

-- IPC valores terreno
insert into av30_param_terreno.valor_terreno (
       id_param,
       cod_comuna,
       cod_ah,
       superficie_minima,
       superficie_maxima,
       valor
)
select 581 id_param,
       v.cod_comuna,
       v.cod_ah,
       v.superficie_minima,
       v.superficie_maxima,
       round(ipc.factor_actualizacion * v.valor)
  from av30_param_terreno.valor_terreno v
  join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20252
       and ipc.moneda2 = 20261
 where v.id_param = 515;

select -- s.id,
       -- s.eac,
       s.simulacion,
       s.id_param_bam bam,                            -- 579 (sim 64)
       -- s.id_param_damnificado,
       s.id_param_datos_terreno_linea datos_lineas,   -- 575 (sim 59)
       s.id_param_datos_terreno_predio datos_predios, -- 577 (sim 60)
       s.id_param_dfl2 dfl2,                          -- 545 (sim 51)
       -- s.id_param_factor_altura
       -- s.id_param_factor_avaluo_global 
       -- s.id_param_factor_comercial
       -- s.id_param_factor_construccion
       s.id_param_factor_depreciacion depreciacion,   -- 394
       s.id_param_factor_pisos constr_altura,         -- 509 (sim 43)
       s.id_param_sin_coef_altura,                    -- 562 (sim 57)
       -- s.id_param_sin_sobretasa,
       s.id_param_sne,                                -- 578 (sim 60)
       s.id_param_ubicacion,                          -- 565 (sim 57)
       s.id_param_valor_construccion,                 -- 582 (sim 66)
       s.id_param_valor_terreno                       -- 583 (sim 66)
  from av30_proceso.proceso s
 where s.eac = '19'
   and s.simulacion >= 40
 order by s.id desc;
