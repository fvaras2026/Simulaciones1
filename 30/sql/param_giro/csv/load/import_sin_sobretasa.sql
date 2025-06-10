truncate table av30_param_giro.sin_sobretasa;

load data infile '/Users/Shared/sin_sobretasa.csv'
into table av30_param_giro.sin_sobretasa_predio
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    rol
);
commit;
