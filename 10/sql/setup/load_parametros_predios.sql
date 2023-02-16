use avaluo;

-- pendiente calidad_linea
-- pendiente exencion_predio

load data infile '/Users/Shared/data/FACTOR_COMERCIAL.csv' 
into table factor_comercial
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,cod_comuna,manzana,rol,num_linea,factor_guia,factor_corrector);
commit;

load data infile '/Users/Shared/data/FACTOR_PREDIO_AH.csv' 
into table factor_predio_ah
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,cod_comuna,cod_ah,manzana,rol,cod_excepcion,@factor_excepcion,factor_guia_terreno)
set 
  factor_excepcion = nullif(@factor_excepcion, '');
commit;

load data infile '/Users/Shared/data/SOBRETASA_PREDIO.csv' 
into table sobretasa_predio
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,rol);
commit;

load data infile '/Users/Shared/data/BENEFICIO_ADULTO_MAYOR.csv' 
into table beneficio_adulto_mayor
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,rol,contribucion_neta,contribucion_adicional,contribucion_sobretasa);
commit;
