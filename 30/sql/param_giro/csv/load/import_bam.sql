truncate table av30_param_giro.bam;

load data infile '/Users/Shared/bam.csv'
into table av30_param_giro.bam_predio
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
commit;
