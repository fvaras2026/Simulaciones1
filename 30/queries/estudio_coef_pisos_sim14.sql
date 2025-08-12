-- templates
select coalesce(p.piso_maximo, 1) num_pisos,
       sum(case when a0.avaluo / 30996.73 / m.valor <= 0.3 then 1 else 0 end) rango_muy_bajo_0,
       sum(case when 0.3  < a0.avaluo / 30996.73 / m.valor and a0.avaluo / 30996.73 / m.valor <= 0.42 then 1 else 0 end) rango_bajo_0,
       sum(case when 0.42 < a0.avaluo / 30996.73 / m.valor and a0.avaluo / 30996.73 / m.valor <= 0.78 then 1 else 0 end) rango_esperado_0,
       sum(case when 0.78 < a0.avaluo / 30996.73 / m.valor and a0.avaluo / 30996.73 / m.valor <= 0.9  then 1 else 0 end) rango_alto_0,
       sum(case when 0.9  < a0.avaluo / 30996.73 / m.valor then 1 else 0 end) rango_muy_alto_0,
       sum(case when a1.avaluo / 30996.73 / m.valor <= 0.3 then 1 else 0 end) rango_muy_bajo_1,
       sum(case when 0.3  < a1.avaluo / 30996.73 / m.valor and a1.avaluo / 30996.73 / m.valor <= 0.42 then 1 else 0 end) rango_bajo_1,
       sum(case when 0.42 < a1.avaluo / 30996.73 / m.valor and a1.avaluo / 30996.73 / m.valor <= 0.78 then 1 else 0 end) rango_esperado_1,
       sum(case when 0.78 < a1.avaluo / 30996.73 / m.valor and a1.avaluo / 30996.73 / m.valor <= 0.9  then 1 else 0 end) rango_alto_1,
       sum(case when 0.9  < a1.avaluo / 30996.73 / m.valor then 1 else 0 end) rango_muy_alto_1,
       count(*)
  from av30_muestras.muestra m
  join av30_proceso.proceso s0
        on s0.simulacion = 10
  join av30_proceso.proceso s1
        on s1.simulacion = 14
  join av30_catastro.predio p 
        on p.id_catastro = s0.id_catastro
       and p.rol = m.rol 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id 
       and a0.rol = m.rol 
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id 
       and a1.rol = m.rol 
 where m.grupo2 = 'en AH con FA > 1' -- is null, = 'AH descartada'
   and p.cod_destino = 'H' -- <> 'H'
 group by 1
 order by 1;

-- resumen
select np.num_pisos,
       con_fa.count_ok_h_vig  / con_fa.count_h, 
       con_fa.count_ok_nh_vig / con_fa.count_nh, 
       sin_fa.count_ok_h_vig  / sin_fa.count_h, 
       sin_fa.count_ok_nh_vig / sin_fa.count_nh, 
       descar.count_ok_h_vig  / descar.count_h, 
       descar.count_ok_nh_vig / descar.count_nh, 
       con_fa.count_ok_h_sim  / con_fa.count_h, 
       con_fa.count_ok_nh_sim / con_fa.count_nh, 
       sin_fa.count_ok_h_sim  / sin_fa.count_h, 
       sin_fa.count_ok_nh_sim / sin_fa.count_nh, 
       descar.count_ok_h_sim  / descar.count_h, 
       descar.count_ok_nh_sim / descar.count_nh 
  from (
select distinct coalesce(p.piso_maximo, 1) num_pisos
  from av30_muestras.muestra m
  join av30_catastro.predio p
        on p.id_catastro = 12
       and p.rol = m.rol) np
  left join (
select coalesce(p.piso_maximo, 1) num_pisos,
       sum(case when p.cod_destino = 'H'
                 and 0.42 < a0.avaluo / 30996.73 / m.valor 
                 and        a0.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_h_vig,
       sum(case when p.cod_destino <> 'H'
                 and 0.42 < a0.avaluo / 30996.73 / m.valor 
                 and        a0.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_nh_vig,
       sum(case when p.cod_destino = 'H'
                 and 0.42 < a1.avaluo / 30996.73 / m.valor 
                 and        a1.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_h_sim,
       sum(case when p.cod_destino <> 'H'
                 and 0.42 < a1.avaluo / 30996.73 / m.valor 
                 and        a1.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_nh_sim,
       sum(case when p.cod_destino =  'H' then 1 else 0 end) count_h,
       sum(case when p.cod_destino <> 'H' then 1 else 0 end) count_nh
  from av30_muestras.muestra m
  join av30_proceso.proceso s0
        on s0.simulacion = 10
  join av30_proceso.proceso s1
        on s1.simulacion = 14
  join av30_catastro.predio p 
        on p.id_catastro = s0.id_catastro
       and p.rol = m.rol 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id 
       and a0.rol = m.rol 
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id 
       and a1.rol = m.rol 
 where m.grupo2 = 'en AH con FA > 1'
 group by 1) con_fa on con_fa.num_pisos = np.num_pisos
  left join (
select coalesce(p.piso_maximo, 1) num_pisos,
       sum(case when p.cod_destino = 'H'
                 and 0.42 < a0.avaluo / 30996.73 / m.valor 
                 and        a0.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_h_vig,
       sum(case when p.cod_destino <> 'H'
                 and 0.42 < a0.avaluo / 30996.73 / m.valor 
                 and        a0.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_nh_vig,
       sum(case when p.cod_destino = 'H'
                 and 0.42 < a1.avaluo / 30996.73 / m.valor 
                 and        a1.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_h_sim,
       sum(case when p.cod_destino <> 'H'
                 and 0.42 < a1.avaluo / 30996.73 / m.valor 
                 and        a1.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_nh_sim,
       sum(case when p.cod_destino =  'H' then 1 else 0 end) count_h,
       sum(case when p.cod_destino <> 'H' then 1 else 0 end) count_nh
  from av30_muestras.muestra m
  join av30_proceso.proceso s0
        on s0.simulacion = 10
  join av30_proceso.proceso s1
        on s1.simulacion = 14
  join av30_catastro.predio p 
        on p.id_catastro = s0.id_catastro
       and p.rol = m.rol 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id 
       and a0.rol = m.rol 
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id 
       and a1.rol = m.rol 
 where m.grupo2 = 'en AH sin FA > 1'
 group by 1) sin_fa on sin_fa.num_pisos = np.num_pisos
  left join (
select coalesce(p.piso_maximo, 1) num_pisos,
       sum(case when p.cod_destino = 'H'
                 and 0.42 < a0.avaluo / 30996.73 / m.valor 
                 and        a0.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_h_vig,
       sum(case when p.cod_destino <> 'H'
                 and 0.42 < a0.avaluo / 30996.73 / m.valor 
                 and        a0.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_nh_vig,
       sum(case when p.cod_destino = 'H'
                 and 0.42 < a1.avaluo / 30996.73 / m.valor 
                 and        a1.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_h_sim,
       sum(case when p.cod_destino <> 'H'
                 and 0.42 < a1.avaluo / 30996.73 / m.valor 
                 and        a1.avaluo / 30996.73 / m.valor <= 0.78 
                then 1 else 0 end) count_ok_nh_sim,
       sum(case when p.cod_destino =  'H' then 1 else 0 end) count_h,
       sum(case when p.cod_destino <> 'H' then 1 else 0 end) count_nh
  from av30_muestras.muestra m
  join av30_proceso.proceso s0
        on s0.simulacion = 10
  join av30_proceso.proceso s1
        on s1.simulacion = 14
  join av30_catastro.predio p 
        on p.id_catastro = s0.id_catastro
       and p.rol = m.rol 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id 
       and a0.rol = m.rol 
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id 
       and a1.rol = m.rol 
 where m.grupo2 = 'AH descartada'
 group by 1) descar on descar.num_pisos = np.num_pisos
 order by 1;
