-- carga valores base sim 65/66
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/cambio_suelo.txt'
into table av30_stage.valor_suelo
fields terminated by '|'
lines terminated by '\n'
(
    @linea
)
set
 vers        = '6*',
 cod_comuna  = substr(@linea, 1, 5),
 sector      = substr(@linea, 6, 2),
 clase       = trim(substr(@linea, 8, 2)),
 valor1      = convert(substr(@linea, 10, 9), decimal(9)) / 10000.0;

-- sim 65
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/CLASE_8_SIM_65.csv'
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
set vers = '65',
    cod_comuna = lpad(@cod_comuna, 5, '0'),
    sector = cast(cast(@sector as unsigned) as char),
    clase = trim(@clase);

-- sim 66
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/CLASE_8_SIM_66.csv'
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
set vers = '66',
    cod_comuna = lpad(@cod_comuna, 5, '0'),
    sector = cast(cast(@sector as unsigned) as char),
    clase = trim(@clase);

-- sim 69
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/CLASE_8_SIM_69.csv'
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
    @comuna_sector,
    @clase,
    valor1
)
set vers = '69',
    cod_comuna = lpad(@cod_comuna, 5, '0'),
    sector = cast(cast(@sector as unsigned) as char),
    clase = trim(@clase);

-- carga de valores iniciales
delete from av30_param_suelo.valor_suelo where id_proceso = -1;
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
       clase,
       round(valor1 * 36028.1)
  from av30_stage.valor_suelo
 where vers = '6*' 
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
       and s.clase = v.clase
 where v.id_proceso = 46     -- 3.953
   and s.cod_comuna is null; -- 0 (esta parte ya no agrega nada)

-- revision de datos por mofificar sim 65
select p.cod_comuna,
       p.sector,
       p.clase,
       p.valor,
       s.valor1,
       round(s.valor1 * 36028.1) nuevo_val
  from av30_param_suelo.valor_suelo p
  join av30_stage.valor_suelo s
        on s.vers = '65'
       and s.cod_comuna = p.cod_comuna 
       and s.sector = p.sector 
       and s.clase = p.clase 
 where p.id_proceso = -1
   and p.cod_comuna in ('03101', '03102', '04101')
   and p.sector = '1'
   and p.clase = '8'
 limit 10;

-- modificaciones sim 65
update av30_param_suelo.valor_suelo p
  join av30_stage.valor_suelo s
        on s.vers = '65'
       and s.cod_comuna = p.cod_comuna 
       and s.sector = p.sector 
       and s.clase = p.clase 
   set p.valor = round(s.valor1 * 36028.1)  
 where p.id_proceso = -1
   and p.valor <> round(s.valor1 * 36028.1);

-- revision datos modificados
select p.cod_comuna,
       p.sector,
       p.clase,
       p.valor,
       s.valor1,
       round(s.valor1 * 36028.1) nuevo_val
  from av30_param_suelo.valor_suelo p
  join av30_stage.valor_suelo s
        on s.vers = '65'
       and s.cod_comuna = p.cod_comuna 
       and s.sector = p.sector 
       and s.clase = p.clase 
 where p.id_proceso = -1
   and p.valor <> round(s.valor1 * 36028.1)
   -- and s.valor1 <> 1
 limit 10;
