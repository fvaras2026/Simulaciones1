use avaluo;

select count(*),                                    --           4.703.637
       sum(avaluo_lineas_terreno) terreno,          -- 207.254.100.061.742
       sum(avaluo_lineas_construccion) construccion -- 167.436.753.930.862
  from sim_predio
 where id_simulacion = 34
   and num_predio < '70000'
   and ano_vigencia_desde < 2022;

select count(*),                                    --           4.703.637
       sum(avaluo_lineas_terreno) terreno,          -- 207.254.100.061.742
       sum(avaluo_lineas_construccion) construccion -- 167.436.753.930.862
  from sim_predio
 where id_simulacion = 34
   and tipo = 'BC'
   and ano_vigencia_desde < 2022;

select count(*),
       sum(case when l.tipo_terreno = 1 then l.avaluo else 0 end) terreno,          -- 207.342.955.382.496
       sum(case when l.tipo_construccion = 1 then l.avaluo else 0 end) construccion -- 167.448.510.652.821
  from sim_predio p
  join sim_linea l
        on l.id_simulacion = 34
       and l.rol = p.rol
 where p.id_simulacion = 34 
   and p.tipo = 'BC'
   and p.ano_vigencia_desde < 2022;

select count(*),                                    --           4.703.637
       sum(avaluo_lineas_terreno) terreno,          -- 207.254.100.061.742
       sum(avaluo_lineas_construccion) construccion -- 167.436.753.930.862
  from sim_predio
 where id_simulacion = 34
   and tipo = 'BC'
   and ano_vigencia_desde < 2022;
-- ---------------------------------------
select *
  from comuna
 where cod_comuna = '02201';

select count(*),                                    --           4.703.637
       sum(avaluo_lineas_terreno) terreno,          -- 207.254.100.061.742
       sum(avaluo_lineas_construccion) construccion -- 167.436.753.930.862
  from sim_predio
 where id_simulacion = 34
   and tipo != 'PA'
   and ano_vigencia_desde < 2022;

select cod_comuna,
       count(*),
       sum(avaluo_lineas_terreno) terreno,
       sum(avaluo_lineas_construccion) construccion
  from sim_predio
 where id_simulacion = 34
   and tipo != 'PA'
   and ano_vigencia_desde < 2022
 group by cod_comuna
 order by cod_comuna;

/* 
select count(*),                                    --            157.407
       sum(avaluo_lineas_terreno) terreno,          -- 12.244.694.071.275
       sum(avaluo_lineas_construccion) construccion --  4.444.944.439.558
  from sim_predio
 where id_simulacion = 34
   and num_predio < '70000'
   and ano_vigencia_desde < 2022
   and cod_comuna = '02201';
*/

select sum(case when l.tipo_terreno = 1 then l.avaluo else 0 end) terreno,          -- 207.342.955.382.496
       sum(case when l.tipo_construccion = 1 then l.avaluo else 0 end) construccion -- 167.448.510.652.821
  from sim_predio p
  join sim_linea l
        on l.id_simulacion = 34
       and l.rol = p.rol
 where p.id_simulacion = 34 
   and p.ano_vigencia_desde < 2022;

select p.cod_comuna,
       sum(case when l.tipo_terreno = 1 then l.avaluo else 0 end) terreno,
       sum(case when l.tipo_construccion = 1 then l.avaluo else 0 end) construccion
  from sim_predio p
  join sim_linea l
        on l.id_simulacion = 34
       and l.rol = p.rol
 where p.id_simulacion = 34 
   and p.ano_vigencia_desde < 2022
 group by p.cod_comuna
 order by p.cod_comuna;

/*
select sum(case when l.tipo_terreno = 1 then l.avaluo else 0 end) terreno,          -- 13.055.315.620.464
       sum(case when l.tipo_construccion = 1 then l.avaluo else 0 end) construccion --  4.798.901.599.775
  from sim_predio p
  join sim_linea l
        on l.id_simulacion = 34
       and l.rol = p.rol
 where p.id_simulacion = 34 
   and p.ano_vigencia_desde < 2022 
   and p.cod_comuna = '02201';
*/

drop table sim_predio_02201;

create table sim_predio_08212 as
select rol,
       tipo,
       avaluo_lineas_terreno avaluo_terreno,
       avaluo_lineas_construccion avaluo_construccion
  from sim_predio 
 where id_simulacion = 34 
   and tipo != 'PA'
   and ano_vigencia_desde < 2022 
   and cod_comuna = '08212';

alter table sim_predio_08212
    add avaluo_lineas_terreno decimal(20),
    add avaluo_lineas_construccion decimal(20),
    add estado varchar(5);

alter table sim_predio_08212 add primary key (rol);

drop table sim_linea_08212;

create table sim_linea_08212 as
select p.rol,
       p.tipo,
       p.rol as rol_padre,
       sum(case when l.tipo_terreno = 1 then l.avaluo else 0 end) terreno,
       sum(case when l.tipo_construccion = 1 then l.avaluo else 0 end) construccion
  from sim_predio p
  join sim_linea l
        on l.id_simulacion = 34
       and l.rol = p.rol
 where p.id_simulacion = 34 
   and p.ano_vigencia_desde < 2022
   and p.cod_comuna = '08212'
 group by p.rol;

alter table sim_linea_08212 add primary key (rol);

select sum(avaluo_terreno), sum(avaluo_construccion) from sim_predio_08212; 
select sum(terreno), sum(construccion) from sim_linea_08212; 

update sim_predio_08212 p
  join sim_linea_08212 l on l.rol = p.rol
   set p.avaluo_lineas_terreno = l.terreno,
       p.avaluo_lineas_construccion = l.construccion;

update sim_predio_08212 p
   set estado = 'ok'
 where coalesce(avaluo_terreno, 0) = coalesce(avaluo_lineas_terreno, 0)
   and coalesce(avaluo_construccion, 0) = coalesce(avaluo_lineas_construccion, 0)
   and estado is null;

select *
  from sim_predio_08212 p
 where estado is null;
   
update sim_linea_08212 l
  join predio_compuesto pc on pc.rol_parte = l.rol
   set l.rol_padre = pc.rol_predio
 where l.tipo = 'PA';

update sim_predio_08212 p
  join (select sl.rol_padre rol,
               sum(terreno) terreno,
               sum(construccion) construccion
          from sim_linea_08212 sl
         where sl.tipo = 'PA'
         group by sl.rol_padre) l 
        on l.rol = p.rol
   set p.avaluo_lineas_terreno = l.terreno,
       p.avaluo_lineas_construccion = l.construccion
 where p.tipo = 'RP';

update sim_predio_08212 p
   set estado = 'ok'
 where coalesce(avaluo_terreno, 0) = coalesce(avaluo_lineas_terreno, 0)
   and coalesce(avaluo_construccion, 0) = coalesce(avaluo_lineas_construccion, 0)
   and estado is null;

select l.*
  from sim_linea_08212 l
  left join sim_predio_08212 p on p.rol = l.rol_padre
 where p.rol is null 
 ;
 
select *
  from sim_predio
 where id_simulacion = 34
   and rol = '082060702100011';

select *
  from sim_predio
 where id_simulacion = 34
   and rol = '082120702170007';
