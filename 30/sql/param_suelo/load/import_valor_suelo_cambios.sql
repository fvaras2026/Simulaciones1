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
 valor       = convert(substr(@linea, 10, 9), decimal(9)) / 10000.0
;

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
