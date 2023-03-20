select concat(
       c.rol,
       e.eac,
       lpad(cast(c.cuota_neta1 as char), 13, '0'),
       lpad(cast(c.cuota_adicional1 as char), 13, '0'),
       lpad(cast(c.cuota_sobretasa1 as char), 13, '0'),
       lpad('0', 13, '0'),
       c.cuota1_concepto)
  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac e
        on e.eac = s.eac
  join avaluo20.contribucion c
        on c.id_proceso = s.id
 where c.cuota1 > 0
 order by 1

  into outfile 'export/giro.txt' 
fields terminated by ';' 
 lines terminated by '\n';
