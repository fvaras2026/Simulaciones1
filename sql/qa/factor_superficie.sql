-- diferencias
select l.rol,
       l.rol_actual,
       l.num_linea,
       l.ah_a,
       l.ah_i,
       l.f_superficie_a,
       l.f_superficie_i
  from v_linea_tia l
 where l.f_superficie_i != l.f_superficie_a
   and l.rol != l.rol_actual
   and exists (select 1
                 from factor_superficie fs
                where fs.id_simulacion = 29
                  and fs.cod_comuna = substr(l.rol_actual, 1, 5)
                  and fs.cod_ah = l.ah_a)
 ;

-- datos calculo
select p.id_simulacion,
       p.rol,
       p.rol_actual,
       p.cod_comuna_actual,
       l.cod_ah,
       p.superficie superficie_predio,
       l.superficie,
       l.factor_superficie_general,
       l.factor_superficie_particular,
       l.factor_superficie,
       a.superficie_maxima,
       fs.superficie_desde,
       fs.superficie_hasta,
       fs.factor
  from sim_linea l
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol 
  left join area_homogenea a
        on a.id_simulacion = l.id_simulacion
       and a.cod_comuna = p.cod_comuna_actual
       and a.cod_ah = l.cod_ah
  left join factor_superficie fs
        on fs.id_simulacion = l.id_simulacion
       and fs.cod_comuna = p.cod_comuna_actual
       and fs.cod_ah = l.cod_ah
 where l.id_simulacion in (17, 29)
   and l.rol = '012010730000031'
   and l.num_linea = 1
   and l.tipo_terreno = 1
 order by fs.superficie_desde;
