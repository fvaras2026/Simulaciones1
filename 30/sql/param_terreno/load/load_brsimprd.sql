truncate table av30_stage.datos_predio;

load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/BRSIMPRD.txt' 
-- load data infile 'import/PLANOS_USUARIO/BRSIMPLAPRED.txt' 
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

-- TODO: revisar cambios de comuna!
insert into av30_param_terreno.datos_linea(
       rol,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno
)
select p.rol,
       p.cod_ah,
       p.cod_excepcion,
       p.factor_excepcion,
       p.factor_guia_terreno
  from av30_stage.datos_predio p
  join av30_param_predio.sne s
        on s.id_proceso = -1
       and s.rol = p.rol;