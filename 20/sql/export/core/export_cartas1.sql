select concat(
           pre.rol,
           pre.cod_comuna,
           pre.manzana,
           pre.num_predio,
           rpad(substr(cmn.nombre_comuna, 1, 40), 40, ' '),
           rpad(substr(prc.propietario, 1, 40), 40, ' '),
           rpad(coalesce(pre.cod_destino, ' '), 2, ' '),
           rpad(substr(dst.descripcion, 1, 25), 25, ' '),
           lpad(substr(prc.rut_propietario_num, 1, 9), 9, ' '),
           prc.rut_propietario_dv,
           lpad(cast(pre.avaluo_total as char), 15, '0'),
           '01',                 -- num carta, TODO: ver esto con Tasaciones!!!
           lpad(cast(cnt.cuota_sin_benef_alza_gradual as char), 13, '0'),
           lpad(' ', 25, ' '),   -- tipo camino, TODO: generalizar! (por ahora, blanco para SNE)
           '000',                -- distancia camino, TODO: generalizar! (por ahora, 0 para SNE)
           '0100'                -- ajuste, TODO: ver contenido (que ajuste?) y formato
       ) data
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       -- and pre.ano_vigencia_desde < eac.ano
  join avaluo20.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
  join avaluo20.comuna cmn
        on cmn.cod_comuna = pre.cod_comuna
  join avaluo20.contribucion cnt -- contribuciones simulacion
        on cnt.id_proceso = sco.id
       and cnt.rol = pre.rol
  left join avaluo20.destino dst
        on dst.cod_destino = pre.cod_destino

 -- where sco.id = 334

  into outfile 'export/cartas1.txt' 
fields terminated by ';' 
 lines terminated by '\n';
