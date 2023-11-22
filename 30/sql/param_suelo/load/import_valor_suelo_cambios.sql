truncate table av30_stage.valor_suelo;

-- load data infile 'import/param/suelo/cambio_suelo.txt'
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/cambio_suelo.txt'
into table av30_stage.valor_suelo
fields terminated by '|'
lines terminated by '\n'
(
    @linea
)
set
 cod_comuna  = substr(@linea, 1, 5),
 sector      = substr(@linea, 6, 2),
 clase_suelo = trim(substr(@linea, 8, 2)),
 valor       = round(convert(substr(@linea, 10, 9), decimal(9)) / 10000.0 * 36028.1) -- UF = $ 36028,1
;

-- se eliminan parametros actuales
delete from av30_param_suelo.valor_suelo where id_proceso = -1;

-- se cargan parametros actuales desde stage,
-- manteniendo valores vigentes si no estan en stage
insert into av30_param_suelo.valor_suelo(
       id_proceso,
       cod_comuna,
       sector,
       clase,
       valor
)
select -1,
       cod_comuna,
       convert(sector, decimal(2)),
       clase_suelo,
       valor 
  from av30_stage.valor_suelo
 union
select -1,
       v.cod_comuna,
       v.sector,
       v.clase,
       v.valor
  from av30_param_suelo.valor_suelo v
  left join av30_stage.valor_suelo s 
        on s.cod_comuna = v.cod_comuna
       and convert(s.sector, decimal(2)) = v.sector
       and s.clase_suelo = v.clase
 where v.id_proceso = 46     -- 3.953
   and s.cod_comuna is null; -- 1.014

-- verificaciones

-- 1. todo lo que esta en stage esta en param, con id proceso -1, mismo valor
select count(*) from av30_stage.valor_suelo;  -- 2.939
select count(*)                               -- 2.939
  from av30_stage.valor_suelo s
  join av30_param_suelo.valor_suelo d
        on d.id_proceso = -1 
       and d.cod_comuna = s.cod_comuna
       and d.sector = convert(s.sector, decimal(2)) 
       and d.clase = s.clase_suelo
       and d.valor = s.valor;

-- 2. todo lo vigente esta en param, con id proceso -1
select count(*) from av30_param_suelo.valor_suelo where id_proceso = 46; -- 3.953
select count(*)                                                          -- 3.953
  from av30_param_suelo.valor_suelo v
  join av30_param_suelo.valor_suelo d
        on d.id_proceso = -1
       and d.cod_comuna = v.cod_comuna
       and d.sector = v.sector  
       and d.clase = v.clase
 where v.id_proceso = 46; 

-- 3. todo lo vigente que no esta en stage, esta en param, con id proceso -1, mismo valor
select count(*)                                       -- 1.014
  from av30_param_suelo.valor_suelo v
  left join av30_stage.valor_suelo s
        on s.cod_comuna = v.cod_comuna
       and convert(s.sector, decimal(2)) = v.sector
       and s.clase_suelo = v.clase 
 where v.id_proceso = 46
   and s.cod_comuna is null;
select count(*)                                       -- 1.014
  from av30_param_suelo.valor_suelo v
  left join av30_stage.valor_suelo s
        on s.cod_comuna = v.cod_comuna
       and convert(s.sector, decimal(2)) = v.sector
       and s.clase_suelo = v.clase 
  join av30_param_suelo.valor_suelo d
        on d.id_proceso = -1 
       and d.cod_comuna = v.cod_comuna
       and d.sector = v.sector 
       and d.clase = v.clase
       and d.valor = v.valor
 where v.id_proceso = 46
   and s.cod_comuna is null;
 
-- 4. diferencias con param 80
select a.*
  from av30_param_suelo.valor_suelo a
  left join av30_param_suelo.valor_suelo d
        on d.id_proceso = -1
       and d.cod_comuna = a.cod_comuna 
       and d.sector = a.sector 
       and d.clase = a.clase 
 where a.id_proceso = 80
   and d.id_proceso is null
 order by a.cod_comuna,
       a.sector,
       a.clase;

-- 5. 15 valores especiales, presentes en param 80
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12103', '1', '20', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12103', '1', '21', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12202', '1', '20', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12202', '1', '21', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12204', '1', '20', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12204', '1', '21', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12206', '1', '20', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12206', '1', '21', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12301', '1', '20', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12302', '1', '20', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12302', '1', '21', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12304', '1', '20', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12304', '1', '21', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12401', '1', '20', 3603);
insert into av30_param_suelo.valor_suelo(id_proceso, cod_comuna, sector, clase, valor) values(-1, '12401', '1', '21', 3603);

/*
-- modifica valores existentes
update av30_stage.valor_suelo s
  join av30_param_suelo.valor_suelo v
        on v.id_proceso = -1
       and v.cod_comuna = s.cod_comuna 
       and convert(v.sector, decimal(2)) = convert(s.sector, decimal(2)) 
       and v.clase = s.clase_suelo
   set v.valor = round(s.valor * 36028.1); -- UF = $ 36028,1

-- inserta valores nuevos
insert into av30_param_suelo.valor_suelo(
       id_proceso,
       cod_comuna,
       sector,
       clase,
       valor
)
select -1, 
       s.cod_comuna,
       substring(s.sector, 2, 1),
       s.clase_suelo,
       round(s.valor * 36028.1)
  from av30_stage.valor_suelo s
  left join av30_param_suelo.valor_suelo v
        on v.id_proceso = -1
       and v.cod_comuna = s.cod_comuna 
       and v.sector = substring(s.sector, 2, 1) 
       and v.clase = s.clase_suelo
 where v.id_proceso is null;
*/