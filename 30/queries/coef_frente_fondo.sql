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
       l.num_linea,
       l.factor_frente_fondo 
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol 
       and l.tipo_terreno = 1
       and l.factor_frente_fondo < 1
 where s.eac = '18' 
   and s.simulacion = 0
 order by c.nombre,
       p.rol,
       l.num_linea;
