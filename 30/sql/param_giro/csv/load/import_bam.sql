load data infile '/Users/Shared/bam.csv'
into table av30_param_giro.bam
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    rol,
    contribucion_neta,
    contribucion_adicional,
    contribucion_sobretasa
);

-- despues de importar, se corrige rol_actual -> rol_cnp
update av30_param_giro.bam b
  join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = b.rol
   set b.rol = rcc.rol_cnp
 where b.id_param = ...;
