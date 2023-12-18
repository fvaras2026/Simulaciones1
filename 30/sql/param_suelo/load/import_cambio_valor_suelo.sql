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
    clase = trim(@clase)
;

-- otra version
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/valor_suelo_clase8.csv'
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
set cod_comuna = lpad(@cod_comuna, 5, '0'),
    sector = cast(cast(@sector as unsigned) as char),
    clase = trim(@clase)
;

-- diferencias con parametros
select v.cod_comuna,
       v.sector,
       v.clase,
       v.valor,
       round(p.valor1 * 36028.1) valor1
  from av30_param_suelo.valor_suelo v
  join av30_stage.valor_suelo p
        on p.cod_comuna = v.cod_comuna
       and p.sector = v.sector
       and p.clase = v.clase
       and round(p.valor1 * 36028.1) <> v.valor
 where v.id_proceso = -1
 limit 100;

select count(*)
  from av30_param_suelo.valor_suelo v
  join av30_stage.valor_suelo p
        on p.cod_comuna = v.cod_comuna
       and p.sector = v.sector
       and p.clase = v.clase
       and round(p.valor1 * 36028.1) <> v.valor
 where v.id_proceso = -1;

update av30_param_suelo.valor_suelo v
  join av30_stage.valor_suelo p
        on p.cod_comuna = v.cod_comuna
       and p.sector = v.sector
       and p.clase = v.clase
       and round(p.valor1 * 36028.1) <> v.valor
   set v.valor = round(p.valor1 * 36028.1)
 where v.id_proceso = -1;
