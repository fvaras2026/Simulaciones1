-- 2023/05/09:

-- sim 4:
-- paso temporal a param 235 (moneda construccion 2021/2)
delete 
  from av30_param_construccion.calidad 
 where id_proceso = -1;
insert into av30_param_construccion.calidad(
       id_proceso,
       cod_clase,
       calidad,
       valor_uf,
       valor_pesos,
       descripcion)
select -1,
       cod_clase,
       calidad,
       valor_uf,
       valor_pesos,
       descripcion
  from av30_param_construccion.calidad
 where id_proceso = 235;
-- construccion param 235
update av30_proceso.proceso 
   set factor_terreno = 0.5, 
       factor_construccion = 0.5, 
       moneda_construccion = 20212 
 where id = -1;

-- sim 5:
update av30_proceso.proceso 
   set factor_construccion = 1
 where id = -1;

-- sim 7:
-- vuelta a param 261 (moneda construccion 2020/1)
delete 
  from av30_param_construccion.calidad 
 where id_proceso = -1;
insert into av30_param_construccion.calidad(
       id_proceso,
       cod_clase,
       calidad,
       valor_uf,
       valor_pesos,
       descripcion)
select -1,
       cod_clase,
       calidad,
       valor_uf,
       valor_pesos,
       descripcion
  from av30_param_construccion.calidad
 where id_proceso = 261;
-- construccion param 261
update av30_proceso.proceso 
   set moneda_construccion = 20201
 where id = -1;

update av30_param_giro.tasa
   set tasa = 1
 where id_proceso = -1
   and tasa = 0.514;

update av30_param_giro.tasa
   set tasa = 0.6
 where id_proceso = -1
   and tasa = 1;

update av30_param_giro.tasa
   set tasa = 0.68
 where id_proceso = -1
   and tasa = 0.6;

update av30_param_giro.tasa
   set tasa = 0.514
 where id_proceso = -1
   and tasa = 0.68;

-- 11/05/2023:

update av30_proceso.proceso s
  join av30_proceso.eac e
        on e.eac = s.eac
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_simulacion.cuota_base c
        on c.id_proceso = s.id
       and c.rol = p.rol
       and c.es_futuro = 1
   set c.es_futuro = case when e.ano < p.ano_vigencia_desde then 1 else 0 end 
 where s.id >= 228; 

update av30_proceso.proceso s
  join av30_proceso.eac e
        on e.eac = s.eac
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_simulacion.cuota_semestral c
        on c.id_proceso = s.id
       and c.rol = p.rol
       and c.es_futuro = 1
   set c.es_futuro = case when e.ano < p.ano_vigencia_desde then 1 else 0 end 
 where s.id >= 228; 

-- los valores estaban al 50%

update av30_param_suelo.valor_suelo
   set valor = 2 * valor
 where id_proceso = -1;

-- faltaba este valor 
insert into av30_param_construccion.calidad(
       id_proceso,
       cod_clase,
       calidad,
       valor_pesos)
select id_proceso,
       'SC' cod_clase,
       calidad,
       valor_pesos
  from av30_param_construccion.calidad
 where id_proceso = -1
   and cod_clase = 'SB';

-- cambios a mano en espera de programacion
insert into av30_catastro_ext.predio(
       id_proceso,
       rol)
select p.id_proceso,
       p.rol
  from avaluo30.v_proceso_export s
  join av30_catastro.predio p -- predio catastro
         on p.id_proceso = s.id_catastro;

update av30_catastro_ext.predio pe
  join (
select p.id_proceso,
       p.rol,
       count(*) cnt
  from avaluo30.v_proceso_export s
  join av30_catastro.predio p -- predio catastro
         on p.id_proceso = s.id_catastro
  join av30_catastro.linea l
         on l.id_proceso = s.id_catastro
        and l.rol = p.rol
        and l.tipo_construccion = 1
 group by 1, 2) t
         on t.id_proceso = pe.id_proceso
        and t.rol = pe.rol
   set pe.num_lineas_construccion = cnt;

update av30_catastro_ext.predio pe
  join (
select p.id_proceso,
       p.rol,
       count(*) cnt
  from avaluo30.v_proceso_export s
  join av30_catastro.predio p -- predio catastro
         on p.id_proceso = s.id_catastro
  join av30_catastro.linea l
         on l.id_proceso = s.id_catastro
        and l.rol = p.rol
        and l.tipo_terreno = 1
 group by 1, 2) t
         on t.id_proceso = pe.id_proceso
        and t.rol = pe.rol
   set pe.num_lineas_terreno = cnt;

alter table av30_catastro.predio 
    change superficie superficie decimal(12,2) not null,
    change superficie_terreno superficie_terreno decimal(12,2),
    change superficie_construccion superficie_construccion decimal(12,2),
    change superficie_partes superficie_partes decimal(12,2),
    change volumen_construccion volumen_construccion decimal(12,2);

alter table av30_catastro.predio
    drop column superficie_agregada;

alter table av30_catastro.predio
    add superficie_agregada decimal(12,2) as (coalesce(superficie_partes, superficie_terreno, superficie));

alter table av30_catastro_ext.predio 
    add sector varchar(3);

-- 14/11/2023:

-- actualizacion a mano de av30_catastro.giro.cuota_sin_alza_gradual
-- (no se por que no se actualizo desde procesamiento de cat_ins_contribuciones,
--  hay que revisar la secuencia de las operaciones)
    update av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_proceso = s.id
           and p.tipo in ('RI', 'RP')
           -- and p.cod_comuna = '01101'
      join av30_proceso.tasas t
            on t.eac = s.eac
           and t.cod_comuna = p.cod_comuna
           and t.cod_destino = p.cod_destino
           and t.tasa1 > 0
      join av30_catastro.giro g
            on g.id_proceso = s.id
           and g.rol = p.rol
       set g.cuota_sin_alza_gradual = 
           round((
           t.tasa1 *
           greatest(0,
                    least(p.avaluo, coalesce(t.avaluo2, p.avaluo))
                    - greatest(coalesce(p.avaluo_exento, 0), coalesce(t.avaluo1, 0)))
           + 
           coalesce(t.tasa2, 0) *
           greatest(0,
                    p.avaluo
                    - greatest(coalesce(p.avaluo_exento, 0), coalesce(t.avaluo2, p.avaluo)))
           )
           * 0.01 -- tasas son porcentajes (en calculo SAG en simulacion, 
                  -- hay un round luego de esto)
           * 0.5) -- cuota semestral       
     where s.id = 74;

-- 17/11/2023:

    insert into av30_catastro.giro(
           id_proceso,
           rol,
           avaluo,
           avaluo_exento,
           cuota_sin_alza_gradual,
           nuevo
           )
    select p.id_proceso,
           p.rol,
           p.avaluo,
           coalesce(p.avaluo_exento, 0),
           round((
           t.tasa1 *
           greatest(0,
                    least(p.avaluo, coalesce(t.avaluo2, p.avaluo))
                    - greatest(coalesce(p.avaluo_exento, 0), coalesce(t.avaluo1, 0)))
           + 
           coalesce(t.tasa2, 0) *
           greatest(0,
                    p.avaluo
                    - greatest(coalesce(p.avaluo_exento, 0), coalesce(t.avaluo2, p.avaluo)))
           )
           * 0.01 -- tasas son porcentajes (en calculo SAG en simulacion, 
                  -- hay un round luego de esto)
           * 0.5),-- cuota semestral
           '1'    -- nuevo
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_proceso = s.id
           and p.tipo in ('RI', 'RP')
      join av30_proceso.tasas t
            on t.eac = s.eac
           and t.cod_comuna = p.cod_comuna
           and t.cod_destino = p.cod_destino
           and t.tasa1 = 0
     where s.id = 74;

-- 21/11/2023:

-- set valores vigentes para clase 8 (alternativa: call update_valores_suelo_sim(46, '8'))
    update av30_param_suelo.valor_suelo d -- destino
      join av30_param_suelo.valor_suelo o -- origen
            on o.id_proceso = 46
           and o.cod_comuna = d.cod_comuna
           and o.sector = d.sector
           and o.clase = d.clase
       set d.valor = o.valor
     where d.id_proceso = -1
       and d.clase = '8';

-- para revisar resultado
select o.cod_comuna,
       o.sector,
       o.clase,
       o.valor,
       d.valor
      from av30_param_suelo.valor_suelo d -- destino
      join av30_param_suelo.valor_suelo o -- origen
            on o.id_proceso = 46
           and o.cod_comuna = d.cod_comuna
           and o.sector = d.sector
           and o.clase = d.clase
     where d.id_proceso = -1
       and d.clase = '8'
     order by 1, 2, 3;

-- set valor(clase 29) = valor(clase 28), para region Punta Arenas
update av30_param_suelo.valor_suelo d -- destino
  join av30_param_suelo.valor_suelo o -- origen
        on o.id_proceso = -1
       and o.cod_comuna = d.cod_comuna
       and o.sector = d.sector
       and o.clase = '28'
  join av30_general.comuna c 
        on c.codigo = d.cod_comuna 
  join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional 
       and dr.nombre = 'PUNTA ARENAS'
   set d.valor = o.valor
 where d.id_proceso = -1
   and d.clase = '29';

-- para revisar resultado
select o.cod_comuna,
       o.sector,
       o.clase,
       o.valor,
       d.valor
  from av30_param_suelo.valor_suelo d -- destino
  join av30_param_suelo.valor_suelo o -- origen
        on o.id_proceso = -1
       and o.cod_comuna = d.cod_comuna
       and o.sector = d.sector
       and o.clase = '28'
  join av30_general.comuna c 
        on c.codigo = d.cod_comuna 
  join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional 
       and dr.nombre = 'PUNTA ARENAS'
 where d.id_proceso = -1
   and d.clase = '29'
 order by 1, 2, 3;

-- set valor(sector 2) = valor(sector 1), para comunas 12101 (Puerto Natales) y 12202 (Río Verde)
update av30_param_suelo.valor_suelo d -- destino
  join av30_param_suelo.valor_suelo o -- origen
        on o.id_proceso = -1
       and o.cod_comuna = d.cod_comuna
       and o.sector = '1'
       and o.clase = d.clase
       and o.valor <> d.valor
   set d.valor = o.valor
 where d.id_proceso = -1
   and d.cod_comuna in ('12101', '12202')
   and d.sector <> '1';

-- para revisar resultado
select o.cod_comuna,
       o.clase,
       o.sector,
       o.valor,
       d.sector,
       d.valor
  from av30_param_suelo.valor_suelo d -- destino
  join av30_param_suelo.valor_suelo o -- origen
        on o.id_proceso = -1
       and o.cod_comuna = d.cod_comuna
       and o.sector = '1'
       and o.clase = d.clase
       and o.valor <> d.valor
 where d.id_proceso = -1
   and d.cod_comuna in ('12101', '12202')
   and d.sector <> '1'
 order by 1, 2, 3;

-- 29/11/2023:

create table sne_otros as
select s.rol
  from av30_param_predio.sne s
  left join av30_param_terreno.datos_linea l
        on l.id_proceso = s.id_proceso 
       and l.rol = s.rol 
 where s.id_proceso = 9
   and l.rol is null;

alter table sne_otros add column cod_comuna varchar(5);
alter table sne_otros add column cod_ah varchar(6);

update sne_otros set cod_comuna = substr(rol, 1, 5);

update sne_otros o
  join av30_muestras.muestra m
        on m.rol = o.rol
   set o.cod_ah = m.cod_ah
 where o.cod_ah is null; 

alter table sne_otros add index idx_otr_rol(rol);

select 'rol',
       'comuna',
       'area_homogenea'
 union all
select *
  from (
select s.rol,
       substring(s.rol, 1, 5) comuna,
       coalesce(l.cod_ah, o.cod_ah, '') cod_ah
  from av30_param_predio.sne s
  left join av30_param_terreno.datos_linea l
        on l.id_proceso = s.id_proceso 
       and l.rol = s.rol 
  left join sne_otros o
        on o.rol = s.rol
       and o.cod_ah is not null 
 where s.id_proceso = 9
 order by 1) t
  into outfile 'E:/REAV_SNE_2024/salidas/sne.csv' 
fields terminated by ';' 
 lines terminated by '\n';

select 'rol',
       'cod_dr',
       'dr',
       'cod_comuna',
       'comuna',
       'area_homogenea'
 union all
select *
  from (
select s.rol,
       dr.codigo cod_dt,
       dr.nombre dr,
       substring(s.rol, 1, 5) cod_comuna,
       c.nombre comuna,
       coalesce(l.cod_ah, o.cod_ah, '') cod_ah
  from av30_param_predio.sne s
  join av30_general.comuna c
        on c.codigo = substring(s.rol, 1, 5)
  join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional 
  left join av30_param_terreno.datos_linea l
        on l.id_proceso = s.id_proceso 
       and l.rol = s.rol 
  left join sne_otros o
        on o.rol = s.rol
       and o.cod_ah is not null 
 where s.id_proceso = 9
 order by 1) t
  into outfile 'E:/REAV_SNE_2024/salidas/sne_muestras.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 01/12/2023:

-- eliminacion de predio de catastro
delete from av30_catastro.predio where id_proceso = 74 and rol = '121010101400022';

-- 05/12/2023:

-- uso de parametros de suelo de simulacion 29 (id 90):
delete from av30_param_suelo.valor_suelo
 where id_proceso = -1;
insert into av30_param_suelo.valor_suelo(
       id_proceso,
       cod_comuna,
       sector,
       clase,
       valor
)
select -1 id_proceso,
       cod_comuna,
       sector,
       clase,
       valor
  from av30_param_suelo.valor_suelo
 where id_proceso = 90;

-- carga de archivo Escenarios_Clase8_v1.xlsx
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/cambios_valor_suelo.csv'
into table av30_stage.valor_suelo
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @dr,
    @comuna,
    @cod_comuna,
    @sector,
    @clase,
    @comuna_sector,
    @comuna_sector_clase,
    @valor_20ene,
    @valor_30nov,
    @variacion,
    valor1,
    valor2,
    valor3,
    @dummy1,
    @dummy2,
    @dummy3,
    @dummy4,
    @dummy5,
    @dummy6
)
set cod_comuna = lpad(@cod_comuna, 5, '0'),
    sector = cast(cast(@sector as unsigned) as char),
    clase = trim(@clase);

-- actualizacion parametros
update av30_param_suelo.valor_suelo p
  join av30_stage.valor_suelo s
        on s.cod_comuna = p.cod_comuna 
       and s.sector = p.sector 
       and s.clase = p.clase
   set p.valor = round(s.valor1 * 36028.1)
 where p.id_proceso = -1;

-- comparacion diferencias con simulacion base
select p.cod_comuna,
       p.sector,
       p.clase,
       s.valor valor_bak,
       p.valor
  from av30_param_suelo.valor_suelo p
  join av30_param_suelo.valor_suelo s
        on s.id_proceso = 90
       and s.cod_comuna = p.cod_comuna
       and s.sector = p.sector
       and s.clase = p.clase
       and s.valor <> p.valor
 where p.id_proceso = -1
 order by 1, 2, 3;

-- 07/12/2023:

-- modificaciones manuales a catastro (id 101) (TODO: automatizar!)

update av30_catastro.predio 
   set avaluo_exento = avaluo_exento_dw 
 where id_proceso = 101 
   and coalesce(avaluo_exento_dw, 0) <> coalesce(avaluo_exento, 0)
   and avaluo_exento is null;

insert into av30_catastro.predio_avaluo_ajust (
       id_proceso,
       rol,
       avaluo_terreno,
       avaluo_construccion,
       avaluo,
       avaluo_exento)
select s.id,
       p.rol,
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_terreno),
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_construccion),
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo),
       round(coalesce(case when p.moneda_avaluo_exento_dw = eac.moneda then 1.0 else ipc_av_ex_vigente.factor_actualizacion end, ipc.factor_actualizacion, 1) * p.avaluo_exento_dw)
  from av30_proceso.proceso s
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = s.id
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_av_ex_vigente
        on ipc_av_ex_vigente.moneda1 = p.moneda_avaluo_exento_dw
       and ipc_av_ex_vigente.moneda2 = eac.moneda
 where s.id = 101;

insert into av30_catastro.cuota_sag(
    id_proceso,
    rol,
    cuota_sin_alza_gradual
)
select a.id_proceso,
       a.rol,
       round((
           t.tasa1 *
           greatest(0,
                    least(a.avaluo, coalesce(t.avaluo2, a.avaluo))
                    - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo1, 0)))
           + 
           coalesce(t.tasa2, 0) *
           greatest(0,
                    a.avaluo
                    - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo2, a.avaluo)))
           )
           * 0.01 -- tasas son porcentajes (en calculo SAG en simulacion, 
                  -- hay un round luego de esto)
           * 0.5)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_proceso = s.id
       and p.tipo in ('RI', 'RP')
  join av30_catastro.predio_avaluo_ajust a
        on a.id_proceso = s.id
       and a.rol = p.rol
  join av30_proceso.tasas t
        on t.eac = s.eac
       and t.cod_comuna = p.cod_comuna
       and t.cod_destino = p.cod_destino
 where s.id = 101
   and t.tasa1 *
       greatest(0,
                least(a.avaluo, coalesce(t.avaluo2, a.avaluo))
                - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo1, 0)))
       + 
       coalesce(t.tasa2, 0) *
       greatest(0,
                a.avaluo
                - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo2, a.avaluo)))
       > 0;

-- 14/12/2023:

-- set valor(clase 29) = valor(clase 28), para region Punta Arenas
update av30_param_suelo.valor_suelo d -- destino
  join av30_param_suelo.valor_suelo o -- origen
        on o.id_proceso = -1
       and o.cod_comuna = d.cod_comuna
       and o.sector = d.sector
       and o.clase = '28'
  join av30_general.comuna c 
        on c.codigo = d.cod_comuna 
  join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional 
       and dr.nombre = 'PUNTA ARENAS'
   set d.valor = o.valor
 where d.id_proceso = -1
   and d.clase = '29';

-- para revisar resultado
select o.cod_comuna,
       o.sector,
       o.clase,
       o.valor,
       d.valor
  from av30_param_suelo.valor_suelo d -- destino
  join av30_param_suelo.valor_suelo o -- origen
        on o.id_proceso = -1
       and o.cod_comuna = d.cod_comuna
       and o.sector = d.sector
       and o.clase = '28'
  join av30_general.comuna c 
        on c.codigo = d.cod_comuna 
  join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional 
       and dr.nombre = 'PUNTA ARENAS'
 where d.id_proceso = -1
   and d.clase = '29'
 order by 1, 2, 3;

-- 18/12/2023:
alter table av30_simulacion.predio_exencion_destino drop primary key;
alter table av30_simulacion.predio_exencion_destino add primary key(id_proceso, rol, cod_destino);

update av30_param_predio.sne s 
  join av30_param_predio.sne p
        on p.id_proceso = -1
       and p.rol = s.rol 
   set s.aplica_reavaluo = p.aplica_reavaluo,
       s.aplica_sobretasa = p.aplica_sobretasa 
 where s.id_proceso = 119
   and s.aplica_reavaluo is null 
   and s.aplica_sobretasa is null;

    insert into av30_simulacion.cuota_semestral(
           id_proceso,
           rol,
           es_futuro,
           ano_eac,
           cuota,
           sin_alza_gradual,
           neta_calc,
           adicional_calc,
           sobretasa_calc,
           neta_bam,
           adicional_bam,
           sobretasa_bam)
    select s.id,
           p.rol,
           cb.es_futuro,
           e.ano,
           1,
           -- cuota sin alza gradual
           sag.cuota_semestral,
           -- contribucion neta calculada
           case when cb.es_futuro = 1
                then round(sag.cuota_semestral / 2) * 2
                -- else round(least(sag.cuota_semestral, round(cb.cuota_base * 1.25)) / 2) * 2
                else round(least(sag.cuota_semestral, round(cb.cuota_base * (1 + e.max_incremento_cuota_1))) / 2) * 2
           end,
           -- contribucion adicional calculada
           -- case when l_incluye_adicional_025 = 0
           --     then 0
           --     else
                   round(
                       round(
                           round(
                               0.00025            -- factor contribucion adicional
                               * greatest(0, cb.avaluo - greatest(cb.avaluo_exento, coalesce(cb.piso_avaluo_tasa2, 0))))
                           / 2)                   -- obtiene cuota semestral
                       / 2) * 2,                  -- redondea a par superior
           --    end,
           -- sobretasa calculada
           case when sne.id_proceso is not null
                 and n.id_proceso is null
                 and coalesce(p.cod_ubicacion, pc.cod_ubicacion) = 'U'
                 and not ((coalesce(pc.anulacion_sobretasa, '_') like '%T%' or
                           coalesce(pc.anulacion_sobretasa, '_') like '%U%'
                          ) 
                          and (p.tipo = 'BC' or coalesce(pc.tiene_bien_comun, 0) = 1)
                         ) 
                 and not ((coalesce(pc.tipo_abandono, '_') like '%F%' or
                           coalesce(pc.tipo_abandono, '_') like '%S%'
                          ) 
                          and (coalesce(pc.fin_periodo, 0) = 0 or pc.fin_periodo >= e.ano * 10 + 1) -- TODO: confirmar, flexibilizar el semestre!!
                         )
                 and sne.aplica_sobretasa = 'SI'
               then round(sag.cuota_semestral / 2) * 2
               else 0
           end,
           -- beneficio adulto mayor
           bam.contribucion_neta,
           bam.contribucion_adicional,
           bam.contribucion_sobretasa
      from av30_proceso.proceso s
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_catastro.predio pc
            on pc.id_proceso = s.id_catastro
      join av30_simulacion.predio p
            on p.id_proceso = s.id_avaluo
           and p.rol = pc.rol 
      join av30_simulacion.cuota_base cb
            on cb.id_proceso = s.id
           and cb.rol = p.rol 
      join av30_simulacion.cuota_sag sag
            on sag.id_proceso = s.id
           and sag.rol = p.rol 
      left join av30_param_giro.bam bam
            on bam.id_proceso = p.id_proceso
           and bam.rol = pc.rol_actual
      left join av30_param_predio.sne
            on sne.id_proceso = p.id_proceso
           and sne.rol = p.rol 
      left join av30_param_giro.sin_sobretasa n
            on n.id_proceso = p.id_proceso
           and n.rol = pc.rol_actual
     where s.id = 119;

        insert into av30_simulacion.cuota_semestral (
               id_proceso,
               rol,
               es_futuro,
               ano_eac,
               cuota,
               sin_alza_gradual,
               neta_calc,
               adicional_calc,
               sobretasa_calc)
        select c.id_proceso,
               c.rol,
               c.es_futuro,
               c.ano_eac,
               c.cuota + 1,
               c.sin_alza_gradual,
               -- round(least(round(c.neta_calc * 1.1), c.sin_alza_gradual) / 2) * 2, 
               round(least(round(c.neta_calc * (1 + e.max_incremento_cuota_n)), c.sin_alza_gradual) / 2) * 2, 
               c.adicional_calc,
               c.sobretasa_calc
          from av30_proceso.proceso s
          join av30_proceso.eac e
                on e.eac = s.eac
          join av30_catastro.predio p
                on p.id_proceso = s.id_catastro
          join av30_simulacion.cuota_semestral c
                on c.id_proceso = s.id
               and c.rol = p.rol
               and c.cuota = 1
         where s.id = 119;

-- 19/12/2023:

delete from av30_param_terreno.area_homogenea
 where id_proceso = -1;

-- copiamos valorse area homogenea desde avaluo SNE anterior
-- (la columna valor_uf contiene el valor en $,
--  se uso UF=1, semestre_UF=0)
insert into av30_param_terreno.area_homogenea(
       id_proceso,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_pesos
)
select -1,
       cod_comuna,
       cod_ah,
       cod_ah,
       factor,
       superficie_maxima,
       valor_uf 
  from avaluo20.area_homogenea
 where area_homogenea.id_proceso = 6;

-- simulacion 0
update eac_operacion set eac = '15';
update av30_proceso.proceso 
   set eac = '15',
       es_simulacion0 = 1,
       usa_datos_catastro = 1,
       ano_depreciacion = 2023,
       factor_terreno = 1,
       factor_construccion = 1,
       moneda_terreno = 20221,
       moneda_construccion = 20221,
       moneda_simulacion = 20221,
       calcula_contribuciones = 1
 where id = -1;

-- simulacion normal
update av30_proceso.proceso 
   set eac = '15',
       es_simulacion0 = 0,
       usa_datos_catastro = 0,
       ano_depreciacion = null,
       factor_terreno = 1,
       factor_construccion = 1,
       moneda_terreno = 20232, -- REVISAR!!!
       moneda_construccion = 20221,
       moneda_simulacion = 20232,
       calcula_contribuciones = 1
 where id = -1;

-- tasa
update av30_param_giro.tasa
   set cod_comuna = 'AGR',
       cod_destino = 'AGR'
 where id_proceso = -1
   and cod_comuna is null
   and cod_destino is null;
update av30_param_giro.tasa
   set cod_comuna = null,
       cod_destino = null
 where id_proceso = -1
   and cod_comuna = 'SNE'
   and cod_destino = 'SNE';

-- establecemos catastro en uso como de EAC '15' (por ahora no tengo otra solucion)
update av30_proceso.proceso 
   set eac = '15'
 where id = 88;

-- agricola: load de valores suelo propuestos clase 8
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/propuesta_clase_8_DIC_18_v2.csv'
into table av30_stage.valor_suelo
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @dr,
    @comuna,
    @cod_comuna,
    @sector,
    @clase,
    valor1
)
set vers = '2',
    cod_comuna = lpad(@cod_comuna, 5, '0'),
    sector = cast(cast(@sector as unsigned) as char),
    clase = trim(@clase);

-- reponemos EAC 16, agricola
update eac_operacion set eac = '16';
update av30_proceso.proceso 
   set eac = '16',
       es_simulacion0 = 0,
       usa_datos_catastro = 0,
       ano_depreciacion = null,
       factor_terreno = 0.5,
       factor_construccion = 0.5,
       moneda_terreno = 20232,
       moneda_construccion = 20221,
       moneda_simulacion = 20232,
       calcula_contribuciones = 1
 where id = -1;

-- tasa = 1
update av30_param_giro.tasa
   set cod_comuna = 'SNE',
       cod_destino = 'SNE'
 where id_proceso = -1
   and cod_comuna is null
   and cod_destino is null;
update av30_param_giro.tasa
   set cod_comuna = null,
       cod_destino = null
 where id_proceso = -1
   and cod_comuna = 'AGR'
   and cod_destino = 'AGR';
update av30_param_giro.tasa
   set tasa = 1
 where id_proceso = -1
   and cod_comuna is null
   and cod_destino is null 
   and avaluo_desde > 0;

update av30_proceso.proceso 
   set simulacion = 48,
       descripcion = 'sim 48, catastro 07/12/2023, terr 18/12/2023 (clase 29 -> 28, clase suelo 8 -> propuesta 2) * 0.5 , constr 2022/1 * 0.5, tasa 1.0%'
 where id = 128
   and simulacion = 65;

update av30_param_terreno.datos_linea dl 
   set factor_excepcion = null
 where id_proceso = -1
   and factor_excepcion = 0;

-- 20/12/2023

update av30_proceso.proceso
   set es_simulacion0 = 0,
       descripcion = 'catastro SNE 20 diciembre 2023',
       ano_depreciacion = null,
       moneda_terreno = 20232,
       moneda_simulacion = 20232,
       usa_datos_catastro = 0
 where id = 163;

create table tmp_padres as
select distinct rol_padre
  from av30_catastro.predio
 where id_proceso = 163
   and rol_padre is not null;

update av30_catastro.predio p
   set tipo = 'RP'
 where id_proceso = 163
   and rol in (
select rol_padre
  from tmp_padres);

insert into av30_catastro.predio_avaluo_ajust (
       id_proceso,
       rol,
       avaluo_terreno,
       avaluo_construccion,
       avaluo,
       avaluo_exento)
select s.id,
       p.rol,
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_terreno),
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_construccion),
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo),
       round(coalesce(case when p.moneda_avaluo_exento_dw = eac.moneda then 1.0 else ipc_av_ex_vigente.factor_actualizacion end, ipc.factor_actualizacion, 1) * p.avaluo_exento_dw)
  from av30_proceso.proceso s
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = s.id
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_av_ex_vigente
        on ipc_av_ex_vigente.moneda1 = p.moneda_avaluo_exento_dw
       and ipc_av_ex_vigente.moneda2 = eac.moneda
 where s.id = 163;
 
insert into av30_catastro.cuota_sag(
    id_proceso,
    rol,
    cuota_sin_alza_gradual
)
select a.id_proceso,
       a.rol,
       round((
           t.tasa1 *
           greatest(0,
                    least(a.avaluo, coalesce(t.avaluo2, a.avaluo))
                    - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo1, 0)))
           + 
           coalesce(t.tasa2, 0) *
           greatest(0,
                    a.avaluo
                    - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo2, a.avaluo)))
           )
           * 0.01 -- tasas son porcentajes (en calculo SAG en simulacion, 
                  -- hay un round luego de esto)
           * 0.5)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_proceso = s.id
       and p.tipo in ('RI', 'RP')
  join av30_catastro.predio_avaluo_ajust a
        on a.id_proceso = s.id
       and a.rol = p.rol
  join av30_proceso.tasas t
        on t.eac = s.eac
       and t.cod_comuna = p.cod_comuna
       and t.cod_destino = p.cod_destino
 where s.id = 163
   and t.tasa1 *
       greatest(0,
                least(a.avaluo, coalesce(t.avaluo2, a.avaluo))
                - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo1, 0)))
       + 
       coalesce(t.tasa2, 0) *
       greatest(0,
                a.avaluo
                - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo2, a.avaluo)))
       > 0;

delete from av30_param_terreno.area_homogenea 
 where id_proceso = -1;
 
insert into av30_param_terreno.area_homogenea(
       id_proceso,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_pesos
)
select -1,
       v.cod_comuna,
       v.cod_ah,
       v.cod_ah,
       1,
       v.superficie_maxima,
       round(v.valor * 36028.1)
  from av30_stage.area_homogenea v
  left join av30_stage.area_homogenea a
        on a.vers = '2'
       and a.cod_comuna = v.cod_comuna
       and a.cod_ah = v.cod_ah
 where v.vers = 'V'
   and a.vers is null;

insert into av30_param_terreno.area_homogenea(
       id_proceso,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_pesos
)
select -1,
       v.cod_comuna,
       v.cod_ah,
       v.cod_ah,
       1,
       v.superficie_maxima,
       round(v.valor * 36028.1 * 0.6)
  from av30_stage.area_homogenea v
 where v.vers = '2';

-- 21/12/2023

-- nueva simulacion SNE 2024
delete from av30_param_terreno.area_homogenea 
 where id_proceso = -1;
insert into av30_param_terreno.area_homogenea(
       id_proceso,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_pesos
)
select -1,
       v.cod_comuna,
       v.cod_ah,
       v.cod_ah,
       v.factor,
       v.superficie_maxima,
       v.valor_pesos
  from av30_param_terreno.area_homogenea v
  left join av30_stage.area_homogenea a
        on a.vers = '2'
       and a.cod_comuna = v.cod_comuna
       and a.cod_ah = v.cod_ah
 where v.id_proceso = 159
   and a.vers is null;
insert into av30_param_terreno.area_homogenea(
       id_proceso,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_pesos
)
select -1,
       v.cod_comuna,
       v.cod_ah,
       v.cod_ah,
       1,
       v.superficie_maxima,
       round(v.valor * 36028.1 * 0.6)
  from av30_stage.area_homogenea v
 where v.vers = '2';

-- correccion catastro
update av30_catastro.linea
   set factor_excepcion = null
 where id_proceso = 163
   and factor_excepcion = 0;

-- 29/12/2023
update av30_catastro.predio p 
   set p.tipo = 'BC'
 where p.id_proceso = 163
   and p.rol = '052010046390001';

-- 03/01/2024

-- corrige ubicacion
update av30_simulacion.predio ps
  join v_ultima_simulacion s
        on s.id_avaluo = ps.id_proceso 
  join av30_catastro.predio p 
        on p.id_proceso = s.id_catastro 
       and p.rol = ps.rol
  left join av30_param_predio.sne sne
        on sne.id_proceso = s.id_avaluo 
       and sne.rol = p.rol
   set ps.cod_ubicacion = coalesce(sne.cambio_ubicacion, p.cod_ubicacion)
 where ps.cod_ubicacion <> coalesce(sne.cambio_ubicacion, p.cod_ubicacion);

-- corrige superficie_partes -> superficie agregada
update av30_catastro.predio p 
  join v_ultima_simulacion s
        on p.id_proceso = s.id_catastro 
   set p.superficie_partes = p.superficie
 where p.tipo = 'RI'
   and p.superficie <> p.superficie_agregada;

-- corrige superficie
update av30_catastro.predio p
   set p.superficie_terreno = p.superficie_terreno / 10000.0,
       p.superficie = p.superficie / 10000.0
 where p.id_proceso = 184
   and p.rol in ('043030027000551', '063020031200013');
update av30_catastro.linea l
   set l.superficie = l.superficie / 10000.0
 where l.id_proceso = 184
   and l.rol in ('043030027000551', '063020031200013')
   and l.tipo_terreno = 1;

-- carga datos mantenedor
load data infile 'E:/REAV_SNE_2024/MANTENEDOR_AH/20240103/BRSIMPRD.txt' 
into table av30_stage.datos_predio
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 rol = substr(@linea, 1, 15),
 cod_ah = substr(@linea, 16, 6),
 factor_guia_terreno = convert(substr(@linea, 22, 4), decimal(4)) / 100.0,
 factor_excepcion = convert(substr(@linea, 26, 4), decimal(4)) / 100.0,
 cod_excepcion = substr(@linea, 30, 2);
delete 
  from av30_param_terreno.datos_linea
 where id_proceso = -1
   and rol is not null
   and num_linea is null;
insert into av30_param_terreno.datos_linea(
       rol,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno
)
select d.rol,
       d.cod_ah,
       d.cod_excepcion,
       d.factor_excepcion,
       d.factor_guia_terreno
  from av30_stage.datos_predio d
  left join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = d.rol
  join av30_catastro.predio p 
        on p.id_proceso = 163
       and p.rol = coalesce(rcc.rol_cnp, d.rol);
update av30_param_terreno.datos_linea dl 
   set factor_excepcion = null
 where id_proceso = -1
   and factor_excepcion = 0;

-- cambio de tasa
update av30_param_giro.tasa
   set tasa = 1.241
 where id_proceso = -1
   and cod_comuna is null 
   and cod_destino is null
   and avaluo_hasta is null;

-- recarga de giro
load data infile 'E:/REAV_SNE_2024/PLANOS_CATASTRO_BBRR/BBRR_GIRO_SEMESTRAL.csv'
into table av30_stage.giro
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    comuna_actual,
    manzana_actual,
    predio_actual,
    @neta_sem,
    @adicional_sem,
    @sobretasa_sem,
    @sobret_0275_sem,
    @aseo_sem
)
set neta_sem = nullif(@neta_sem, ''),
    adicional_sem = nullif(@adicional_sem, ''),
    sobretasa_sem = nullif(@sobretasa_sem, ''),
    sobret_0275_sem = nullif(@sobret_0275_sem, ''),
    aseo_sem = nullif(@aseo_sem, '');
delete from av30_catastro.cuota where id_proceso = 163;
    insert into av30_catastro.cuota (
           id_proceso,
           rol,
           num_cuota,
           neta,
           sobretasa,
           adicional,
           total)
    select 163,
           rol,
           1,
           neta_sem,
           sobretasa_sem,
           adicional_sem,
           coalesce(neta_sem, 0) + coalesce(sobretasa_sem, 0) + coalesce(adicional_sem, 0)
      from av30_stage.giro;

-- 04/01/2023

-- estandarizacion de datos
update av30_param_predio.sne
   set aplica_reavaluo = case when aplica_reavaluo = 'SI' then '1' else '0' end,
       aplica_sobretasa = case when aplica_sobretasa = 'SI' then '1' else '0' end
 where id_proceso = -1;

-- predios sin sobretasa
update av30_param_giro.sin_sobretasa 
   set id_proceso = -2
 where id_proceso = -1; 
insert into av30_param_giro.sin_sobretasa(id_proceso, rol)
select -1,
       rol
  from av30_param_predio.sne
 where id_proceso = -1
   and aplica_sobretasa = '0';

-- 05/01/2024

-- cambios de ubicacion
insert into av30_param_predio.ubicacion(
       id_proceso,
       rol,
       cod_ubicacion
       )
select -1, 
       sne.rol,
       sne.cambio_ubicacion 
  from v_ultima_simulacion s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro 
  join av30_param_predio.sne sne
        on sne.id_proceso = -1
       and sne.rol = p.rol
 where p.id_proceso = 163
   and sne.cambio_ubicacion is not null;

-- cuota SAG vigente -> par
update av30_catastro.cuota_sag s
  join av30_general.comuna c 
        on c.codigo = substr(s.rol, 1, 5)
   set s.cuota_sin_alza_gradual = s.cuota_sin_alza_gradual + 1
 where s.id_proceso = 163
   and s.cuota_sin_alza_gradual <> round(s.cuota_sin_alza_gradual / 2) * 2;

-- 08/01/2024:

-- export lista de predios
select sne.rol
  from av30_param_predio.sne sne
  left join av30_stage.predios_a_eliminar e
        on e.rol = sne.rol
 where sne.id_proceso = -1         -- 147.872
   and sne.aplica_reavaluo = 1     -- 140.966
   and e.rol is null               -- 140.563
 order by sne.rol
  into outfile 'E:/REAV_SNE_2024/salidas/predios.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 09/01/2024:

-- se eliminan 31 predios
load data infile 'E:/REAV_SNE_2024/param/31-rolesAG_Extraccion_post_declaracion_SNE_2024.csv'
into table av30_stage.predios_a_eliminar
fields terminated by '|'
lines terminated by '\n'
(@linea)
set fecha = '2024-01-09',
    rol = lpad(@linea, 15, '0');

-- 10/01/2024:

-- nuevo mantenedor
load data infile 'E:/REAV_SNE_2024/MANTENEDOR_AH/20240110/BRSIMPRD.txt' 
into table av30_stage.datos_predio
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 vers = '01/10',
 rol = substr(@linea, 1, 15),
 cod_ah = substr(@linea, 16, 6),
 factor_guia_terreno = convert(substr(@linea, 22, 4), decimal(4)) / 100.0,
 factor_excepcion = convert(substr(@linea, 26, 4), decimal(4)) / 100.0,
 cod_excepcion = substr(@linea, 30, 2);

-- limpieza datos_linea
delete 
  from av30_param_terreno.datos_linea
 where id_proceso = -1
   and rol is not null
   and num_linea is null;

-- nuevos datos_linea -- PENDIENTE, ESPERAR NUEVO CATASTRO!!!
insert into av30_param_terreno.datos_linea(
       rol,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno
)
select d.rol,
       d.cod_ah,
       d.cod_excepcion,
       case when d.factor_excepcion = 0 then null else d.factor_excepcion end,
       d.factor_guia_terreno
  from av30_stage.datos_predio d
  left join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = d.rol
  join av30_catastro.predio p 
        on p.id_proceso = 212
       and p.rol = coalesce(rcc.rol_cnp, d.rol)
 where d.vers = '01/10';

-- 11/01/2024

update av30_catastro.predio_avaluo_ajust
   set id_proceso = -212
 where id_proceso = 212;

update av30_catastro.cuota_sag
   set id_proceso = -212
 where id_proceso = 212;

-- 12/01/2024

update av30_catastro.predio_avaluo_ajust
   set id_proceso = -184
 where id_proceso = 184;

update av30_catastro.cuota_sag
   set id_proceso = -184
 where id_proceso = 184;

-- 15/01/2024:

-- param agr (TODO: proc que defina param a partir de proceso,
--                  otro proc que compare,
--                  y una vista que indique param)
update av30_proceso.proceso p
   set eac = '16',
       factor_terreno = 0.6,
       factor_construccion = 0.5,
       beneficio_casa_patronal = 10633717,
       moneda_terreno = 20232
 where id = -1;
update eac_operacion set eac = '16';
update av30_param_giro.tasa 
   set cod_comuna = 'SNE',
       cod_destino = 'SNE'
 where id_proceso = -1
   and cod_comuna is null 
   and cod_destino is null;
update av30_param_giro.tasa 
   set cod_comuna = null,
       cod_destino = null
 where id_proceso = -1
   and cod_comuna = 'AGR' 
   and cod_destino = 'AGR';
update av30_param_construccion.grupo_comunas
   set factor = 1.0
 where id_proceso = -1;

-- 16/01/2024:

-- param SNE
update av30_proceso.proceso 
   set eac = '17',
       factor_terreno = 1,
       factor_construccion = 1,
       beneficio_casa_patronal = 0,
       moneda_terreno = 20221
 where id = -1;
update eac_operacion set eac = '17';
update av30_param_giro.tasa 
   set cod_comuna = 'AGR',
       cod_destino = 'AGR'
 where id_proceso = -1
   and cod_comuna is null 
   and cod_destino is null;
update av30_param_giro.tasa 
   set cod_comuna = null,
       cod_destino = null
 where id_proceso = -1
   and cod_comuna = 'SNE' 
   and cod_destino = 'SNE';
update av30_param_construccion.grupo_comunas
   set factor = 1.1 - cast(cod_grupo_comunas as decimal(1,0)) / 10.0
 where id_proceso = -1;

-- 18/01/2024

-- carga de nomina SNE final (tiene duplicaciones)

alter table av30_stage.datos_predio drop primary key;

load data infile 'E:/REAV_SNE_2024/param/FINAL_REAV_SNE_2024.csv'
into table av30_stage.datos_predio
fields terminated by ';'
lines terminated by '\n'
(rol, @dummy)
set vers = 'sne10';

insert into av30_stage.datos_predio(rol, vers)
select distinct rol, 'sne11'
  from av30_stage.datos_predio
 where vers = 'sne10';

delete from av30_stage.datos_predio
 where vers = 'sne10';
 
update av30_stage.datos_predio
   set vers = 'sne10'
 where vers = 'sne11';
 
alter table av30_stage.datos_predio add primary key(rol, vers);

-- carga de datos de mantenedor, casos especiales (no estan todavia en catastro)

insert into av30_param_terreno.datos_linea(
       rol,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno
)
select d.rol,
       d.cod_ah,
       d.cod_excepcion,
       case when d.factor_excepcion = 0 then null else d.factor_excepcion end,
       d.factor_guia_terreno
  from av30_stage.datos_predio d
 where d.vers = '01/18'
   and d.rol in (
           '033010013490037',
           '053070025390667',
           '084010153370001',
           '084010153370002',
           '084070004790008',
           '092160011990336',
           '142010018270001',
           '146010200470003',
           '146010200470004',
           '164010620070006'
       );

-- 19/01/2024

-- correccion monto exencion actual en tasa agricola
  update av30_param_giro.tasa
     set avaluo_hasta = 24222145
   where id_proceso = -1
     and cod_comuna is null 
     and cod_destino is null 
     and avaluo_desde = 0
     and avaluo_hasta > 0;
  update av30_param_giro.tasa
     set avaluo_desde = 24222145
   where id_proceso = -1
     and cod_comuna is null 
     and cod_destino is null 
     and avaluo_desde > 0
     and avaluo_hasta is null;

-- 23/01/2024

update av30_catastro.linea l 
   set l.cod_clase_bak = l.cod_clase,
       l.cod_clase = '28'
 where l.id_proceso  = 227
   and l.tipo_terreno = 1
   and l.cod_clase = '29';

-- falta equivalente a update anterior, para sector 2 -> 1

insert into av30_catastro.cuota (
       id_proceso,
       rol,
       num_cuota,
       neta,
       sobretasa,
       adicional,
       total)
select 227,
       rol,
       1,
       round(1.018 * neta_sem),
       round(1.018 * sobretasa_sem),
       round(1.018 * adicional_sem),
       round(1.018 * (coalesce(neta_sem, 0) + coalesce(sobretasa_sem, 0) + coalesce(adicional_sem, 0)))
  from av30_stage.giro;

-- 24/01/2024

load data infile 'E:/REAV_SNE_2024/param/SNE_TERRENO_20241.csv'
into table av30_stage.area_homogenea
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(@eac,
 @sepna,
 @cod_comuna,
 cod_ah,
 @valor0,
 @superficie_minima,
 @superficie_maxima,
 @valor1,
 @valor,
 @valor2
)
set 
 vers = 'F',  -- final
 cod_comuna = lpad(@cod_comuna, 5, '0'),
 superficie_minima = cast(trim(replace(@superficie_minima, '.', '')) as unsigned),
 superficie_maxima = cast(trim(replace(@superficie_maxima, '.', '')) as unsigned),
 valor = cast(trim(@valor) as unsigned);

-- 01/02/2024

insert into av30_catastro.direccion (rol, direccion) values('061090015300154', 'PC ALTO MANZANO 3 LT- 49');
insert into av30_catastro.direccion (rol, direccion) values('061090015300155', 'PC ALTO MANZANO 3 LT- 50');
insert into av30_catastro.direccion (rol, direccion) values('061090015300156', 'PC ALTO MANZANO 3 LT- 51');
insert into av30_catastro.direccion (rol, direccion) values('061090015300157', 'PC ALTO MANZANO 3 LT- 52');
insert into av30_catastro.direccion (rol, direccion) values('061090015300158', 'PC ALTO MANZANO 3 LT- 53');

update av30_param_giro.tasa 
   set avaluo_hasta = 45138468
 where id_proceso = -1
   and cod_comuna is null 
   and cod_destino is null 
   and tasa = 0;

update av30_param_giro.tasa 
   set avaluo_desde = 45138468
 where id_proceso = -1
   and cod_comuna is null 
   and cod_destino is null 
   and tasa > 0;

-- 02/02/2024

-- por error eliminé la tabla completa, perdí la historia de BAM!!!! (NUNCA MAS!!!!)
truncate table av30_param_giro.beneficio_adulto_mayor;

insert into av30_param_giro.beneficio_adulto_mayor (
       id_proceso,
       rol,
       contribucion_neta,
       contribucion_adicional,
       contribucion_sobretasa
)
values(-1,
       '131670344900018',
       42524,
       0,
       0
);

-- se eliminan 4 predios hijos
delete from av30_catastro.predio 
 where id_proceso = 245
   and rol in ('084011153570007', '084011153570008', '146010270670001', '146010270670002');

-- 06/02/2024:

insert into av30_catastro.propietario (rol, propietario) values('072030008100281', 'ZUNIGA MUNOZ JUANA MARIA Y OTROS');
insert into av30_catastro.propietario (rol, propietario) values('081090133000004', 'MUNOZ HERRERA VERONICA DEL CARMEN');
insert into av30_catastro.propietario (rol, propietario) values('081120011700190', 'ZUNIGA PAZ ARNOLDO DAVID');
insert into av30_catastro.propietario (rol, propietario) values('083060011400155', 'MUNOZ AGUAYO ELIDIA DEL CARMEN');
insert into av30_catastro.propietario (rol, propietario) values('092120044500108', 'COMUNIDAD INDIGENA NEWEN ANT');
insert into av30_catastro.propietario (rol, propietario) values('103020015800729', 'INVERSIONES LATITUD 42 SUR SPA');

-- 07/02/2024:

insert into av30_proceso.param_proceso(
       nombre,
       eac,
       es_simulacion0,
       beneficio_casa_patronal,
       moneda_beneficio_casa_patronal,
       cuota_base_minima,
       moneda_cuota_base_minima,
       moneda_simulacion
)
select 'AGR',
       eac,
       es_simulacion0,
       beneficio_casa_patronal,
       20241,
       cuota_base_minima,
       20241,
       moneda_simulacion
  from av30_proceso.proceso p 
 where id = -1;

insert into av30_param_suelo.clase_suelo(codigo, nombre) values('1R', 'PRIMERA DE RIEGO');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('2R', 'SEGUNDA DE RIEGO');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('3R', 'TERCERA DE RIEGO');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('4R', 'CUARTA DE RIEGO');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('1',  'PRIMERA DE SECANO');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('2',  'SEGUNDA DE SECANO');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('3',  'TERCERA DE SECANO');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('4',  'CUARTA DE SECANO');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('5',  'QUINTA DE SECANO');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('6',  'SEXTA DE SECANO');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('7',  'SEPTIMA DE SECANO');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('8',  'OCTAVA DE SECANO');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('20', 'CLASE AGRICOLA 20');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('21', 'CLASE AGRICOLA 21');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('22', 'CLASE AGRICOLA 22');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('23', 'CLASE GANADERA 23');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('24', 'CLASE GANADERA 24');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('25', 'CLASE GANADERA 25');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('26', 'CLASE GANADERA 26');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('27', 'CLASE GANADERA 27');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('28', 'CLASE GANADERA 28');
insert into av30_param_suelo.clase_suelo(codigo, nombre) values('29', 'CLASE GANADERA 29');

-- 08/02/2024

insert into av30_proceso.param_proceso(
       nombre,
       eac,
       es_simulacion0,
       cuota_base_minima,
       moneda_cuota_base_minima,
       moneda_simulacion
)
select 'SNE',
       eac,
       es_simulacion0,
       cuota_base_minima,
       20241,
       moneda_simulacion
  from av30_proceso.proceso p 
 where id = -1;

-- 13/02/2024:

insert into av30_param_construccion.factor_construccion_comuna(
       id_factores_construccion_comuna,
       cod_grupo_comunas,
       factor)
select 1 id_factor,
       cod_grupo_comunas,
       factor
  from av30_param_construccion.grupo_comunas gc 
 where id_proceso = 274;

insert into av30_param_construccion.factor_construccion_comuna_en_grupo (
       id_factores_construccion_comuna,
       cod_comuna,
       cod_grupo_comunas)
select 1 id_factor,
       cod_comuna,
       cod_grupo_comunas
  from av30_param_construccion.comuna_grupo_comunas gc 
 where id_proceso = 274;

-- 14/02/2024:

insert into av30_param_construccion.valores_construccion (
       eac,
       tipo_moneda_montos,
       moneda_montos,
       descripcion,
       activo)
select s.eac,
       '$',
       s.moneda_construccion,
       case when s.eac = '16'
            then 'valores reav agrícola, moneda 2024/1, factor 0.5 incorporado'
            else 'valores reav SNE, moneda 2022/1'
       end,
       1
  from av30_proceso.proceso s
 where s.id in (253, 275)
 order by s.eac;

insert into av30_param_construccion.valor_construccion (
       id_valores_construccion,
       cod_clase,
       calidad,
       valor)
select case when s.eac = '16' then 1 else 2 end id,
       c.cod_clase,
       c.calidad,
       c.valor_pesos
  from av30_proceso.proceso s
  join av30_param_construccion.calidad c
        on c.id_proceso = s.id
 where s.id in (253, 275)
 order by 1, 2, 3;

-- 15/02/2024

insert into av30_param_terreno.valores_terreno(
       eac,
       tipo_moneda_montos,
       moneda_montos,
       descripcion,
       activo)
select s.eac,
       '$',
       s.moneda_terreno,
       'valores reav SNE 2024, moneda 2022/1',
       1
  from av30_proceso.proceso s
 where s.id = 276;

insert into av30_param_terreno.valor_terreno(
       id_valores_terreno,
       cod_comuna,
       cod_ah,
       valor
)
select 1,
       cod_comuna,
       cod_ah,
       valor_pesos 
  from av30_param_terreno.area_homogenea
 where id_proceso = 276;

-- 16/02/2024

insert into av30_param_suelo.valores_suelo(
       eac,
       tipo_moneda_montos,
       moneda_montos,
       descripcion,
       activo)
select s.eac,
       '$',
       s.moneda_terreno,
       'valores reav agrícola 2024, moneda 2024/1',
       1
  from av30_proceso.proceso s
 where s.id = 281;

insert into av30_param_suelo.valor_suelo (
       id_valores_suelo,
       cod_comuna,
       sector,
       clase,
       valor
)
select 1,
       cod_comuna,
       sector,
       clase,
       valor 
  from av30_param_suelo.valor_suelo
 where id_proceso = 281;

-- 19/02/2024

insert into av30_param_terreno.datos_terreno_predios(fecha_creacion, eac) values(sysdate(), '17');
insert into av30_param_terreno.datos_terreno_lineas (fecha_creacion, eac) values(sysdate(), '17');

insert into av30_param_terreno.datos_terreno_predio (
       id_terreno_predios,
       rol,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno)
select 1,
       coalesce(rcc.rol_cnp, d.rol),
       d.cod_ah,
       d.cod_excepcion,
       d.factor_excepcion,
       d.factor_guia_terreno
  from av30_param_terreno.datos_linea d
  left join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = d.rol
 where d.id_proceso = 283 
   and d.num_linea is null;

insert into av30_param_terreno.datos_terreno_linea (
       id_terreno_lineas,
       rol,
       num_linea,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno)
select 1,
       coalesce(rcc.rol_cnp, d.rol),
       d.num_linea,
       d.cod_ah,
       d.cod_excepcion,
       d.factor_excepcion,
       d.factor_guia_terreno
  from av30_param_terreno.datos_linea d
  left join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = d.rol
 where d.id_proceso = 283 
   and d.num_linea is not null;

-- 20/02/2024

insert into av30_param_construccion.factores_depreciacion(fecha_creacion, eac) values(sysdate(), 'varios');
insert into av30_param_construccion.factores_depreciacion (fecha_creacion, eac, id_ref) values(sysdate(), '16', 2);
insert into av30_param_construccion.factores_depreciacion (fecha_creacion, eac, id_ref) values(sysdate(), '17', 2);

insert into av30_param_construccion.factor_depreciacion (
       id_factores_depreciacion,
       cod_clase,
       depreciacion,
       max_depreciacion)
select 2,
       cod_clase,
       depreciacion,
       max_depreciacion 
  from av30_param_construccion.clase
 where id_proceso = 284;

insert into av30_param_construccion.clase_construccion(cod_clase, descripcion)
select cod_clase, descripcion
  from av30_param_construccion.clase
 where id_proceso = 284;

insert into av30_param_suelo.factores_distancia_camino(
       fecha_creacion,
       eac,
       activo)
select sysdate(),
       s.eac,
       1
  from av30_proceso.proceso s
 where s.id = 281;

insert into av30_param_suelo.factor_distancia_camino (
    id_factores_distancia_camino,
    cod_grupo_comunas,
    tipo_camino,
    distancia_desde,
    distancia_hasta,
    porcentaje_rebaja)
select 1,
    cod_grupo_comunas,
    tipo_camino,
    distancia_desde,
    distancia_hasta,
    porcentaje_deduccion
  from av30_param_suelo.rebaja_camino 
 where id_proceso = 281;

insert into av30_param_suelo.factor_distancia_camino_comuna  (
    id_factores_distancia_camino,
    cod_comuna,
    cod_grupo_comunas)
select 1,
    cod_comuna,
    cod_grupo_comunas
  from av30_param_suelo.comuna_grupo_comunas  
 where id_proceso = 281;

-- 21/02/2024

insert into av30_param_terreno.factores_altura(
       fecha_creacion,
       eac,
       activo)
select sysdate(),
       s.eac,
       1
  from av30_proceso.proceso s
 where s.id = 286;

insert into av30_param_terreno.factor_altura (
       id_factores_altura,
       cod_comuna,
       cod_ah,
       piso_desde,
       piso_hasta,
       factor)
select 1,
       cod_comuna,
       cod_ah,
       piso_desde,
       piso_hasta,
       factor
  from av30_param_terreno.z_factor_altura zfa 
 where id_proceso = 286;

insert into av30_param_terreno.factores_superficie (
       fecha_creacion,
       eac,
       activo)
select sysdate(),
       s.eac,
       1
  from av30_proceso.proceso s
 where s.id = 286;

insert into av30_param_terreno.factor_superficie  (
       id_factores_superficie,
       cod_comuna,
       cod_ah,
       superficie_desde,
       superficie_hasta,
       factor)
select 1,
       cod_comuna,
       cod_ah,
       superficie_desde,
       superficie_hasta,
       factor
  from av30_param_terreno.z_factor_superficie
 where id_proceso = 286;

-- 22/02/2024

insert into av30_param_giro.bam(
       fecha_creacion,
       eac,
       activo)
select sysdate(),
       s.eac,
       1
  from av30_proceso.proceso s
 where s.id = 300;

insert into av30_param_giro.bam_predio (
       id,
       rol,
       contribucion_neta,
       contribucion_adicional,
       contribucion_sobretasa)
select 1,
       rol,
       contribucion_neta,
       contribucion_adicional,
       contribucion_sobretasa
  from av30_param_giro.beneficio_adulto_mayor
 where id_proceso = 300;

-- actualizacion catastro agricola
delete from av30_catastro.cuota where id_proceso = -227;
update av30_catastro.cuota set id_proceso = -227 where id_proceso = 227;

insert into av30_param_giro.sin_sobretasa (
       fecha_creacion,
       eac,
       descripcion)
select sysdate(),
       s.eac,
       case when s.eac = '16'
            then 'valores reav agrícola'
            else 'valores reav SNE'
       end
  from av30_proceso.proceso s
 where s.id in (297, 305)
 order by s.eac;

insert into av30_param_giro.sin_sobretasa_predio (
       id,
       rol)
select case when s.eac = '16' then 1 else 2 end id,
       ss.rol
  from av30_proceso.proceso s
  join av30_param_giro.z_sin_sobretasa ss
        on ss.id_proceso = s.id
 where s.id in (297, 305)
 order by 1, 2;

-- sin_sobretasa_predio opera con CNP (dato canonico)
update av30_param_giro.sin_sobretasa_predio s
  join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = s.rol
   set s.rol = rcc.rol_cnp;

-- 23/02/2024

insert into av30_param_predio.sne (
       fecha_creacion,
       eac,
       descripcion)
select sysdate(),
       s.eac,
       case when s.eac = '16'
            then 'valores reav agrícola'
            else 'valores reav SNE'
       end
  from av30_proceso.proceso s
 where s.id in (297, 309)
 order by s.eac;

insert into av30_param_predio.sne_predio(id, rol)
select sne.id,
       p.rol
  from av30_proceso.proceso s
  join av30_param_predio.sne sne
        on sne.eac = s.eac
  join av30_param_predio.z_sne z
        on z.id_proceso = s.id
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro 
       and p.rol = z.rol
 where s.id in (297, 309);

insert into av30_param_predio.ubicacion (
       fecha_creacion,
       eac,
       descripcion)
select sysdate(),
       s.eac,
       case when s.eac = '16'
            then 'valores reav agrícola'
            else 'valores reav SNE'
       end
  from av30_proceso.proceso s
 where s.id in (297, 316)
 order by s.eac;

insert into av30_param_predio.ubicacion_predio(id, rol, cod_ubicacion)
select u.id,
       p.rol,
       z.cod_ubicacion
  from av30_proceso.proceso s
  join av30_param_predio.ubicacion u
        on u.eac = s.eac
  join av30_param_predio.z_ubicacion z
        on z.id_proceso = s.id
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro 
       and p.rol = z.rol
 where s.id in (297, 316);

-- 26/02/2024

load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/cartas3.csv'
into table avaluo30.conjunto_predios
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    comuna_cnp, 
    manzana_cnp, 
    predio_cnp,
    @fila
);

update conjunto_predios cp
  join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = cp.rol
   set cp.comuna_cnp = rcc.cod_comuna_cnp,
       cp.manzana_cnp = rcc.manzana_cnp,
       cp.predio_cnp = rcc.num_predio_cnp; 

insert into av30_proceso.param_compuesto (
       nombre,
       fecha_creacion,
       eac)
select 'factor_avaluo_global',
       sysdate(),
       s.eac,
  from av30_proceso.proceso s
 where s.id = 297
 order by s.eac;

insert into av30_proceso.param_compuesto (
       nombre,
       fecha_creacion,
       eac,
       id_ref)
select 'factor_avaluo_global',
       sysdate(),
       s.eac,
       1
  from av30_proceso.proceso s
 where s.id = 317
 order by s.eac;

insert into av30_proceso.factor_avaluo_global (
       id_param,
       eac_base,
       factor_avaluo_global)
select p.id,
       e.eac_base,
       e.factor_avaluo_global
  from av30_proceso.param_compuesto p
  join av30_proceso.z_eac_base e
        on e.id_proceso = 297
 where p.nombre = 'factor_avaluo_global'
   and p.eac = '16'
   and p.activo = 1;

-- refactoring
ALTER TABLE av30_param_construccion.factor_comercial_predio CHANGE id id_param mediumint NOT NULL;
ALTER TABLE av30_proceso.proceso CHANGE id_param_factores_comercial id_param_factor_comercial mediumint NULL;
ALTER TABLE av30_param_construccion.factor_construccion_comuna_en_grupo DROP FOREIGN KEY factor_construccion_comuna_en_grupo_ibfk_1;

insert into av30_proceso.param_compuesto(
       nombre,
       eac,
       fecha_creacion,
       descripcion
)
select 'factor_construccion',
       eac,
       sysdate(),
       descripcion
  from av30_param_construccion.factores_construccion_comuna;

select f.id_param,
       f.cod_grupo_comunas,
       pc.id
  from av30_param_construccion.factor_construccion_comuna f
  join av30_param_construccion.factores_construccion_comuna p
        on p.id = f.id_param
  join av30_proceso.param_compuesto pc
        on pc.nombre = 'factor_construccion'
       and pc.eac = p.eac; 
       
update av30_param_construccion.factor_construccion_comuna f
  join av30_param_construccion.factores_construccion_comuna p
        on p.id = f.id_param
  join av30_proceso.param_compuesto pc
        on pc.nombre = 'factor_construccion'
       and pc.eac = p.eac 
   set f.id_param = pc.id;

-- 27/02/2024

insert into av30_proceso.param_compuesto(
       nombre,
       eac,
       fecha_creacion,
       descripcion)
select 'factor_depreciacion',
       eac,
       sysdate(),
       descripcion
  from av30_param_construccion.factores_depreciacion 
 where id_ref is null;

insert into av30_proceso.param_compuesto(
       nombre,
       eac,
       fecha_creacion,
       id_ref,
       descripcion)
 select 'factor_depreciacion',
       f.eac,
       sysdate(),
       pc.id,
       f.descripcion
  from av30_param_construccion.factores_depreciacion f 
  join av30_param_construccion.factores_depreciacion p
        on p.id = f.id_ref
  join av30_proceso.param_compuesto pc
        on pc.nombre = 'factor_depreciacion'
       and pc.eac = p.eac 
       and pc.descripcion <=> p.descripcion;

ALTER TABLE av30_param_construccion.factor_depreciacion CHANGE id id_param mediumint NOT NULL;
ALTER TABLE av30_proceso.proceso CHANGE id_param_factores_depreciacion id_param_factor_depreciacion mediumint NULL;
ALTER TABLE av30_param_construccion.factor_depreciacion DROP FOREIGN KEY factor_depreciacion_ibfk_1;

select pc.id,
       f.*
  from av30_param_construccion.factor_depreciacion f
  join av30_param_construccion.factores_depreciacion p
        on p.id = f.id_param
  join av30_proceso.param_compuesto pc
        on pc.nombre = 'factor_depreciacion'
       and pc.eac = p.eac; 
       
update av30_param_construccion.factor_depreciacion f
  join av30_param_construccion.factores_depreciacion p
        on p.id = f.id_param
  join av30_proceso.param_compuesto pc
        on pc.nombre = 'factor_depreciacion'
       and pc.eac = p.eac 
   set f.id_param = pc.id;

insert into av30_proceso.param_compuesto(
       nombre,
       eac,
       fecha_creacion,
       descripcion,
       tipo_moneda_montos,
       moneda_montos)
select 'valor_suelo',
       eac,
       sysdate(),
       descripcion,
       tipo_moneda_montos,
       moneda_montos
  from av30_param_suelo.valores_suelo  
 where id_ref is null;

-- 05/01/2024

-- determinacion tipo SNE

    update av30_catastro.predio p
      left join av30_simulacion.predio ps
            on ps.id_proceso = 353
           and ps.rol = p.rol
       set p.tipo_sne = 'SNE'
     where p.id_proceso = 245
       and p.tipo not in ('RP', 'PA', 'BC') -- != rol padre, parte, bien comun
       and coalesce(ps.cod_ubicacion, p.cod_ubicacion) in ('E', 'U')
       and p.cod_destino != 'H'
       and coalesce(p.anulacion_sobretasa, '_') not in ('C', 'N')
       and exists (
           select 1 
             from av30_catastro.linea lt
            where lt.id_proceso = p.id_proceso
              and lt.rol = p.rol
              and lt.tipo_terreno = 1)
       and not exists (
           select 1 
             from av30_catastro.linea lc
            where lc.id_proceso = p.id_proceso
              and lc.rol = p.rol
              and lc.tipo_construccion = 1
              and coalesce(lc.cod_clase, '_') != 'P');

    update av30_catastro.predio p
      left join av30_simulacion.predio ps
            on ps.id_proceso = 353
           and ps.rol = p.rol
      left join av30_catastro.predio h
            on h.id_proceso = p.id_proceso
           and h.tipo = 'PA'
           and h.rol_padre = p.rol
           and exists (select 1
                         from av30_catastro.linea lc
                        where lc.id_proceso = p.id_proceso
                          and lc.rol = h.rol
                          and lc.tipo_construccion = 1
                          and coalesce(lc.cod_clase, '_') != 'P')
       set p.tipo_sne = 'SNE'
     where p.id_proceso = 245
       and p.tipo = 'RP' -- rol padre
       and coalesce(ps.cod_ubicacion, p.cod_ubicacion) in ('E', 'U')
       and p.cod_destino != 'H'
       and coalesce(p.anulacion_sobretasa, '_') not in ('C', 'N')
       and h.id_proceso is null;

    update av30_catastro.predio p
      left join av30_simulacion.predio ps
            on ps.id_proceso = 353
           and ps.rol = p.rol
      join av30_catastro.predio h
            on h.id_proceso = p.id_proceso
           and h.tipo = 'PA'
           and h.rol_padre = p.rol
           and not exists (select 1
                             from av30_catastro.linea lt
                            where lt.id_proceso = p.id_proceso
                              and lt.rol = h.rol
                              and lt.tipo_terreno = 1)
       set p.tipo_sne = null
     where p.id_proceso = 245
       and p.tipo = 'RP' -- rol padre
       and coalesce(ps.cod_ubicacion, p.cod_ubicacion) in ('E', 'U')
       and p.cod_destino != 'H'
       and coalesce(p.anulacion_sobretasa, '_') not in ('C', 'N')
       and p.tipo_sne = 'SNE';

    update av30_catastro.predio p
      left join av30_simulacion.predio ps
            on ps.id_proceso = 353
           and ps.rol = p.rol
      join av30_proceso.proceso pr
            on pr.id = p.id_proceso
      join av30_proceso.eac eac
            on eac.eac = pr.eac
       set p.tipo_sne = case when p.tipo_abandono = 'A' then 'PA' else 'PL' end
     where p.id_proceso = 245
       and p.tipo in ('RI', 'RP')
       and coalesce(ps.cod_ubicacion, p.cod_ubicacion) in ('E', 'U')
       and p.cod_destino != 'H'
       and coalesce(p.anulacion_sobretasa, '_') not in ('C', 'N')
       and p.tipo_abandono in ('A', 'P')
       and (coalesce(p.fin_periodo, 0) = 0 or p.fin_periodo > eac.ano * 10);

    update av30_catastro.predio p
      join av30_catastro.bien_comun bc
            on bc.id_proceso = p.id_proceso
           and bc.rol_predio = p.rol
      join av30_catastro.predio pbc
            on pbc.id_proceso = p.id_proceso
           and pbc.tipo = 'BC' 
           and pbc.rol = bc.rol_bien_comun
       set pbc.tipo_sne = p.tipo_sne
     where p.id_proceso = 245
       and p.tiene_bien_comun = 1
       and p.tipo_sne is not null;

    update av30_catastro.predio p
      join av30_catastro.predio pa
            on pa.id_proceso = p.id_proceso
           and pa.tipo = 'PA' 
           and pa.rol_padre = p.rol
       set pa.tipo_sne = p.tipo_sne
     where p.id_proceso = 245
       and p.tipo = 'RP'
       and p.tipo_sne is not null;

insert into av30_proceso.param_compuesto(
       nombre,
       eac,
       fecha_creacion,
       descripcion)
values('damnificado',
       16,
       sysdate(),
       'damnificado por incendios quinta región verano 2024');
 
 insert into av30_proceso.param_compuesto(
       nombre,
       eac,
       fecha_creacion,
       descripcion)
values('damnificado',
       17,
       sysdate(),
       'damnificado por incendios quinta región verano 2024');
 
 update av30_proceso.proceso
   set id_param_damnificado = 33
  where id = 354;

update av30_proceso.proceso
   set id_param_damnificado = 34
  where id = 353;

-- 08/03/2024

-- damnificados
select s.simulacion,
       p.rol,
       round(a.avaluo * coalesce(ipc.factor_actualizacion, 1)) avaluo,
       c.total cuota1
  from av30_proceso.proceso s
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso 
  join av30_param_predio.damnificado d 
        on d.id_param = s.id_param_damnificado 
  join av30_catastro.predio p 
        on p.id_proceso = s.id_catastro 
       and p.rol = d.rol
  left join av30_general.cambio_moneda ipc
        on ipc.moneda1 = eac.moneda 
       and ipc.moneda2 = pp.moneda_simulacion 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
       and round(a.avaluo * coalesce(ipc.factor_actualizacion, 1)) < 200000000
  join av30_simulacion.cuota_semestral c
        on c.id_proceso = s.id 
       and c.rol = p.rol
       and c.cuota = 1
       and c.total >= pp.cuota_vigente_minima 
 where s.id in (353, 354)
 order by 1, 2;

 -- 12/03/2024

insert into av30_catastro.cuota (
       id_proceso,
       rol,
       num_cuota,
       neta,
       sobretasa,
       adicional,
       total)
select 227,
       rol,
       1,
       round(neta_sem),
       round(sobretasa_sem),
       round(adicional_sem),
       round((coalesce(neta_sem, 0) + coalesce(sobretasa_sem, 0) + coalesce(adicional_sem, 0)))
  from av30_stage.giro;

 update av30_catastro.cuota c
  join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = c.rol
   set c.rol = rcc.rol_cnp
 where c.id_proceso = 227;

-- 2024/04/03:

insert into av30_catastro.catastro (
       fecha_catastro,
       fecha_creacion,
       eac,
       nombre)
select cast('2023-01-23' as date) fecha_catastro,
       fecha_proceso,
       eac,
       descripcion
  from av30_proceso.proceso p 
 where tipo = 'catastro'
   and id = 1;

-- 2024/04/05:

select 'comuna',
       'manzana',
       'predio',
       'area_homogenea',
       'destino',
       'avaluo_terreno',
       'superficie'
union all
select * from (
select ps.cod_comuna comuna,
       ps.manzana,
       ps.num_predio predio,
       ps.cod_ah ah,
       ps.cod_destino destino,
       ps.avaluo_lineas_terreno avaluo_terreno,
       ps.superficie
  from reavaluo.simulacion s 
  join reavaluo.sim_predio ps
        on ps.id_simulacion = s.id 
       and ps.cod_comuna = '09201'
  join reavaluo.predio_eac p
        on p.eac = ps.eac_base 
       and p.rol = ps.rol
 where s.id = 53
   and p.ano_vigencia_desde < 2022
   and ps.cod_ah is not null
 order by 1, 2, 3
 ) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/sim97_temuco.csv' 
fields terminated by ';' 
 lines terminated by '\n'; 

-- 2024/04/09

-- se crea catastro id=8 con registros del archivo BBRR_PREDIO_NACIONAL.csv
-- que difieren con la sim 79, en catastro id=9 se mantendran los valores de la sim 79,
-- para tener consistencia con lo oficial
insert into av30_catastro.predio(
       id_catastro,
       rol,
       cod_comuna,
       manzana,
       num_predio,
       rol_padre,
       direccion,
       propietario,
       direccion_postal,
       cod_comuna_postal,
       cod_postal,
       rut_propietario,
       eac_base,
       tipo,
       tipo_sne,
       tipo_camino,
       distancia_a_camino,
       tiene_bien_comun,
       cod_destino,
       cod_ubicacion,
       superficie,
       superficie_terreno,
       superficie_construccion,
       superficie_partes,
       volumen_construccion,
       ano_vigencia_desde,
       ano_vigencia_hasta,
       piso_maximo,
       otro,
       avaluo_terreno,
       avaluo_construccion,
       avaluo_global,
       avaluo_agroindustrial,
       avaluo_casa_patronal,
       avaluo_obras_complementarias,
       avaluo_redondeo,
       avaluo,
       avaluo_exento_dw,
       moneda_avaluo_exento_dw,
       avaluo_exento,
       anulacion_sobretasa,
       tipo_abandono,
       inicio_sobretasa,
       fin_periodo,
       eliminado,
       fecha_eliminacion)
select 8,
       p.rol,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.rol_padre,
       p.direccion,
       p.propietario,
       p.direccion_postal,
       p.cod_comuna_postal,
       p.cod_postal,
       p.rut_propietario,
       p.eac_base,
       p.tipo,
       p.tipo_sne,
       p.tipo_camino,
       p.distancia_a_camino,
       p.tiene_bien_comun,
       p.cod_destino,
       p.cod_ubicacion,
       p.superficie,
       p.superficie_terreno,
       p.superficie_construccion,
       p.superficie_partes,
       p.volumen_construccion,
       p.ano_vigencia_desde,
       p.ano_vigencia_hasta,
       p.piso_maximo,
       p.otro,
       p.avaluo_terreno,
       p.avaluo_construccion,
       p.avaluo_global,
       p.avaluo_agroindustrial,
       p.avaluo_casa_patronal,
       p.avaluo_obras_complementarias,
       p.avaluo_redondeo,
       p.avaluo,
       p.avaluo_exento_dw,
       p.moneda_avaluo_exento_dw,
       p.avaluo_exento,
       p.anulacion_sobretasa,
       p.tipo_abandono,
       p.inicio_sobretasa,
       p.fin_periodo,
       p.eliminado,
       p.fecha_eliminacion
  from av30_catastro.y_predio y
  join av30_catastro.predio p
        on p.id_catastro = 9
       and p.rol = y.rol
       and (
          coalesce(p.direccion, '')           <> coalesce(y.direccion, '')           --  32 dif
       or coalesce(p.direccion_postal, '')    <> coalesce(y.direccion_postal , '')   -- 744 dif
       or coalesce(p.cod_comuna_postal, '')   <> coalesce(y.cod_comuna_postal, '')   -- 814 dif
       or coalesce(p.rut_propietario, '')     <> coalesce(y.rut_propietario, '')     -- 178 dif
       or coalesce(p.inicio_sobretasa, -1)    <> coalesce(y.inicio_sobretasa, -1)    --   2 dif (0 en lugar de null)
       or coalesce(p.rut_propietario_num, -1) <> coalesce(y.rut_propietario_num, -1) -- 178 dif
       or coalesce(p.rut_propietario_dv, '-') <> coalesce(y.rut_propietario_dv, '-') -- 159 dif
       )
 where y.id_proceso = 227;

update av30_catastro.predio p
  join av30_catastro.y_predio y
        on y.id_proceso = 227
       and y.rol = p.rol
       and coalesce(p.direccion, '') <> coalesce(y.direccion, '')
   set p.direccion = y.direccion
 where p.id_catastro = 9;

update av30_catastro.predio p
  join av30_catastro.y_predio y
        on y.id_proceso = 227
       and y.rol = p.rol
       and coalesce(p.direccion_postal, '') <> coalesce(y.direccion_postal, '')
   set p.direccion_postal = y.direccion_postal
 where p.id_catastro = 9; 

update av30_catastro.predio p
  join av30_catastro.y_predio y
        on y.id_proceso = 227
       and y.rol = p.rol
       and coalesce(p.cod_comuna_postal, '') <> coalesce(y.cod_comuna_postal, '')
   set p.cod_comuna_postal = y.cod_comuna_postal
 where p.id_catastro = 9;

update av30_catastro.predio p
  join av30_catastro.y_predio y
        on y.id_proceso = 227
       and y.rol = p.rol
       and coalesce(p.rut_propietario, '') <> coalesce(y.rut_propietario, '')
   set p.rut_propietario = y.rut_propietario
 where p.id_catastro = 9;

update av30_catastro.predio p
  join av30_catastro.y_predio y
        on y.id_proceso = 227
       and y.rol = p.rol
       and coalesce(p.inicio_sobretasa, -1) <> coalesce(y.inicio_sobretasa, -1)
   set p.inicio_sobretasa = y.inicio_sobretasa
 where p.id_catastro = 9;

update av30_catastro.predio_exencion p
  join av30_catastro.y_predio_exencion y
        on y.id_proceso = 227
       and y.rol = p.rol
       and y.numero = p.numero 
       and y.cod_exencion = p.cod_exencion 
       and coalesce(p.factor_exencion, -1) <> coalesce(y.factor_exencion, -1)
   set p.factor_exencion = y.factor_exencion
 where p.id_catastro = 9;

-- 17/05/2024:

-- carga de sim 98, reavaluo no agricola 2022

insert into av30_proceso.proceso(
       simulacion,
       id_catastro,
       eac,
       tipo,
       descripcion,
       fecha_proceso,
       es_simulacion0,
       es_final
)
values(
       98,
       12,
       '14',
       'simulacion',
       'sim 98, procesada por Informatica',
       '2023-01-01',
       0,
       1
);

-- 01/07/2024:
insert into av30_proceso.uso_coeficiente(
    coeficiente,
    serie,
    detalle,
    nombre_coeficiente,
    ano_fin)
values(
    'FREFO',
    '*',
    '*',
    'frente fondo',
    2022
);

-- 02/07/2024:
insert into av30_catastro.catastro(
       eac,
       nombre,
       fecha_catastro,
       fecha_creacion)
values('14',
       'pruebas EAC no agricola 2022',
       '2024-01-01',
       sysdate());
insert into av30_catastro.catastro(
       eac,
       nombre,
       fecha_catastro,
       fecha_creacion)
values('16',
       'pruebas EAC agricola 2024',
       '2024-01-01',
       sysdate());
insert into av30_catastro.catastro(
       eac,
       nombre,
       fecha_catastro,
       fecha_creacion)
values('17',
       'pruebas EAC no agricola SNE 2024',
       '2024-01-01',
       sysdate());

call avaluo30.copia_predio('011010001500028', 7, 15); 
call avaluo30.copia_predio('011010004200002', 7, 15); 
call avaluo30.copia_predio('011010005500011', 7, 15); 

call avaluo30.crea_base_test('SNE', 1.23, 'pruebas unitarias SNE');

-- verificacion avaluo y avaluo exento, en resultado esperado
select a.rol,
       a0.avaluo,
       a.avaluo,
       e0.avaluo_exento,
       e.avaluo_exento
  from av30_simulacion.predio_avaluo a 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = 358
       and a0.rol = a.rol 
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = a.id_proceso
       and e.rol = a.rol 
  left join av30_simulacion.predio_avaluo_exento e0
        on e0.id_proceso = a0.id_proceso
       and e0.rol = a.rol 
 where a.id_proceso = 369;

call avaluo30.procesa_test('pruebas unitarias SNE');

-- verificacion avaluo y avaluo exento, en test
select a.rol,
       a0.avaluo,
       a.avaluo,
       e0.avaluo_exento,
       e.avaluo_exento
  from av30_simulacion.predio_avaluo a 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = 369
       and a0.rol = a.rol 
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = a.id_proceso
       and e.rol = a.rol 
  left join av30_simulacion.predio_avaluo_exento e0
        on e0.id_proceso = a0.id_proceso
       and e0.rol = a.rol 
 where a.id_proceso = 374;

-- 09/08/2024:
insert into av30_proceso.param_compuesto(
       nombre,
       eac,
       fecha_creacion,
       activo,
       descripcion
)
select nombre,
       eac,
       sysdate(),
       activo,
       descripcion
  from av30_proceso.param_compuesto pc 
 where nombre = 'sne'
   and id = 60;

update av30_proceso.param_compuesto pc 
   set activo = 0
 where nombre = 'sne'
   and id = 60;

insert into av30_param_predio.sne(id_param, rol)
select 116, p.rol
  from av30_catastro.catastro c 
  join av30_proceso.param_compuesto pc 
        on pc.eac = '17'
       and pc.nombre = 'sne' 
       and pc.activo = 1
  join av30_catastro.predio p
        on p.id_catastro = c.id 
       and coalesce(p.cod_destino, '_') != 'H'
       and coalesce(p.cod_ubicacion, '_') != 'R'
       and p.eac_base = '15'
       and p.tipo_sne is not null
  join av30_param_predio.sne sne
        on sne.id_param = pc.id
       and sne.rol = p.rol
 where c.id = 17
   and not exists(select 1 
                    from av30_catastro.linea l
                   where l.id_catastro = c.id
                     and l.rol = p.rol
                     and l.tipo_construccion = 1
                     and l.cod_clase = 'P'); 

-- 16/08/2024:
select 'rol_cnp',
       'comuna',
       'cod_comuna',
       'manzana',
       'num_predio',
       'num_linea_min',
       'ah'
union all
select *
  from (
select p.rol as rol_cnp,
       c.nombre as comuna,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       pt.num_linea_min,
       pt.cod_ah as ah
  from av30_catastro.predio p
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna 
  join av30_catastro_ext.predio_terreno pt
        on pt.id_catastro = p.id_catastro 
       and pt.rol = p.rol
 where p.id_catastro = 11
 order by p.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/predios_ah_AGR2024.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 21/08/2024:

select 'rol_cnp',
       'comuna_actual',
       'cod_comuna_actual',
       'manzana_actual',
       'predio_actual',
       'cuota1'
union all
select *
  from (
select p.rol,
       c.nombre comuna,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       cs.total
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro 
  join av30_general.comuna c on c.codigo = p.cod_comuna 
  join av30_simulacion.predio ps on ps.id_proceso = s.id_avaluo and ps.rol = p.rol
  join av30_simulacion.cuota_semestral cs on cs.id_proceso = s.id and cs.rol = p.rol and cs.cuota = 1 and cs.total > 0
 where s.id = 359
 order by 1) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/afectos.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 29/08/2024:
GRANT SELECT ON avaluo30.* TO 'dhidalgo'; 

-- 09/10/2024:
call cat_insert('18', date'2024-10-04', 20241, 20241, 'catastro SNE 04-oct-2024');

-- predios eliminados (de sim 5 a sim 6)
select p5.rol
  from av30_proceso.proceso s5
  join av30_proceso.proceso s6
        on s6.eac = s5.eac
       and s6.simulacion = 6
  join av30_simulacion.predio_avaluo p5
        on p5.id_proceso = s5.id
  left join av30_simulacion.predio_avaluo p6
        on p6.id_proceso = s6.id
       and p6.rol = p5.rol
 where s5.eac = '18'
   and s5.simulacion = 5
   and p6.rol is null
 order by 1
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/predios_eliminados.csv' 
fields terminated by '|' 
 lines terminated by '\n';

select 'rol',
       'linea'
 union all
select *
  from (
select l5.rol,
       l5.num_linea
  from av30_proceso.proceso s5
  join av30_proceso.proceso s6
        on s6.eac = s5.eac
       and s6.simulacion = 6
  join av30_simulacion.predio p5
        on p5.id_proceso = s5.id
  join av30_simulacion.predio p6
        on p6.id_proceso = s6.id
       and p6.rol = p5.rol
  join av30_simulacion.linea l5
        on l5.id_proceso = s5.id
       and l5.rol = p5.rol
       and l5.tipo_terreno = 1
  left join av30_simulacion.linea l6
        on l6.id_proceso = s6.id
       and l6.rol = p5.rol
       and l6.tipo = l5.tipo
       and l6.num_linea = l5.num_linea
 where s5.eac = '18'
   and s5.simulacion = 5
   and l6.rol is null
 order by 1) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/lineas_eliminadas.csv' 
fields terminated by '|' 
 lines terminated by '\n';

select 'rol',
       'linea',
       'superficie_catastro_anterior',
       'superficie_catastro_nuevo'
 union all
select *
  from (
select l5.rol,
       l5.num_linea,
       l5.superficie sup5,
       l6.superficie sup6
  from av30_proceso.proceso s5
  join av30_proceso.proceso s6
        on s6.eac = s5.eac
       and s6.simulacion = 6
  join av30_simulacion.predio p5
        on p5.id_proceso = s5.id
  join av30_simulacion.predio p6
        on p6.id_proceso = s6.id
       and p6.rol = p5.rol
  join av30_catastro.linea l5
        on l5.id_catastro = s5.id_catastro
       and l5.rol = p5.rol
       and l5.tipo_terreno = 1
  join av30_catastro.linea l6
        on l6.id_catastro = s6.id_catastro
       and l6.rol = p5.rol
       and l6.tipo = l5.tipo
       and l6.num_linea = l5.num_linea
       and l6.superficie < l5.superficie
 where s5.eac = '18'
   and s5.simulacion = 5
 order by 1) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/lineas_con_menor_superficie.csv' 
fields terminated by '|' 
 lines terminated by '\n';

select 'rol',
       'linea',
       'superficie_catastro_anterior',
       'superficie_catastro_nuevo'
 union all
select *
  from (
select l5.rol,
       l5.num_linea,
       l5.superficie sup5,
       l6.superficie sup6
  from av30_proceso.proceso s5
  join av30_proceso.proceso s6
        on s6.eac = s5.eac
       and s6.simulacion = 6
  join av30_simulacion.predio p5
        on p5.id_proceso = s5.id
  join av30_simulacion.predio p6
        on p6.id_proceso = s6.id
       and p6.rol = p5.rol
  join av30_catastro.linea l5
        on l5.id_catastro = s5.id_catastro
       and l5.rol = p5.rol
       and l5.tipo_terreno = 1
  join av30_catastro.linea l6
        on l6.id_catastro = s6.id_catastro
       and l6.rol = p5.rol
       and l6.tipo = l5.tipo
       and l6.num_linea = l5.num_linea
       and l6.superficie = l5.superficie
  join av30_simulacion.linea_avaluo a5
        on a5.id_proceso = s5.id
       and a5.rol = p5.rol
       and a5.tipo = l5.tipo
       and a5.num_linea = l5.num_linea
  join av30_simulacion.linea_avaluo a6
        on a6.id_proceso = s6.id
       and a6.rol = p5.rol
       and a6.tipo = l5.tipo
       and a6.num_linea = l5.num_linea
       and a6.avaluo < a5.avaluo
 where s5.eac = '18'
   and s5.simulacion = 5
 order by 1) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/lineas_con_menor_avaluo.csv' 
fields terminated by '|' 
 lines terminated by '\n';

-- 11/10/2024:

    select 'comuna',
           'cod_comuna',
           'manzana',
           'predio',
           'rol',
           'linea'
 union all
select *
  from (
    select c.nombre comuna,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           l.rol,
           l.num_linea
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro 
      join av30_general.comuna c 
            on c.codigo = p.cod_comuna 
      join av30_simulacion.linea l 
            on l.id_proceso = s.id
           and l.rol = p.rol
           and l.tipo_terreno = 1
           and l.cod_ah is null
      left join av30_param_terreno.datos_terreno_predio dlt_pre -- configurado a nivel de predio
            on l.tipo_terreno = 1
           and dlt_pre.id_param = s.id_param_datos_terreno_predio
           and dlt_pre.rol = l.rol
      left join av30_param_terreno.datos_terreno_linea dlt_lin -- configurado a nivel de linea
            on l.tipo_terreno = 1
           and dlt_lin.id_param = s.id_param_datos_terreno_linea
           and dlt_lin.rol = l.rol
           and dlt_lin.num_linea = l.num_linea
     where s.eac = '18'
       and s.simulacion = 6
       and dlt_pre.rol is null
       and dlt_lin.rol is null
     order by 1, 2) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/predios_sin_datos_terreno.csv' 
fields terminated by ';' 
 lines terminated by '\n';

create table no_sne (
    rol varchar(15) not null,
    motivo varchar(100),
    cod_ubicacion varchar(5),
    cod_destino varchar(5),
    anulacion_sobretasa varchar(5),
    primary key (rol)
);

insert into no_sne(rol)
select p.rol
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.tipo_sne is null
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id
       and ps.rol = p.rol
 where s.eac = '18'
   and s.simulacion = 6;

update no_sne n
  join av30_proceso.proceso s
        on s.eac = '18' 
       and s.simulacion = 6
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and n.rol = p.rol
   set motivo = 'tiene construccion'
 where n.motivo is null 
   and exists (select 1
                 from av30_catastro.linea l 
                where l.id_catastro = s.id_catastro
                  and l.rol = p.rol
                  and l.tipo_construccion = 1
                  and l.cod_clase <> 'P');

update no_sne n
  join av30_proceso.proceso s
        on s.eac = '18' 
       and s.simulacion = 6
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and n.rol = p.rol
       and p.tipo = 'RI'
       and p.cod_ubicacion not in ('E', 'U')
   set motivo = 'ubicacion not in (''E'', ''U'')'
 where n.motivo is null;

update no_sne n
  join av30_proceso.proceso s
        on s.eac = '18' 
       and s.simulacion = 6
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and n.rol = p.rol
       and p.tipo = 'RI'
       and p.cod_destino = 'H'
   set motivo = 'cod_destino = ''H'''
 where n.motivo is null;

update no_sne n
  join av30_proceso.proceso s
        on s.eac = '18' 
       and s.simulacion = 6
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and n.rol = p.rol
       and p.tipo = 'RI'
       and p.anulacion_sobretasa in ('C', 'N')
   set motivo = 'anulacion_sobretasa in (''C'', ''N'')'
 where n.motivo is null;

update no_sne n
  join av30_proceso.proceso s
        on s.eac = '18' 
       and s.simulacion = 6
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and n.rol = p.rol
       and p.tipo = 'RI'
   set motivo = 'no tiene linea de terreno'
 where n.motivo is null
   and not exists (
       select 1 
         from av30_catastro.linea lt
        where lt.id_catastro = p.id_catastro
          and lt.rol = p.rol
          and lt.tipo_terreno = 1);

-- 14/10/2024:

-- se completa sne con predios hijos
insert into av30_param_predio.sne(id_param, rol)
select sne.id_param,
       h.rol
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo = 'RP'
  join av30_catastro.predio h
        on h.id_catastro = s.id_catastro
       and h.rol_padre = p.rol
       and h.tipo = 'PA'
  join av30_param_predio.sne sne
        on sne.id_param = s.id_param_sne
       and sne.rol = p.rol
  left join av30_param_predio.sne hs
        on hs.id_param = s.id_param_sne
       and hs.rol = h.rol
 where s.id = 456
   and hs.rol is null;

-- se completa sne con bienes comunes
insert into av30_param_predio.sne(id_param, rol)
select distinct 
       sne.id_param,
       bc.rol_bien_comun
  from av30_proceso.proceso s
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = s.id_catastro
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = bc.rol_predio 
  join av30_param_predio.sne sne
        on sne.id_param = s.id_param_sne
       and sne.rol = p.rol
  left join av30_param_predio.sne bs
        on bs.id_param = s.id_param_sne
       and bs.rol = bc.rol_bien_comun
 where s.id = 456
   and bs.rol is null;

-- 16/10/2024:

call cat_insert('18', date'2024-10-16', 20241, 20241, 'catastro SNE 15-oct-2024');

insert into av30_param_predio.sne(id_param, rol)
select s.id_param_sne, p.rol
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro 
  left join av30_param_predio.sne sne on sne.id_param = s.id_param_sne and sne.rol = p.rol
 where s.eac = '18'
   and s.simulacion = 7
   and sne.rol is null;

-- análisis simulaciones 4 a 7

select s.simulacion,
       s.id_catastro,
       count(*),
       sum(p.avaluo) av_vigente,
       sum(a.avaluo) av_simulacion,
       sum(a.avaluo) / sum(p.avaluo) - 1 as variacion
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = p.rol
 where s.eac = '18'
   and s.simulacion >= 4
 group by 1, 2
 order by 1;
 
select count(*),
       sum(case when p1.avaluo = p2.avaluo and p1.avaluo = p3.avaluo then 1 else 0 end) iguales,
       sum(p1.avaluo),
       sum(p2.avaluo),
       sum(p3.avaluo)
  from av30_catastro.catastro c1
  join av30_catastro.catastro c2 on c2.id = 18
  join av30_catastro.catastro c3 on c3.id = 19
  join av30_catastro.predio p1 on p1.id_catastro = c1.id
  join av30_catastro.predio p2 on p2.id_catastro = c2.id and p2.rol = p1.rol
  join av30_catastro.predio p3 on p3.id_catastro = c3.id and p3.rol = p1.rol
 where c1.id = 17;
 
select p1.rol,
       p1.avaluo,
       p2.avaluo,
       p3.avaluo
  from av30_catastro.catastro c1
  join av30_catastro.catastro c2 on c2.id = 18
  join av30_catastro.catastro c3 on c3.id = 19
  join av30_catastro.predio p1 on p1.id_catastro = c1.id
  join av30_catastro.predio p2 on p2.id_catastro = c2.id and p2.rol = p1.rol
  join av30_catastro.predio p3 on p3.id_catastro = c3.id and p3.rol = p1.rol
 where c1.id = 17;
 
select a4.rol,
       a4.avaluo,
       a5.avaluo,
       a6.avaluo,
       a7.avaluo
  from av30_proceso.proceso s4
  join av30_proceso.proceso s5 on s5.eac = '18' and s5.simulacion = 5
  join av30_proceso.proceso s6 on s6.eac = '18' and s6.simulacion = 6
  join av30_proceso.proceso s7 on s7.eac = '18' and s7.simulacion = 7
  join av30_simulacion.predio_avaluo a4 on a4.id_proceso = s4.id
  join av30_simulacion.predio_avaluo a5 on a5.id_proceso = s5.id and a5.rol = a4.rol
  join av30_simulacion.predio_avaluo a6 on a6.id_proceso = s6.id and a6.rol = a4.rol
  join av30_simulacion.predio_avaluo a7 on a7.id_proceso = s7.id and a7.rol = a4.rol
 where s4.eac = '18' and s4.simulacion = 4
 order by 1;

select count(*),
       sum(case when a4.avaluo = a5.avaluo and a4.avaluo = a6.avaluo and a4.avaluo = a7.avaluo then 1 else 0 end) iguales,
       sum(a4.avaluo),
       sum(a5.avaluo),
       sum(a6.avaluo),
       sum(a7.avaluo)
  from av30_proceso.proceso s4
  join av30_proceso.proceso s5 on s5.eac = '18' and s5.simulacion = 5
  join av30_proceso.proceso s6 on s6.eac = '18' and s6.simulacion = 6
  join av30_proceso.proceso s7 on s7.eac = '18' and s7.simulacion = 7
  join av30_simulacion.predio_avaluo a4 on a4.id_proceso = s4.id
  join av30_simulacion.predio_avaluo a5 on a5.id_proceso = s5.id and a5.rol = a4.rol
  join av30_simulacion.predio_avaluo a6 on a6.id_proceso = s6.id and a6.rol = a4.rol
  join av30_simulacion.predio_avaluo a7 on a7.id_proceso = s7.id and a7.rol = a4.rol
 where s4.eac = '18' and s4.simulacion = 4;

-- 17/10/2024:

-- hay codigos de excepcion sin el 0 inicial, y que tienen un '\n' adentro...
select d.cod_excepcion,
       count(*)
  from av30_param_terreno.datos_terreno_predio d
 group by 1
 order by 1;

-- correccion de datos
update av30_param_terreno.datos_terreno_predio
   set cod_excepcion = '01'
 where substr(cod_excepcion, 1, 1) = '1'
   and cod_excepcion <> '19';

-- correccion generica, fallaba
update av30_param_terreno.datos_terreno_predio
   set cod_excepcion = concat('0', cast(cast(cod_excepcion as unsigned) as char))
 where cast(cod_excepcion as unsigned) < 10
   and length(cod_excepcion) = 2
   and substr(cod_excepcion, 1, 1) <> '0';

-- 22/10/2024:

-- predios omitidos sim 7
select 'comuna',
       'cod_comuna',
       'manzana',
       'num_predio',
       'rol_cnp'
 union all
select * from (
select distinct 
       c.nombre comuna,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.rol
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro 
  join av30_general.comuna c on c.codigo = p.cod_comuna 
  join av30_param_predio.sne sne on sne.id_param = s.id_param_sne and sne.rol = p.rol
  join av30_catastro.linea l on l.id_catastro = s.id_catastro and l.rol = p.rol and l.tipo_terreno = 1
  join av30_simulacion.predio_avaluo sp on sp.id_proceso = s.id and sp.rol = p.rol
  left join av30_param_terreno.datos_terreno_predio dtp on dtp.id_param = s.id_param_datos_terreno_predio and dtp.rol = p.rol
  left join av30_param_terreno.datos_terreno_linea dtl on dtl.id_param = s.id_param_datos_terreno_linea and dtl.rol = p.rol
 where s.eac = '18'
   and s.simulacion = 7
   and dtp.id_param is null
   and dtl.id_param is null
 order by c.nombre, p.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/omitidos.csv' 
fields terminated by ';' 
 lines terminated by '\n';

select 'comuna',
       'cod_comuna',
       'manzana',
       'num_predio',
       'rol_cnp',
       'area_homogenea'
 union all
select * from (
select distinct 
       c.nombre comuna,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       l.cod_ah 
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro 
  join av30_general.comuna c on c.codigo = p.cod_comuna 
  join av30_param_predio.sne sne on sne.id_param = s.id_param_sne and sne.rol = p.rol
  join av30_simulacion.predio_avaluo sp on sp.id_proceso = s.id and sp.rol = p.rol
  join av30_simulacion.linea l on l.id_proceso = s.id and l.rol = p.rol and l.tipo_terreno = 1
  left join av30_param_terreno.valor_terreno v on v.id_param = s.id_param_valor_terreno and v.cod_comuna = p.cod_comuna and v.cod_ah = l.cod_ah
 where s.eac = '18'
   and s.simulacion = 7
   and l.cod_ah is not null
   and v.id_param is null
 order by c.nombre, p.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/ah_sin_valor.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 19 jun 2025

alter table av30_proceso.eac add eac_base varchar(10);
update av30_proceso.eac set eac_base = '13' where eac = '16';
update av30_proceso.eac set eac_base = '14' where eac in ('15', '17', '18', '19');

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo
) values ( 
    'area_homogenea',
    now(),
    '14',
    1
);

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    id_ref,
    activo,
    descripcion
) values ( 
    'area_homogenea',
    now(),
    '19',
    389,
    1,
    'area homogenea EAC 14, para sim 0'
);

create table av30_param_terreno.area_homogenea (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    superficie_minima decimal(12,2) not null,
    superficie_maxima decimal(12,2) not null,
    foreign key fk_arho_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna, cod_ah)
);

load data infile '/Users/Shared/ah_2022.csv'
into table av30_param_terreno.area_homogenea
character set latin1
fields terminated by ',' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_comuna,
    cod_ah,
    superficie_minima,
    superficie_maxima,
    @factor
)
set id_param = 389;

alter table av30_proceso.proceso add id_param_factor_frente_fondo mediumint;
alter table av30_proceso.proceso add id_param_area_homogenea mediumint;
