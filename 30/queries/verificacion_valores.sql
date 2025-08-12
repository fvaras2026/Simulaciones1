-- verificacion valores terreno
select p.rol,
       l.num_linea,
       round(s.simulacion) simulacion,
       p.cod_comuna,
       ls.cod_ah,
       vt.valor,
       pp.factor_terreno,
       round(vt.valor * pp.factor_terreno) valor_unitario_calculado,
       t.valor_unitario valor_unitario_registrado
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac e
        on e.eac = s.eac
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '01101'
       and p.cod_comuna = '02201' 
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id 
       and ls.rol = p.rol
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea
  join av30_simulacion.linea_terreno t
        on t.id_proceso = s.id 
       and t.rol = p.rol
       and t.num_linea = l.num_linea
  join av30_proceso.param_compuesto vth
        on vth.id = s.id_param_valor_terreno
  join av30_param_terreno.valor_terreno vt
        on vt.id_param = s.id_param_valor_terreno
       and vt.cod_comuna = p.cod_comuna
       and vt.cod_ah = ls.cod_ah
 where s.simulacion between 10 and 15
 order by 1, 2, 3
 limit 40;

-- verificacion valores construccion
select p.rol,
       l.num_linea,
       round(s.simulacion) simulacion,
       p.cod_comuna,
       ls.cod_ah,
       v.valor,
       pp.factor_construccion,
       round(v.valor * pp.factor_construccion) valor_unitario_calculado,
       c.valor_unitario valor_unitario_registrado
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac e
        on e.eac = s.eac
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '01101'
       and p.cod_comuna = '02201' 
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_construccion = 1
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id 
       and ls.rol = p.rol
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea
  join av30_simulacion.linea_construccion c
        on c.id_proceso = s.id 
       and c.rol = p.rol
       and c.num_linea = l.num_linea
  join av30_proceso.param_compuesto vh
        on vh.id = s.id_param_valor_terreno
  join av30_param_construccion.valor_construccion v
        on v.id_param = s.id_param_valor_construccion
       and v.cod_clase = l.cod_clase
       and v.calidad = l.calidad
 where s.simulacion between 10 and 15
 order by 1, 2, 3
 limit 40;
