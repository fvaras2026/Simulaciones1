delete 
  from av30_param_terreno.datos_linea
 where id_proceso = -1;

load data infile 'import/param/datos_linea_terreno.csv'
into table av30_param_terreno.datos_linea
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @cod_comuna,
    @manzana,
    @rol,
    @num_linea,
    @cod_ah,
    @factor_guia_terreno,
    @factor_excepcion,
    @cod_excepcion
)
set cod_comuna = nullif(trim(@cod_comuna), ''),
    manzana = nullif(trim(@manzana), ''),
    rol = nullif(trim(@rol), ''),
    num_linea = nullif(trim(@num_linea), ''),
    cod_ah = nullif(trim(@cod_ah), ''),
    factor_guia_terreno = nullif(trim(@factor_guia_terreno), ''),
    factor_excepcion = nullif(trim(@factor_excepcion), ''),
    cod_excepcion = nullif(trim(@cod_excepcion), '');
commit;

-- version temporal, para cargar archivo enviado por Maria Jose el 10/11/2023, con comuna_cnp
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/predios_ah.csv'
into table av30_param_terreno.datos_linea
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @cod_comuna,
    @cod_ah,
    @manzana,
    @predio,
    @coef_guia,
    @coef_altura,
    @cexcp_codigo,
    @coef_caso_excepcional,
    @rut_funcionario,
    @dv_funcionario,
    @fecha_ultima_modificacion,
    @inicio_vigencia,
    @fin_vigencia,
    @ultima_modificacion,
    @eah_codigo
)
set id_proceso = 9,
    cod_comuna = lpad(trim(@cod_comuna), 5, '0'),
    manzana = lpad(trim(@manzana), 5, '0'),
    rol = concat(cod_comuna, manzana, lpad(trim(@predio), 5, '0')),
    cod_ah = nullif(trim(@cod_ah), '');
