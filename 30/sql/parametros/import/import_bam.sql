delete 
  from avaluo30.beneficio_adulto_mayor
 where id_proceso = -1;

load data infile 'import/param/beneficio_adulto_mayor.csv'
into table avaluo30.beneficio_adulto_mayor
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol,
    @contribucion_neta,
    @contribucion_adicional,
    @contribucion_sobretasa
)
set contribucion_neta = nullif(trim(@contribucion_neta), ''),
    contribucion_adicional = nullif(trim(@contribucion_adicional), ''),
    contribucion_sobretasa = nullif(trim(@contribucion_sobretasa), '');
commit;
