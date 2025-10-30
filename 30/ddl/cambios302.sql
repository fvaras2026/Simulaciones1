-- 30/10/2025
alter table av30_proceso.param_proceso add version_factor_superficie decimal(1,0);

insert into av30_simulacion.cp_conjunto_predios(id_catastro, descripcion) 
values(14, 'predios con cambio en factor de altura');

load data infile 'E:/mysql-8.0.43-winx64/load/predios_impacto_pm.csv'
into table av30_simulacion.cp_predio
character set latin1
fields terminated by ';'
lines terminated by '\n'
(rol)
set id_conjunto_predios = 95;

insert into av30_simulacion.cp_conjunto_predios(id_catastro, descripcion) 
values(14, 'predios con cambio en factor de altura (union)');

insert into av30_simulacion.cp_predio(id_conjunto_predios, rol)
select distinct 96, rol
  from av30_simulacion.cp_predio
 where id_conjunto_predios in (94, 95);

-- diferencias en avaluo excluyendo conjunto 96
select count(*),
       sum(case when p.avaluo = a.avaluo then 1 else 0 end) count_iguales,
       sum(case when abs(p.avaluo - a.avaluo) <= 10 then 1 else 0 end) count_dif_10,
       sum(case when abs(p.avaluo - a.avaluo) <= 100 then 1 else 0 end) count_dif_100,
       sum(case when abs(p.avaluo - a.avaluo) <= 1000 then 1 else 0 end) count_dif_1000,
       sum(case when abs(p.avaluo - a.avaluo) <= 10000 then 1 else 0 end) count_dif_10000,
       sum(case when abs(p.avaluo - a.avaluo) <= 100000 then 1 else 0 end) count_dif_100000,
       sum(case when abs(p.avaluo - a.avaluo) <= 1000000 then 1 else 0 end) count_dif_1000000
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = 96
       and cp.rol = p.rol
 where s.eac = '19'
   and s.simulacion = 101
   and cp.rol is null;

-- diferencias en avaluo en conjunto 96 ($ 4.1 M promedio)
select count(*),
       sum(p.avaluo),
       sum(a.avaluo),
       sum(a.avaluo) - sum(p.avaluo),
       sum(abs(a.avaluo - p.avaluo))
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo in ('RI', 'RP') 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = 96
       and cp.rol = p.rol
 where s.eac = '19'
   and s.simulacion = 101;

-- reproduccion de giro
select p.rol,
       c.neta,
       c.adicional,
       c.total,
       round(1.22551 * cs.neta) sim_neta,
       round(1.22551 * cs.adicional) sim_adicional,
       round(1.22551 * cs.total) sim_total
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
  join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol 
       and c.num_cuota = 1 
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id 
       and cs.rol = p.rol 
       and cs.cuota = 1
 where s.eac = '19'
   and s.simulacion = 101
 limit 100;

-- diferencia de giro en conjunto 96
select p.rol,
       c.neta,
       c.adicional,
       c.total,
       round(1.22551 * cs.neta) sim_neta,
       round(1.22551 * cs.adicional) sim_adicional,
       round(1.22551 * cs.total) sim_total
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = 96
       and cp.rol = p.rol
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
  join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol 
       and c.num_cuota = 1 
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id 
       and cs.rol = p.rol 
       and cs.cuota = 1
 where s.eac = '19'
   and s.simulacion = 101
   and (c.neta > 0 or cs.neta > 0)
 order by abs(round(1.22551 * cs.neta) - c.neta) desc;

-- sum dif en giro, conjunto 96
select sum(round(1.22551 * coalesce(cs.neta, 0)) - c.neta) dif_neta,
       sum(round(1.22551 * coalesce(cs.adicional, 0)) - c.adicional) dif_adicional,
       sum(round(1.22551 * coalesce(cs.total, 0)) - c.total) dif_total,
       sum(abs(round(1.22551 * coalesce(cs.neta, 0)) - c.neta)) dif_abs_neta,
       sum(abs(round(1.22551 * coalesce(cs.adicional, 0)) - c.adicional)) dif_abs_adicional,
       sum(abs(round(1.22551 * coalesce(cs.total, 0)) - c.total)) dif_abs_total
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = 96
       and cp.rol = p.rol
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
  join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol 
       and c.num_cuota = 1 
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id 
       and cs.rol = p.rol 
       and cs.cuota = 1
 where s.eac = '19'
   and s.simulacion = 101;

-- cuota comparacion v/s cuota sin alza gradual
select p.rol,
       c.cuota_sin_alza_gradual,
       round(1.22551 * coalesce(cs.cuota_semestral, 0))
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_catastro.catastro_cuota_sag cc
        on cc.id_catastro = s.id_catastro
  join av30_catastro.cuota_sag c 
        on c.id_catastro_cuota_sag = cc.id
       and c.rol = p.rol 
  left join av30_simulacion.cuota_sag cs 
        on cs.id_proceso = s.id 
       and cs.rol = p.rol 
 where s.eac = '19'
   and s.simulacion = 101
 limit 100;

-- sum diferencia entre cuota comparacion v/s cuota sin alza gradual
select count(*),
       sum(round(1.22551 * cs.cuota_semestral) - c.cuota_sin_alza_gradual),
       sum(abs(round(1.22551 * cs.cuota_semestral) - c.cuota_sin_alza_gradual))
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = 96
       and cp.rol = p.rol
  join av30_catastro.catastro_cuota_sag cc
        on cc.id_catastro = s.id_catastro
  left join av30_catastro.cuota_sag c 
        on c.id_catastro_cuota_sag = cc.id
       and c.rol = p.rol 
  left join av30_simulacion.cuota_sag cs 
        on cs.id_proceso = s.id 
       and cs.rol = p.rol 
 where s.eac = '19'
   and s.simulacion = 101;
