select concat(
       p.rol,
       e.eac_negocio,
       lpad(cast(coalesce(c.neta, 0) as char), 13, '0'),
       lpad(cast(coalesce(c.adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(c.sobretasa, 0) as char), 13, '0'),
       lpad('0', 13, '0'),
       c.concepto) x
  from avaluo30.v_ultima_simulacion s
  join av30_proceso.eac e
        on e.eac = s.eac
  join av30_catastro.predio p 
        on p.id_proceso = s.id_catastro 
  join av30_simulacion.cuota_semestral c
        on c.id_proceso = s.id
       and c.rol = p.rol
       and c.cuota = 1
       and c.total > 0
  into outfile 'E:/REAV_SNE_2024/core/rol_cobro.txt' 
fields terminated by '|' 
 lines terminated by '\n';
