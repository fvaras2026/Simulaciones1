select c.nombre as comuna,
       p.manzana,
       p.num_predio,
       p.rol as rol_cnp,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       l.num_linea,
       p.cod_comuna,
       l.cod_ah,
       lt.valor_unitario,
       l.superficie,
       lt.factor_guia_terreno,
       lt.factor_corrector_terreno,
       l.avaluo,
       a.avaluo
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol 
       and a.tipo = l.tipo 
       and a.num_linea = l.num_linea 
       and a.avaluo <> l.avaluo 
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = p.rol 
       and lt.num_linea = l.num_linea 
       and lt.factor_corrector_terreno = l.factor_corrector_terreno 
  join av30_param_terreno.valor_terreno vt
        on vt.id_param = s.id_param_valor_terreno
       and vt.cod_comuna = p.cod_comuna
       and vt.cod_ah = l.cod_ah
 where s.eac = '18' 
   and s.simulacion = 0
 order by 1, 2, 3;
