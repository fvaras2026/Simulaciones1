-- diferencias en coef superficie (catastro v/s sim 0) (para planilla Google)
select c.nombre as comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.rol_padre,
       p.superficie superficie_predio,
       p.superficie_agregada,
       l.num_linea,
       l.superficie superficie_linea,
       f.cod_ah,
       f.superficie_desde,
       f.superficie_hasta,
       f.factor,
       l.factor_superficie factor_superficie_catastro,
       lt.factor_superficie factor_superficie_simulacion
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = p.rol 
       and lt.num_linea = l.num_linea
       and coalesce(lt.factor_superficie, 1) != coalesce(l.factor_superficie, 1)
  left join av30_param_terreno.factor_superficie f
        on f.id_param = s.id_param_factor_superficie 
       and f.cod_comuna = p.cod_comuna
       and f.cod_ah = l.cod_ah
       and f.superficie_desde <= p.superficie_agregada
 where s.eac = '18' 
   and s.simulacion = 0
 order by c.nombre,
       p.rol,
       l.num_linea,
       f.superficie_desde;
