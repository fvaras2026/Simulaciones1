-- diferencias
select l.rol,
       l.rol_actual,
       l.num_linea,
       l.factor_depreciacion_1,
       l.factor_depreciacion_2
  from sim_linea_comp l
 where l.factor_depreciacion_1 != l.factor_depreciacion_2
   and l.tipo_construccion = 1
 order by abs(l.factor_depreciacion_1 - l.factor_depreciacion_2) desc
 limit 100;

-- diferencias
select -- eac.ano,
       c.nombre_comuna,
       substr(p.rol_actual, 6, 5) manzana,
       substr(p.rol_actual, 11, 5) predio,
       -- lin_a.rol,
       lin_a.num_linea,
       -- lin_a.ano_construccion,
       lin_a.cod_clase,
       -- cl.depreciacion,
       -- cl.max_depreciacion,
       -- lin_a.factor_depreciacion depreciacion_a,
       -- lin_i.factor_depreciacion depreciacion_i
       cl.descripcion,
       lin_a.calidad,
       ca.valor_uf
  from sim_linea lin_a
  join sim_predio p
        on p.id_simulacion = lin_a.id_simulacion
       and p.rol = lin_a.rol
  join comuna c
        on c.cod_comuna = p.cod_comuna_actual
  join sim_linea lin_i
        on lin_i.id_simulacion = 47
       and lin_i.rol = lin_a.rol
       and lin_i.tipo_construccion = 1
       and lin_i.num_linea = lin_a.num_linea 
       and lin_i.factor_depreciacion != lin_a.factor_depreciacion
  join simulacion s
        on s.id = lin_a.id_simulacion
  join eac
        on eac.eac = s.eac
  join clase cl
        on cl.id_simulacion = lin_a.id_simulacion
       and cl.cod_clase = lin_a.cod_clase
  left join calidad ca
        on ca.id_simulacion = lin_a.id_simulacion
       and ca.cod_clase = lin_a.cod_clase
       and ca.calidad = lin_a.calidad
 where lin_a.id_simulacion = 48
   and lin_a.tipo_construccion = 1
   and lin_a.ano_construccion > 0
   and lin_a.factor_depreciacion != lin_i.factor_depreciacion
 order by lin_a.rol,
       lin_a.num_linea
  -- into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/out_depreciacion.csv' 
  into outfile 'export/dif_depreciacion.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

-- ------
create table _factor_depreciacion as
select pre.rol,
       coalesce(pre.rol_actual, '-') rol_actual,
       coalesce(pre.cod_comuna_actual, '-') cod_comuna_actual,
       coalesce(pre.tipo, '-') tipo,
       lin.num_linea,
       lin.ano_construccion,
       lin.cod_clase,
       lin.calidad,
       cl.depreciacion,
       cl.max_depreciacion,
       ca.valor_uf,
       c.factor_depreciacion_1,
       c.factor_depreciacion_2
  from sim_linea_comp c
  join sim_linea lin
        on lin.id_simulacion = 42
       and lin.rol = c.rol
       and lin.tipo_construccion = 1
       and lin.num_linea = c.num_linea
  join sim_predio pre
        on pre.id_simulacion = lin.id_simulacion
       and pre.rol = c.rol
  join clase cl
        on cl.id_simulacion = lin.id_simulacion
       and cl.cod_clase = lin.cod_clase
  left join calidad ca
        on ca.id_simulacion = lin.id_simulacion
       and ca.cod_clase = lin.cod_clase
       and ca.calidad = lin.calidad
 where c.tipo_construccion = 1
   and c.factor_depreciacion_1 != c.factor_depreciacion_2;

alter table _factor_depreciacion
  add situacion varchar(100);

select f.rol,
       f.rol_actual,
       f.cod_comuna_actual,
       case f.tipo 
           when 'BC' then 'bien comun' 
           when 'CO' then 'copropiedad' 
           when 'PA' then 'parte' 
           when 'RI' then 'individual' 
           when 'RP' then 'compuesto' 
           else f.tipo
       end tipo,
       f.num_linea,
       f.ano_construccion,
       f.depreciacion,
       f.cod_clase,
       c.descripcion,
       f.calidad,
       f.max_depreciacion,
       f.valor_uf,
       0 anos,
       0 depreciacion_por_anos,
       0 factor,
       f.factor_depreciacion_1,
       f.factor_depreciacion_2
  from _factor_depreciacion f
  left join clase c
        on c.id_simulacion = 42
       and c.cod_clase = f.cod_clase
 where f.situacion is null
 order by f.rol, f.num_linea
  into outfile 'export/factores/depreciacion.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n'
       ;

select * from log order by id desc;

select *
  from comuna
 order by cod_comuna desc;

select *
  from simulacion
 order by id desc;
 
select * from sal_predio;

truncate table sim_linea_comp;
drop table _factor_superficie;

select count(*) from sal_predio;

select *
  from eac_base;
  
select * from log order by id desc;

select * from sal_predio;

select tiempo, sum(avaluo_total)
  from sal_predio
 where cod_comuna = '01101'
   and ano_vigencia_desde < 2022
   and substr(rol, 11, 5) < '70000'
 group by tiempo;
 
select tipo, tiene_bien_comun from sal_predio group by tipo, tiene_bien_comun;

select * from sim_predio where id_simulacion = 43 and rol_bc is not null;
